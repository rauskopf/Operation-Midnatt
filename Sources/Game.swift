import Foundation

struct Ledge {
    enum Kind { case normal, ice, spring }
    let left: Int, right: Int, top: Int, kind: Kind
    let downhill: Int
    init(_ l:Int,_ r:Int,_ y:Int,_ k:Kind = .normal, downhill:Int = 0) {
        left = l; right = r; top = y; kind = k; self.downhill = downhill
    }
    func height(_ x:Int) -> Double {
        guard downhill != 0 else { return Double(top) }
        let length = Double(right-left)
        let dx = downhill < 0 ? x-left : right-x
        return Double(top) + min(19,length*0.044)*min(1,max(0,Double(dx)/length))
    }
}

struct Stage {
    let name:String, hint:String
    let width:Int
    let ledges:[Ledge]
    let goal:Int
    var start = 100
    var leftEdge:Int { -380 }
    var rightEdge:Int { width+380 }
    var hasGoalWall: Bool {
        ledges[0].downhill == 0 && ledges[0].right < width && ledges.last?.right == width
    }
    // Extend the outer floors without filling holes between platforms.
    var sideFloors: [Ledge] {
        let first = ledges[0]
        if first.downhill != 0 {
            return [Ledge(leftEdge,first.left-110,100),Ledge(first.right,rightEdge,Int(first.height(first.right)))]
        }
        let left = Ledge(leftEdge,first.left,100)
        let right = Ledge(width,rightEdge,100)
        guard hasGoalWall, let last = ledges.last else {
            return [left,right]
        }
        // Keep a gap beside the goal so a missed jump can reach the lower floor.
        // Each step is within the normal jump height and walking range.
        let rise = last.top-100
        let jumps = (rise+99)/100
        var platforms = [left,right]
        for i in 1..<jumps {
            let x = width+84+(i-1)*52
            platforms.append(Ledge(x,x+52,last.top-rise*i/jumps))
        }
        return platforms
    }
    static let goalRadius = 55
    var lasers:[Int] = []
    var boostRow:Int? = nil
    var crateSpots:[(Int,Int)] = []

    private static func clock(_ title:String,_ width:Int,_ goal:Int,_ spans:[(Int,Int,Int)], boost:Int? = nil, crates:[(Int,Int)] = []) -> Stage {
        let ramps = spans.enumerated().map { i,s in Ledge(s.0,s.1,100+94*i+(i > (boost ?? spans.count) ? 92 : 0),downhill:s.2) }
        let hint = !crates.isEmpty ? "Hämta lådor vid kanterna. Lägg dem i vägen för kugghjulen med ↑ / X." : boost != nil ? "Sicksack uppåt! Ta den gula fjädern till nästa ramp och undvik kugghjulen." : "Hoppa över hålet och undvik kugghjulen. En träff skickar dig till start."
        return Stage(name:title,hint:hint,width:width,ledges:ramps,goal:goal,boostRow:boost,crateSpots:crates)
    }
    private static func arena(_ name:String,_ ledges:[Ledge],lasers:[Int] = []) -> Stage {
        Stage(name:name,hint:"Kasta fem lådor på bossen. Även spöken kan träffa! Gå sedan till mål.",
              width:1280,ledges:ledges,goal:1150,lasers:lasers)
    }
    static let all:[Stage] = [
        Stage(name:"Muren I · Trappan",hint:"Bygg en trappa av lådor. Släpp i luften för att kasta.",width:1280,
              ledges:[Ledge(0,886,100),Ledge(886,1280,364)],goal:1210),
        Stage(name:"Muren II · Vakttornen",hint:"Flytta lådorna till den låga muren. Hoppa sedan mellan tornen.",width:1680,
              ledges:[Ledge(0,620,100),Ledge(620,880,288),Ledge(940,1110,378),
                      Ledge(1180,1330,300),Ledge(1400,1680,390)],goal:1610),
        Stage(name:"Muren III · Magasinet",hint:"Hämta lådor ur staplarna. Från murkrönet tar fjädern dig till taket.",width:2050,
              ledges:[Ledge(0,1080,100),Ledge(1080,1280,384),Ledge(1370,1540,320,.spring),
                      Ledge(1590,1800,530),Ledge(1860,2050,620)],goal:1980),
        arena("Muren · Murväktaren",[Ledge(0,1000,100),Ledge(1000,1280,196)]),
        clock("Klockverket I · Pendeln",1360,1270,[
            (258,1360,-1),(1040,1340,-1),(350,1100,1),(90,390,1),(300,1060,-1),(990,1340,-1)]),
        clock("Klockverket II · Spiralen",1460,270,[
            (340,1460,-1),(990,1350,-1),(445,1060,1),(110,505,1),
            (350,1220,-1),(1140,1420,-1),(470,1190,1),(200,535,1)],boost:3),
        clock("Klockverket III · Dubbelverket",1620,1460,[
            (420,1620,-1),(730,1290,-1),(1170,1590,-1),(530,1220,1),
            (60,620,1),(480,1350,-1),(1160,1610,-1),(240,1230,1),
            (80,410,1),(280,1530,-1)],
            crates:[(0,1200),(2,1490),(4,130),(6,1490),(8,135)]),
        arena("Klockverket · Tidsätaren",[Ledge(285,1280,100,downhill:-1),Ledge(970,1250,194,downhill:-1)]),
        Stage(name:"Islyktan I · Froststigen",hint:"Is med diamanter brister och fryser sedan igen.",width:1100,
              ledges:[Ledge(0,1100,100),Ledge(230,455,195,.ice),Ledge(520,730,290),
                      Ledge(790,1030,385,.ice),Ledge(540,740,480),Ledge(300,490,575,.ice),
                      Ledge(60,260,670),Ledge(320,530,765,.ice),Ledge(590,820,860),
                      Ledge(850,1090,955,.ice),Ledge(530,800,1050)],goal:600),
        Stage(name:"Islyktan II · Tvillingtopparna",hint:"Välj vänster eller höger väg. Lederna möts vid toppen.",width:1100,
              ledges:[Ledge(0,1100,100),Ledge(210,360,195,.ice),Ledge(740,890,195),
                      Ledge(30,170,290),Ledge(930,1070,290,.ice),Ledge(220,380,385,.ice),
                      Ledge(720,880,385,.ice),Ledge(430,670,480),Ledge(255,395,575,.ice),
                      Ledge(705,845,575,.ice),Ledge(435,665,670,.ice),Ledge(255,395,765),
                      Ledge(705,845,765),Ledge(480,620,860)],goal:550,start:550),
        Stage(name:"Islyktan III · Motvind",hint:"Börja åt vänster. Håll farten över de smala isflaken.",width:1260,
              ledges:[Ledge(1000,1260,100),Ledge(790,925,200,.ice),Ledge(590,720,300,.ice),
                      Ledge(395,525,390,.ice),Ledge(175,325,490),Ledge(25,135,590,.ice),
                      Ledge(185,325,690,.ice),Ledge(390,530,790),Ledge(590,745,885,.ice),
                      Ledge(805,945,980,.ice),Ledge(1010,1240,1080)],goal:1170,start:1160),
        arena("Islyktan · Frostjätten",[Ledge(0,1280,100),Ledge(500,660,195,.ice),Ledge(820,975,195,.ice),Ledge(1030,1280,200)]),
        Stage(name:"Takfesten I · Neon",hint:"Landa på gula fjädrar för ett extra lyft.",width:2660,
              ledges:[Ledge(0,380,100),Ledge(480,740,146),Ledge(820,975,120,.spring),
                      Ledge(1030,1440,320),Ledge(1550,1770,245),Ledge(1870,2040,200,.spring),
                      Ledge(2080,2360,390),Ledge(2430,2660,455)],goal:2590),
        Stage(name:"Takfesten II · Katapulten",hint:"Sikta mot nästa gula tak. Två fjädrar i rad!",width:2310,
              ledges:[Ledge(0,210,100),Ledge(275,420,100,.spring),Ledge(465,630,290,.spring),
                      Ledge(670,985,465),Ledge(1080,1320,375),Ledge(1420,1650,285),
                      Ledge(1730,1900,245,.spring),Ledge(1960,2310,445)],goal:2240),
        Stage(name:"Takfesten III · Skyskraporna",hint:"Ta höjd på de smala taken och hoppa långt över gränderna.",width:2800,
              ledges:[Ledge(0,240,100),Ledge(300,450,190),Ledge(520,690,280),Ledge(760,920,360),
                      Ledge(1020,1220,290),Ledge(1320,1540,205,.spring),Ledge(1580,1800,400),
                      Ledge(1880,2040,475),Ledge(2110,2260,550),Ledge(2340,2500,470),
                      Ledge(2600,2800,500)],goal:2730),
        arena("Takfesten · Nattvingen",[Ledge(0,1280,100),Ledge(865,990,145,.spring),Ledge(1010,1280,290)]),
        Stage(name:"Pulsverket I · Porten",hint:"↓ / X  Byt även i luften   ·   Vinge hoppar högt   ·   Sköld tål laser   ·   Skytt skjuter med hoppknappen",width:2060,
              ledges:[Ledge(0,410,100),Ledge(455,980,280),Ledge(1040,1340,350),
                      Ledge(1400,2060,530)],goal:1990,lasers:[740,1680]),
        Stage(name:"Pulsverket II · Laserslussen",hint:"Hoppa med Sköld i strålen så kan en lagkamrat gå under.",width:2390,
              ledges:[Ledge(0,760,100),Ledge(830,1240,175),Ledge(1310,1640,360),
                      Ledge(1710,2390,430)],goal:2320,lasers:[230,1020,1960,2130]),
        Stage(name:"Pulsverket III · Luftstriden",hint:"Hoppa med Vinge. Byt två gånger i luften och skjut med hoppknappen.",width:2580,
              ledges:[Ledge(0,235,100),Ledge(305,790,295),Ledge(865,1230,475),
                      Ledge(1300,1840,385),Ledge(1910,2580,565)],goal:2510,lasers:[620,1520,2230]),
        arena("Pulsverket · Reaktorn",[Ledge(0,1280,100),Ledge(1040,1280,195)],lasers:[960])
    ]
}
struct Box: Equatable {
    var x: Double
    var y: Double
    var vx = 0.0, vy = 0.0
    var home: Int?
    var fallPeak: Double?
    var thrown = false
}

final class Player {
    var hearts = 3
    var ghost: Bool { hearts == 0 }
    var x = 100, direction = 1, buttons = 0, pressed = 0
    var y = 100.0, velocity = 0.0
    var lastTap = 0, tapFrame = -100, sprint = 0
    var dx: Int { ((buttons >> 1)&1) - (buttons&1) }
    var speed: Int { dx * (sprint == dx ? 7 : 4) }
    enum Role:Int { case wing, shield, gunner }
    var role = Role.wing
    var immunity = 0, cooldown = 0
    var stridePhase = 0.0
    var wingAngle: Double {
        guard role == .wing && !grounded else { return 0 }
        // Derive the stroke from vertical speed so turning never restarts it.
        return 0.68 * sin((18 - velocity) * 0.62)
    }
    var grounded = true, carrying = false
    var carriedHome: Int?
    var standingOn: Int?
    var respawnFrame = -1

    func footPose(side:Double) -> (x:Double,y:Double,angle:Double) {
        let facing = Double(direction)
        let swing = side*sin(stridePhase)
        let lift = max(0,side*cos(stridePhase))*min(1,stridePhase)
        return (facing*(side*10 + (grounded ? 6*swing : 3*side)),
                grounded ? 5*lift : 3,
                grounded ? facing*swing*0.16 : 0)
    }
}

enum Cue: CaseIterable {
    case jump, lift, drop, spring, fire, hit, switchRole, win, crash, heart
}

enum LeaveHold {
    case idle, holding(since:TimeInterval), completed

    mutating func update(pressed:Bool, at time:TimeInterval) -> Bool {
        guard pressed else { self = .idle; return false }
        switch self {
        case .idle: self = .holding(since:time)
        case .holding(let start) where time-start >= 3:
            self = .completed
            return true
        default: break
        }
        return false
    }
}

final class Game {
    var onShatter: (Box) -> Void = { _ in }
    var sound: (Cue) -> Void = { _ in }
    private(set) var frame = 0
    private(set) var roundID = 0
    private(set) var index = 0
    var stage: Stage { Stage.all[index] }
    private(set) var cracks = [Int:Int]()
    func missing(_ i:Int) -> Bool { frame - (cracks[i] ?? frame) >= 70 }
    var family:Int { index / 4 }
    func keyboardBit(_ code:UInt16) -> Int? {
        switch code {
        case 123: return 1
        case 124: return 2
        case 49: return 4
        case 126: return family == 4 ? 16 : 8
        case 125: return family == 4 ? 8 : nil
        default: return nil
        }
    }
    var variation:Int { index % 4 }
    var isBoss:Bool { variation == 3 }
    private(set) var bossHearts = 0
    private(set) var bossHitFrame = -100
    var bossX:Int { 760 + Int(150*cos(Double(frame)*0.019)) }
    var bossY:Int {
        let ground = Int(stage.ledges[0].height(bossX))
        let lift = family == 3 ? 46+Int(46*sin(Double(frame)*0.042)) : 0
        return ground+54+lift
    }
    var beams:[Int] { stage.lasers }
    var padEnd:Int { stage.ledges[0].left-110 }
    private(set) var sideFloors = Stage.all[0].sideFloors
    var wall:Int { stage.ledges[1].left }
    // Evaluate shields only after every player has moved, regardless of join order.
    func beamBottom(_ x:Int) -> Double {
        var bottom = Double(stage.ledges.first { x >= $0.left && x <= $0.right }?.top ?? 0)
        for p in players.values where !p.ghost && p.role == .shield && abs(p.x-x)<26 {
            bottom = max(bottom,p.y+45)
        }
        return bottom
    }

    private func lasers() {
        for x in beams {
            let bottom = beamBottom(x)
            for p in players.values where !p.ghost && p.role != .shield && abs(p.x-x)<22 && p.y+49 > bottom {
                respawn(p)
            }
        }
    }

    private var homeBoxes = [Box]()
    struct Heart {
        let x:Double, y:Double
    }
    private(set) var pickups = [Heart]()
    var heartRoll: () -> Bool = { Int.random(in:0..<4) == 0 }
    private var searched = Set<Int>()

    private func collect(_ p:Player) {
        guard !p.grounded, p.hearts < 3, let i = pickups.firstIndex(where:{
            abs($0.x-Double(p.x))<35 && abs($0.y-(p.y+24))<40
        }) else { return }
        pickups.remove(at:i)
        if p.ghost { p.immunity = 75 }
        p.hearts += 1
        sound(.heart)
    }

    private var pendingHomes = Set<Int>()
    private func restoreCrates() {
        for home in pendingHomes {
            let b = homeBoxes[home]
            if boxes.contains(where:{ abs($0.x-b.x)<88 && abs($0.y-b.y)<88 }) { continue }
            boxes.append(b)
            pendingHomes.remove(home)
            searched.remove(home)
        }
    }

    private func shatter(_ box:Box) {
        if let home = box.home { pendingHomes.insert(home) }
        onShatter(box)
        sound(.crash)
    }

    private func smashCrates() {
        for i in wheels.indices.reversed() {
            let w = wheels[i]
            if let j = boxes.firstIndex(where: { b in
                let dx = max(0,abs(Double(w.x)-b.x)-44)
                let dy = max(0,abs(Double(w.y)-b.y-44)-44)
                return dx*dx+dy*dy <= 21*21
            }) {
                wheels.remove(at:i)
                shatter(boxes.remove(at:j))
            }
        }
    }

    // Fixed 60 Hz simulation. Enemies are absent for ten seconds, then
    // visible but harmless for another three.
    struct ReturnTimer {
        var visibleAt = 0, activeAt = 0
        mutating func defeat(_ now:Int) {
            visibleAt = now + 600
            activeAt = visibleAt + 180
        }
        func opacity(_ now:Int) -> Double {
            now < visibleAt ? 0 : (now < activeAt ? 0.35 : 1)
        }
    }

    struct Bat {
        var timer = ReturnTimer()
        let homeX:Double, homeY:Double, phase:Double, rate:Double
        var x = 0.0, y = 0.0
        mutating func fly(_ frame:Int) {
            let t = Double(frame)*rate
            let angle = phase+t+0.28*sin(t*0.68)
            let radius = 65+12*cos(phase+t*0.43)
            x = homeX + radius*cos(angle)
            y = homeY + radius*sin(angle)
        }
    }
    private(set) var bats = [Bat]()
    var randomPhase: () -> Double = { Double.random(in:0..<(2 * .pi)) }
    private func populateBats() {
        bats.removeAll()
        guard family == 3 else { return }
        let roofs = isBoss ? [1] : [[1,4],[2,4,7],[2,4,7,9]][variation]
        for (i,row) in roofs.enumerated() {
            let l = stage.ledges[row]
            var bat = Bat(homeX:Double(l.left+l.right)/2, homeY:Double(l.top+141),
                          phase:randomPhase(), rate:(i%2 == 0 ? 1.0 : -1.0)*(0.031+Double(i)*0.004))
            bat.fly(0)
            bats.append(bat)
        }
    }

    struct Wheel {
        var row:Int, x:Int, y:Int, direction:Int
        static let entryFrames = 60
        var entry = Wheel.entryFrames
        var fall = 0, spin = 0
    }
    private(set) var wheels = [Wheel]()
    private func roll() {
        let levels = stage.ledges
        let speed = variation == 0 ? 3 : 4
        if (frame-1) % (variation == 1 ? 200 : 240) == 0 {
            let row = levels.count-1
            let l = levels[row]
            let leftward = l.downhill < 0
            wheels.append(Wheel(row:row,x:leftward ? l.right-30 : l.left+30,
                                y:l.top+21,direction:leftward ? -1:1))
        }
        for i in wheels.indices {
            var a = wheels[i]
            if a.entry > 0 {
                let rampY = Int(levels[a.row].height(a.x).rounded())+21
                a.entry -= 1
                let t = Double(Wheel.entryFrames-a.entry)/Double(Wheel.entryFrames)
                a.y = rampY + Int((200*(1-t*t)).rounded())
                a.spin += speed*a.direction
            } else if a.fall == 0 {
                a.x += speed*a.direction
                a.spin += speed*a.direction
                let l = levels[a.row]
                a.y = Int(l.height(a.x).rounded())+21
                if a.x <= l.left-22 || a.x >= l.right+22 { a.fall = 1 }
            } else {
                a.y -= a.fall
                a.fall += 1
                if a.row > 0 && a.y <= Int(levels[a.row-1].height(a.x).rounded())+21 {
                    a.row -= 1
                    a.y = Int(levels[a.row].height(a.x).rounded())+21
                    a.fall = 0
                    a.direction = levels[a.row].downhill
                }
            }
            wheels[i] = a
        }
        wheels.removeAll { $0.y < -25 }
    }

    struct Monster {
        var timer = ReturnTimer()
        var x:Int, y:Int, left:Int, right:Int, speed:Int
    }
    struct Shot {
        let owner:Player
        var x:Int, y:Int, dx:Int, life = 55
    }
    private(set) var monsters = [Monster]()
    private(set) var shots = [Shot]()
    private func combat() {
        for i in monsters.indices {
            var m = monsters[i]
            m.x += m.speed
            if m.x <= m.left || m.x >= m.right { m.speed = -m.speed }
            monsters[i] = m
        }
        for i in shots.indices {
            shots[i].x += shots[i].dx
            shots[i].life -= 1
            let s = shots[i]
            if let hit = monsters.firstIndex(where:{ frame >= $0.timer.activeAt && abs(s.x-$0.x)<28 && abs(s.y-$0.y)<25 }) {
                monsters[hit].timer.defeat(frame)
                sound(.hit)
                shots[i].life = 0
            }
        }
        shots.removeAll { $0.life <= 0 }
    }
    func select(_ n:Int) {
        guard Stage.all.indices.contains(n) else { return }
        index = n
        sideFloors = stage.sideFloors
        restart()
    }
    func advance() {
        guard won else { return }
        let lives = players.mapValues { $0.hearts }
        select((index+1) % Stage.all.count)
        if index != 0 {
            for (id,value) in lives { players[id]?.hearts = value }
        }
    }
    private func respawn(_ p:Player) {
        if p.carrying { drop(p, onDeath:true) }
        if !p.ghost {
            p.hearts -= 1
            if p.ghost {
                p.role = .wing
                shots.removeAll { $0.owner === p }
            }
        }
        p.x = stage.start
        p.y = 100
        p.velocity = 0
        p.grounded = true
        p.standingOn = nil
        p.respawnFrame = frame
        p.immunity = 75
        sound(.hit)
    }

    static let initialBoxes = [240,365,490,610].map { Box(x:Double($0),y:100) }
    var boxes = [Box]()
    init() { restart() }
    var players = [Int:Player]()
    var won = false

    private func newcomer() -> Player {
        let p = Player()
        p.x = stage.start
        p.direction = p.x > stage.width/2 ? -1 : 1
        return p
    }

    func restart() {
        roundID += 1
        won = false
        frame = 0
        cracks.removeAll()
        pendingHomes.removeAll()
        searched.removeAll()
        pickups.removeAll()
        homeBoxes.removeAll()
        wheels.removeAll()
        shots.removeAll()
        monsters.removeAll()
        populateBats()
        bossHearts = isBoss ? 5 : 0
        bossHitFrame = -100
        if family == 4 && !isBoss {
            for (i,l) in stage.ledges.enumerated() where i != 2 {
                let left = l.left + (i == 0 ? (variation == 1 ? 440 : 240) : 130)
                let right = l.right-70
                if right <= left { continue }
                monsters.append(Monster(x:right,y:l.top+22,left:left,right:right,speed: -2-variation))
            }
        }
        func floorCrates(_ spots:[Int]) -> [Box] {
            spots.map { Box(x:Double($0),y:100) }
        }
        let leftCrates = [stage.leftEdge+180,stage.leftEdge+80,stage.leftEdge+280]
        switch index {
        case 7:
            // All three homes are on the starting side of the pit, clear of the wheel path.
            boxes = floorCrates([20,-90,-200])
        case _ where isBoss:
            boxes = floorCrates([20,180,290])
        case 0: boxes = Game.initialBoxes
        case 1: boxes = [Box(x:275,y:100),Box(x:275,y:188),Box(x:400,y:100)]
        case 2: boxes = [295,545,810].flatMap { x in [Box(x:Double(x),y:100),Box(x:Double(x),y:188)] }
        case 6:
            boxes = stage.crateSpots.map { row,x in Box(x:Double(x),y:stage.ledges[row].height(x)) }
        case 9: boxes = floorCrates([stage.start-86,stage.start-186,stage.start+100])
        case 10: boxes = floorCrates([stage.rightEdge-180,stage.rightEdge-280,stage.rightEdge-80])
        default: boxes = floorCrates(leftCrates)
        }
        for i in boxes.indices { boxes[i].home = i }
        homeBoxes = boxes
        players = players.mapValues { _ in newcomer() }
    }

    func control(_ id: Int, _ buttons: Int) {
        let p = players[id] ?? newcomer()
        let down = buttons & ~p.buttons
        p.pressed |= down
        p.buttons = buttons
        if p.dx != p.sprint { p.sprint = 0 }
        if down & 3 != 0 && p.dx != 0 {
            if p.lastTap == p.dx && frame - p.tapFrame <= 15 { p.sprint = p.dx }
            p.lastTap = p.dx
            p.tapFrame = frame
        }
        players[id] = p
    }

    func leave(_ id: Int) {
        if let p = players.removeValue(forKey:id), p.carrying { drop(p) }
    }

    // The rear face of the goal platform is solid below its top.
    private func boxX(from:Double, to:Double, bottom:Double) -> Double {
        let edge = family == 0 && from < Double(wall) && bottom < Double(stage.ledges[1].top) ? wall-44 : stage.rightEdge-44
        let rear = stage.hasGoalWall && from >= Double(stage.width) && bottom < Double(stage.ledges.last!.top)
        let minimum = rear ? stage.width+44 : stage.leftEdge+44
        return min(Double(edge),max(Double(minimum),to))
    }

    func drop(_ p: Player, onDeath:Bool = false) {
        let airborne = !p.grounded && !onDeath
        let offset = airborne || onDeath ? 0 : p.direction * 67
        let bottom = p.y + (airborne ? 50 : 0)
        let x = boxX(from:Double(p.x),to:Double(p.x + offset),bottom:bottom)
        var box = Box(x:x,y:bottom,home:p.carriedHome)
        p.carriedHome = nil
        box.vx = onDeath ? 0 : Double(p.speed)
        box.thrown = !onDeath && (airborne || p.speed != 0)
        box.vy = airborne ? 8 : 0
        // A moving release must not skip past the near face of an obstacle.
        if !airborne && !onDeath && p.speed != 0 {
            for other in boxes where abs(other.y-box.y)<88 {
                if p.speed > 0 && Double(p.x) <= other.x-88 {
                    box.x = min(box.x,other.x-88)
                }
                if p.speed < 0 && Double(p.x) >= other.x+88 {
                    box.x = max(box.x,other.x+88)
                }
            }
        }
        if family == 1 && !airborne {
            for ramp in stage.ledges where box.x >= Double(ramp.left) && box.x <= Double(ramp.right) {
                let height = ramp.height(Int(box.x.rounded()))
                if abs(height-p.y)<5 { box.y = height }
            }
        }
        while let other = boxes.first(where: { abs($0.x-box.x)<88 && abs($0.y-box.y)<88 }) {
            box.y = other.y + 88
        }
        boxes.append(box)
        p.carrying = false
        sound(.drop)
    }

    private func strikeEnemies(_ b:Box) -> Bool {
        if bossHearts > 0 && abs(b.x-Double(bossX)) < 97 && abs(b.y+44-Double(bossY)) < 98 {
            guard b.thrown else { return true }
            bossHearts -= 1
            bossHitFrame = frame
            if bossHearts == 0 && players.values.allSatisfy({ $0.ghost }) {
                pickups.append(Heart(x:Double(bossX),y:stage.ledges[0].height(bossX)+136))
            }
            return true
        }
        guard b.thrown else { return false }
        for i in bats.indices where bats[i].timer.activeAt <= frame {
            if abs(b.x-bats[i].x)<56 && abs(b.y+44-bats[i].y)<55 {
                bats[i].timer.defeat(frame)
                return true
            }
        }
        for i in monsters.indices where monsters[i].timer.activeAt <= frame {
            if abs(b.x-Double(monsters[i].x))<66 && abs(b.y+44-Double(monsters[i].y))<66 {
                monsters[i].timer.defeat(frame)
                return true
            }
        }
        return false
    }

    private func moveBoxes() {
        var broken = Set<Int>()
        // Resolve each axis separately. Lower boxes move first so stacks can fall.
        for i in boxes.indices.sorted(by: { boxes[$0].y < boxes[$1].y }) {
            var b = boxes[i]
            var x = boxX(from:b.x,to:b.x+b.vx,bottom:b.y)
            for j in boxes.indices where i != j && !broken.contains(j) {
                let other = boxes[j]
                guard abs(b.y-other.y)<88 else { continue }
                if other.x>b.x { x = min(x,other.x-88) }
                if other.x<b.x { x = max(x,other.x+88) }
            }
            if x != b.x+b.vx { b.vx = 0 }
            b.x = x
            // Gaps can be narrower than a crate. Its centre determines support.
            var floor = -Double.infinity
            for l in sideFloors where x >= Double(l.left) && x <= Double(l.right) && b.y >= Double(l.top) {
                floor = max(floor,Double(l.top))
            }
            for (row,l) in stage.ledges.enumerated() where !missing(row) && x >= Double(l.left) && x <= Double(l.right) {
                let height = l.height(Int(x.rounded()))
                // A sliding crate can move up a shallow slope without falling through.
                let tolerance = l.downhill == 0 ? 0.0 : 0.5
                if b.y+tolerance >= height { floor = max(floor,height) }
            }
            var ceiling = Double.infinity
            for j in boxes.indices where i != j && !broken.contains(j) && abs(boxes[j].x-x)<88 {
                let other = boxes[j]
                if other.y<b.y { floor = max(floor,other.y+88) }
                else { ceiling = min(ceiling,other.y-88) }
            }
            b.fallPeak = max(b.fallPeak ?? b.y,b.y)
            b.vy -= 0.68
            b.y = max(floor,min(ceiling,b.y+b.vy))
            if strikeEnemies(b) || (b.y == floor && (b.fallPeak ?? b.y)-floor >= 3*88) {
                shatter(b)
                broken.insert(i)
                continue
            }
            if b.y == ceiling || b.y == floor { b.vy = 0 }
            if b.y == floor {
                b.fallPeak = nil
                // At walking speed the crate slides 34 points in 16 frames.
                b.vx -= min(0.25,max(-0.25,b.vx))
                if b.vx == 0 { b.thrown = false }
            }
            boxes[i] = b
        }
        for i in broken.sorted(by: >) { boxes.remove(at:i) }
        for i in boxes.indices.reversed() where boxes[i].y < -100 {
            if let home = boxes[i].home {
                pendingHomes.insert(home)
                boxes.remove(at:i)
                continue
            }
            var replacement = Box(x:170,y:100)
            while boxes.contains(where:{ abs($0.x-replacement.x)<88 && abs($0.y-replacement.y)<88 }) {
                replacement.y += 88
            }
            boxes[i] = replacement
        }
    }

    func take(_ p: Player) {
        if p.carrying { drop(p); return }
        let nearby = boxes.filter { b in
            abs(b.x-Double(p.x))<106 && abs(b.y-p.y)<105 &&
            !boxes.contains { abs($0.y-(b.y+88)) < 0.001 && abs($0.x-b.x)<88 }
        }
        if let b = nearby.min(by: { abs($0.x-Double(p.x))<abs($1.x-Double(p.x)) }) {
            boxes.removeAll { $0 == b }
            if let home = b.home, !searched.contains(home) {
                let origin = homeBoxes[home]
                if abs(b.x-origin.x)<0.01 && abs(b.y-origin.y)<0.01 {
                    searched.insert(home)
                    if heartRoll() { pickups.append(Heart(x:b.x,y:b.y+136)) }
                }
            }
            p.carriedHome = b.home
            p.carrying = true
            sound(.lift)
        }
    }

    // One fixed 1/60 s step, with positive y pointing upwards.
    func tick() {
        guard !won else { return }
        frame += 1
        if family == 1 && (index != 6 || !players.isEmpty) {
            roll()
            if index == 6 { smashCrates() }
        }
        for i in bats.indices { bats[i].fly(frame) }
        if family == 4 { combat() }
        for (i,t) in cracks where frame-t >= 210 { cracks[i] = nil }
        // Resolve the base first. Each rider inherits the actual displacement
        // of the player below, including movement inherited from lower floors.
        let before = players.mapValues { (x:$0.x, y:$0.y) }
        let order = before.keys.sorted { (before[$0]!.y,$0) < (before[$1]!.y,$1) }
        for id in order {
            guard let p = players[id] else { continue }
            let dx = p.dx
            if dx != 0 { p.direction = dx }
            if p.immunity > 0 { p.immunity -= 1 }
            if family == 4 {
                if p.pressed & 8 != 0 {
                    sound(.switchRole)
                    p.role = Player.Role(rawValue:(p.role.rawValue+1)%3) ?? .wing
                }
                if p.cooldown>0 { p.cooldown -= 1 }
                if !p.ghost && p.role == .gunner && (p.buttons | p.pressed) & 4 != 0 && p.cooldown == 0 {
                    shots.append(Shot(owner:p,x:p.x+20*p.direction,y:Int(p.y)+24,dx:12*p.direction))
                    p.cooldown = 12
                    sound(.fire)
                }
            }
            if p.pressed & 4 != 0 && p.grounded && p.role != .gunner {
                p.standingOn = nil
                sound(.jump)
                p.velocity = family == 4 && p.role == .wing ? 18 : 13
                p.grounded = false
            }
            if p.pressed & (family == 4 ? 16 : 8) != 0 { take(p) }
            p.pressed = 0
            let limit = family == 0 && p.x < wall && p.y<Double(stage.ledges[1].top) ? wall-1 : stage.rightEdge-22
            let oldX = p.x
            var ride: Int?
            var shift = 0
            if let base = p.standingOn, let q = players[base], !q.ghost, let old = before[base],
               abs(old.x-p.x)<28 && abs(old.y+49-p.y)<0.001 && q.respawnFrame != frame {
                ride = base
                shift = q.x-old.x
            }
            p.standingOn = nil
            let behindGoal = stage.hasGoalWall && oldX >= stage.width && p.y < Double(stage.ledges.last!.top)
            let minimum = behindGoal ? stage.width+19 : stage.leftEdge+22
            p.x = min(limit,max(minimum,p.x+shift+p.speed))
            var floor = -1000.0
            for l in sideFloors where l.left <= p.x && p.x <= l.right && p.y >= Double(l.top) {
                floor = max(floor,Double(l.top))
            }
            var landing: Int?
            for (i,l) in stage.ledges.enumerated() where !missing(i) {
                let margin = family == 0 || i == stage.ledges.count-1 ? 0 : 12
                let surface = l.height(p.x)
                let step = p.grounded && l.downhill != 0 ? 0.5 : 0
                if p.x >= l.left-margin && p.x <= l.right+margin &&
                    p.y+step >= surface && surface>floor {
                    floor = surface
                    landing = i
                }
            }
            for b in boxes where abs(b.x-Double(p.x))<58 && p.y>=b.y+88 {
                floor = max(floor,b.y+88)
            }
            p.velocity -= 0.68
            var nextY = p.y+p.velocity
            if let base = ride, let q = players[base], abs(q.x-p.x)<28 {
                nextY = q.y+49
                if nextY >= floor {
                    floor = nextY
                    p.standingOn = base
                }
            }
            if p.velocity <= 0 {
                for base in order {
                    guard let old = before[base], old.y+49 <= p.y+0.001,
                          let q = players[base], !q.ghost, q.grounded, q.respawnFrame != frame, abs(q.x-p.x)<28,
                          q.y+49 > floor, nextY <= q.y+49 else { continue }
                    floor = q.y+49
                    p.standingOn = base
                }
            }
            p.y = nextY
            p.grounded = p.y<=floor
            if p.grounded { p.y = floor; p.velocity = 0 }
            if p.grounded, let i = landing, floor == stage.ledges[i].height(p.x) {
                let kind = stage.boostRow == i ? Ledge.Kind.spring : stage.ledges[i].kind
                switch kind {
                case .ice: if cracks[i] == nil { cracks[i] = frame }
                case .spring: p.standingOn = nil; p.velocity = 20; p.grounded = false; sound(.spring)
                case .normal: break
                }
            }
            if p.grounded && p.dx != 0 && oldX+shift != p.x { p.stridePhase += Double(abs(p.x-oldX-shift))*0.115 }
            else { p.stridePhase = 0 }
            if p.y < -50 { respawn(p); continue }
            if !p.ghost {
                var hitBat = false
                for i in bats.indices where bats[i].timer.activeAt <= frame {
                    let bat = bats[i]
                    guard abs(Double(p.x)-bat.x)<30 else { continue }
                    var previous = bat
                    previous.fly(frame-1)
                    if p.velocity < 0 && before[id]!.y >= previous.y+11 && p.y <= bat.y+11 {
                        bats[i].timer.defeat(frame)
                        p.y = bat.y+11
                        p.velocity = 11
                        sound(.hit)
                        break
                    }
                    if abs(p.y+24-bat.y)<35 { hitBat = true }
                }
                if p.immunity == 0 {
                    let hitWheel = wheels.contains { abs(p.x-$0.x)<36 && abs(p.y+24-Double($0.y))<41 }
                    let hitMonster = monsters.contains { frame >= $0.timer.activeAt && abs(p.x-$0.x)<38 && abs(p.y+24-Double($0.y))<42 }
                    let hitBoss = bossHearts > 0 && abs(p.x-bossX)<72 && abs(p.y+24-Double(bossY))<78
                    if hitBoss || hitWheel || hitMonster || hitBat { respawn(p); continue }
                }
            }
        }
        if family == 4 { lasers() }
        for id in order {
            guard let p = players[id], p.respawnFrame != frame else { continue }
            collect(p)
            if bossHearts == 0 && !won && !p.ghost && p.grounded && abs(p.x-stage.goal)<=Stage.goalRadius && p.y==stage.ledges.last!.height(p.x) {
                won = true
                sound(.win)
            }
        }
        moveBoxes()
        if family == 1 { smashCrates() }
        restoreCrates()
    }
}

// Camera coordinates are in world points.
struct TeamCamera {
    var x = 640.0, y = 360.0, scale = 1.0
    private var roundID = -1
    mutating func follow(_ game:Game, deltaTime:TimeInterval = 1.0/60) {
        if roundID != game.roundID {
            self = TeamCamera()
            roundID = game.roundID
        }
        func approach(_ current:Double, _ target:Double, over seconds:Double) -> Double {
            current+(target-current)*(1-exp(-deltaTime/seconds))
        }
        var targetX = 640.0, targetY = 360.0, targetScale = 1.0
        if !game.players.isEmpty {
            var left = Double.infinity, right = -Double.infinity
            var low = Double.infinity, high = -Double.infinity
            let floor = Double(game.stage.ledges[0].top)
            for p in game.players.values {
                let height = max(floor,p.y)
                left = min(left,Double(p.x)-85)
                right = max(right,Double(p.x)+85)
                low = min(low,height-55)
                high = max(high,height+140)
            }
            targetScale = min(1,1280/(right-left),460/(high-low))
            let half = 640/targetScale
            let center = max(half,min(Double(game.stage.width)-half,(left+right)/2))
            targetX = max(right-half,min(left+half,center))
            let vertical = max(360/targetScale,(low+high)/2+80/targetScale)
            targetY = max(high-150/targetScale,min(low+310/targetScale,vertical))
        }
        scale = approach(scale,targetScale,over:targetScale < scale ? 0.23 : 2.0)
        // Ease the framed target rather than snapping to the bounds on respawn.
        x = approach(x,targetX,over:0.32)
        y = approach(y,targetY,over:0.32)
    }
}
