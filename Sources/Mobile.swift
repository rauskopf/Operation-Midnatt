import Foundation
import Network

func localAddresses() -> [String] {
    var head: UnsafeMutablePointer<ifaddrs>?
    guard getifaddrs(&head) == 0, let first = head else { return [] }
    defer { freeifaddrs(first) }
    var result = [String]()
    for entry in sequence(first:first,next:{ $0.pointee.ifa_next }) {
        let i = entry.pointee
        guard let a = i.ifa_addr, Int32(a.pointee.sa_family) == AF_INET,
              i.ifa_flags & UInt32(IFF_LOOPBACK) == 0 else { continue }
        var buf = [CChar](repeating:0,count:256)
        if getnameinfo(a,socklen_t(a.pointee.sa_len),&buf,256,nil,0,NI_NUMERICHOST)==0 {
            result.append(String(cString:buf))
        }
    }
    return result
}

// Both listeners and all game callbacks run on the main queue.
final class Mobile {
    private let http: NWListener
    private let socket: NWListener
    private var next = 0
    private var peers = [Int:NWConnection]()
    private var last = [Int:TimeInterval]()
    private var timer: Timer?
    var onInput: (Int,String?,Int)->Void = { _,_,_ in }
    var onRestart: ()->Void = {}
    private var won = false
    private var joined = Set<Int>()

    private func send(_ text:String, to id:Int) {
        let reply = NWConnection.ContentContext(identifier:"message",metadata:[NWProtocolWebSocket.Metadata(opcode:.text)])
        peers[id]?.send(content:Data(text.utf8),contentContext:reply,isComplete:true,completion:.idempotent)
    }

    private var lifeCounts = [Int:Int]()
    func setHearts(_ id:Int, _ value:Int) {
        guard joined.contains(id), lifeCounts[id] != value else { return }
        lifeCounts[id] = value
        send("hearts:\(value)",to:id)
    }

    private var shooters = Set<Int>()
    func setShooter(_ id:Int, _ enabled:Bool) {
        guard joined.contains(id), shooters.contains(id) != enabled else { return }
        if enabled { shooters.insert(id) } else { shooters.remove(id) }
        send(enabled ? "shoot" : "jump",to:id)
    }

    private var stage = 0
    func setStage(_ index:Int) {
        guard index != stage else { return }
        stage = index
        for id in joined { send("stage:\(index)",to:id) }
    }
    func setWon(_ value:Bool) {
        guard won != value else { return }
        won = value
        for id in joined { send(value ? "won":"playing",to:id) }
    }

    var onLeave: (Int)->Void = { _ in }
    var onAddresses: ([String])->Void = { _ in }
    private var page = Data()
    init() throws {
        http = try NWListener(using:.tcp)
        let tcp = NWProtocolTCP.Options()
        tcp.noDelay = true
        let parameters = NWParameters(tls:nil,tcp:tcp)
        let ws = NWProtocolWebSocket.Options()
        ws.autoReplyPing = true
        ws.maximumMessageSize = 256
        parameters.defaultProtocolStack.applicationProtocols.insert(ws,at:0)
        socket = try NWListener(using:parameters)
    }
    func start(_ html:String) {
        socket.newConnectionHandler = { [weak self] c in self?.join(c) }
        http.newConnectionHandler = { [weak self] c in self?.serve(c) }
        http.stateUpdateHandler = { [weak self] state in
            guard let self = self else { return }
            if case .ready = state, let port = self.http.port {
                self.onAddresses(localAddresses().map { "http://\($0):\(port.rawValue)" })
            }
            if case .failed(let error) = state { print(error); self.onAddresses([]) }
        }
        socket.stateUpdateHandler = { [weak self] state in
            guard let self = self else { return }
            if case .ready = state, let port = self.socket.port {
                self.page = Data(html.replacingOccurrences(of:"WS_PORT",with:String(port.rawValue)).utf8)
                self.http.start(queue:.main)
            }
            if case .failed(let error) = state { print(error); self.onAddresses([]) }
        }
        socket.start(queue:.main)
        timer = Timer.scheduledTimer(withTimeInterval:1,repeats:true) { [weak self] _ in
            guard let self = self else { return }
            for (id,t) in self.last where ProcessInfo.processInfo.systemUptime-t > 4 { self.leave(id) }
        }
    }
    private func serve(_ c:NWConnection) {
        c.start(queue:.main)
        DispatchQueue.main.asyncAfter(deadline:.now()+5) { c.cancel() }
        c.receive(minimumIncompleteLength:4,maximumLength:8192) { [page] data,_,_,_ in
            guard data?.starts(with:"GET ".utf8)==true else { c.cancel(); return }
            let header = "HTTP/1.1 200 OK\r\nContent-Type: text/html; charset=utf-8\r\nContent-Length: \(page.count)\r\nCache-Control: no-store\r\nConnection: close\r\n\r\n"
            c.send(content:Data(header.utf8)+page,completion:.contentProcessed { _ in c.cancel() })
        }
    }
    private func join(_ c:NWConnection) {
        next -= 1
        peers[next] = c
        last[next] = ProcessInfo.processInfo.systemUptime
        c.start(queue:.main)
        read(next,first:true)
    }
    private func leave(_ id:Int) {
        peers.removeValue(forKey:id)?.cancel()
        shooters.remove(id)
        lifeCounts[id] = nil
        joined.remove(id)
        last[id] = nil
        onLeave(id)
    }
    private func read(_ id:Int,first:Bool) {
        guard let c = peers[id] else { return }
        c.receiveMessage { [weak self] data,context,_,error in
            guard let self = self else { return }
            guard error == nil, self.peers[id] != nil,
                  let meta = context?.protocolMetadata(definition:NWProtocolWebSocket.definition) as? NWProtocolWebSocket.Metadata,
                  meta.opcode == .text, let data = data, let value = String(data:data,encoding:.utf8)
            else { self.leave(id); return }
            self.last[id] = ProcessInfo.processInfo.systemUptime
            if first {
                self.onInput(id,String(value.prefix(12)),0)
                self.joined.insert(id)
                self.send("m\(-id)",to:id)
                self.send("stage:\(self.stage)",to:id)
                if self.won { self.send("won",to:id) }
            } else if value.hasPrefix("ping:"), let stamp = Int(value.dropFirst(5)) {
                self.send("pong:\(stamp)",to:id)
            } else if value == "restart" {
                if self.won { self.onRestart() }
            } else if let b = Int(value), (0...31).contains(b) {
                self.onInput(id,nil,b)
            }
            self.read(id,first:false)
        }
    }
}
