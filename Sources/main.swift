#if os(macOS)
import Cocoa
#elseif os(tvOS)
import UIKit
#endif
import CoreImage
import SpriteKit
import GameController

final class GameView: SKView {
    let game = Game()
    private let effects = Effects()
    func startGame() {
        game.onShatter = { [weak self] box in (self?.scene as? Level)?.shatter(box) }
        game.sound = { [weak self] cue in self?.effects.play(cue) }
        let scene = Level(size:CGSize(width:1280,height:720))
        scene.scaleMode = .aspectFit
        presentScene(scene)
    }
    func restart() {
        held = 0
        game.restart()
        (scene as? Level)?.mobile?.setWon(false)
    }
    func advance() {
        guard game.won else { return }
        held = 0
        game.advance()
        (scene as? Level)?.mobile?.setWon(false)
    }
    private var nextHeld = Set<ObjectIdentifier>()
    private var ids = [ObjectIdentifier:Int]()
    private var leaveHolds = [ObjectIdentifier:LeaveHold]()
    private var held = 0
    #if os(macOS)
    override var acceptsFirstResponder: Bool { true }
    override func keyDown(with e:NSEvent) {
        if e.isARepeat { return }
        if e.keyCode == 46 { effects.toggle(); return }
        if e.keyCode == 45 { (scene as? Level)?.cycleAddress() }
        if e.keyCode == 36 { advance(); return }
        if let n = Int(e.characters(byApplyingModifiers:[]) ?? ""), (0...9).contains(n) {
            held = 0
            let shift = e.modifierFlags.contains(.shift)
            let number = n == 0 ? (shift ? 20 : 19) : n + (shift ? 9 : 0)
            game.select(number-1)
            return
        }
        if e.keyCode == 15 { restart() }
        if e.keyCode == 53 { game.leave(0); held = 0 }
        if let bit = game.keyboardBit(e.keyCode) { held |= bit; game.control(0,held) }
    }
    override func keyUp(with e:NSEvent) {
        if let bit = game.keyboardBit(e.keyCode) {
            held &= ~bit
            if game.players[0] != nil { game.control(0,held) }
        }
    }
    @objc func releaseKeys() {
        held = 0
        if game.players[0] != nil { game.control(0,0) }
    }
    #endif

    private func next(_ key:ObjectIdentifier, _ pressed:Bool) -> Bool {
        guard pressed else { nextHeld.remove(key); return false }
        guard nextHeld.insert(key).inserted else { return false }
        if game.won { advance(); return true }
        #if os(tvOS)
        (scene as? Level)?.cycleAddress()
        #endif
        return false
    }

    #if os(tvOS)
    private func pollRemote(_ pad:GCController, _ remote:GCMicroGamepad, _ id:Int, _ key:ObjectIdentifier) {
        let input = pad.physicalInputProfile
        let dpad = input.dpads[GCInputDirectionalCardinalDpad] ?? remote.dpad
        let action = (input.buttons[GCInputDirectionalCenterButton] ?? remote.buttonA).isPressed
        let jump = remote.buttonX.isPressed
        if next(key,dpad.up.isPressed) { return }
        guard game.players[id] != nil || jump || action else { return }
        var b = 0
        if dpad.xAxis.value < -0.35 { b |= 1 }
        if dpad.xAxis.value > 0.35 { b |= 2 }
        if jump { b |= 4 }
        if action { b |= 8 }
        if dpad.down.isPressed { b |= 16 }
        game.control(id,b)
    }
    #endif

    func cancelLeaveHolds() {
        leaveHolds.removeAll()
    }

    func poll(_ time:TimeInterval) {
        let pads = GCController.controllers()
        for (key,id) in ids where !pads.contains(where:{ ObjectIdentifier($0)==key }) {
            game.leave(id)
            ids.removeValue(forKey:key)
            nextHeld.remove(key)
            leaveHolds.removeValue(forKey:key)
        }
        for pad in pads {
            #if os(tvOS)
            guard pad.extendedGamepad != nil || pad.microGamepad != nil else { continue }
            #else
            guard pad.extendedGamepad != nil else { continue }
            #endif
            let key = ObjectIdentifier(pad)
            let id = ids[key] ?? (1...).first { !ids.values.contains($0) }!
            ids[key] = id
            #if os(tvOS)
            if let remote = pad.microGamepad, pad.extendedGamepad == nil {
                pollRemote(pad,remote,id,key)
                continue
            }
            #endif
            guard let c = pad.extendedGamepad else { continue }
            _ = next(key,c.buttonY.isPressed)
            if leaveHolds[key,default:.idle].update(pressed:c.buttonB.isPressed,at:time) { game.leave(id) }
            if case .completed? = leaveHolds[key] { continue }
            guard game.players[id] != nil || c.buttonA.isPressed else { continue }
            var b = 0
            if c.leftThumbstick.xAxis.value < -0.35 || c.dpad.left.isPressed { b |= 1 }
            if c.leftThumbstick.xAxis.value > 0.35 || c.dpad.right.isPressed { b |= 2 }
            if c.buttonA.isPressed { b |= 4 }
            if c.dpad.down.isPressed { b |= 16 }
            if c.buttonX.isPressed { b |= 8 }
            game.control(id,b)
        }
    }
}

final class Level: SKScene {
    let panel = SKNode()
    let fireworks = SKNode()
    var urls = [String]()
    var mobile: Mobile?
    var names = [Int:String]()
    var nextBurst = 0.0
    func startMobile() {
        addChild(panel)
        addChild(fireworks)
        showCode()
        do {
            let server = try Mobile()
            mobile = server
            server.onAddresses = { [weak self] addresses in
                self?.urls = addresses
                self?.showCode()
            }
            server.onInput = { [weak self] id,name,b in
                if let name = name { self?.names[id] = name }
                (self?.view as? GameView)?.game.control(id,b)
            }
            server.onRestart = { [weak self] in
                guard let v = self?.view as? GameView, v.game.won else { return }
                v.advance()
            }
            server.onLeave = { [weak self] id in
                self?.names[id] = nil
                (self?.view as? GameView)?.game.leave(id)
            }
            let url = Bundle.main.url(forResource:"mobile",withExtension:"html") ?? Bundle.main.bundleURL.appendingPathComponent("Contents/Resources/mobile.html")
            server.start(try String(contentsOf:url,encoding:.utf8))
        } catch { print(error) }
    }
    func showCode() {
        panel.removeAllChildren()
        guard let url = urls.first else {
            label(panel,"Mobilanslutning saknas",160,570,19)
            return
        }
        let filter = CIFilter(name:"CIQRCodeGenerator")!
        filter.setValue(Data(url.utf8),forKey:"inputMessage")
        if let output = filter.outputImage {
            let image = output.transformed(by:CGAffineTransform(scaleX:8,y:8))
            if let cg = CIContext().createCGImage(image,from:image.extent) {
                let texture = SKTexture(cgImage:cg)
                texture.filteringMode = .nearest
                rect(panel,35,497,174,174,.white)
                let code = SKSpriteNode(texture:texture)
                code.size = CGSize(width:144,height:144)
                code.position = CGPoint(x:122,y:584)
                panel.addChild(code)
            }
        }
        label(panel,"Skanna för att spela",122,681,18,mint)
        label(panel,url,122,474,16)
        #if os(tvOS)
        if urls.count>1 { label(panel,"↑ / Y  Byt adress",122,452,16) }
        #else
        if urls.count>1 { label(panel,"N  Byt adress",122,452,16) }
        #endif
    }
    func cycleAddress() {
        guard urls.count > 1 else { return }
        let first = urls.removeFirst()
        urls.append(first)
        showCode()
    }
    func celebrate(_ time:Double) {
        guard time >= nextBurst else { return }
        nextBurst = time + 0.42
        let x = Int.random(in:160...1120)
        let y = Int.random(in:330...600)
        let color = [mint,.systemPink,.yellow,.cyan,.orange].randomElement()!
        for i in 0..<48 {
            let a = Double(i)*Double.pi/24
            let speed = Double.random(in:80...210)
            let spark = SKSpriteNode(color:i%4==0 ? .white:color,size:CGSize(width:5,height:5))
            spark.blendMode = .add
            spark.position = CGPoint(x:x,y:y)
            fireworks.addChild(spark)
            let fly = SKAction.customAction(withDuration:1.35) { node,t in
                let s = Double(t)
                node.position = CGPoint(x:Double(x)+cos(a)*speed*s,y:Double(y)+sin(a)*speed*s-88*s*s)
                node.alpha = max(0,1-t/1.35)
            }
            spark.run(.sequence([fly,.removeFromParent()]))
        }
    }
    let actors = SKNode()
    let mint = SKColor(red:0.36,green:1,blue:0.8,alpha:1)
    let night = SKColor(red:0.045,green:0.07,blue:0.19,alpha:1)
    let stone = SKColor(red:0.19,green:0.24,blue:0.45,alpha:1)
    func rect(_ parent:SKNode,_ x:Int,_ y:Int,_ w:Int,_ h:Int,_ color:SKColor) {
        let n = SKSpriteNode(color:color,size:CGSize(width:w,height:h))
        n.anchorPoint = .zero
        n.position = CGPoint(x:x,y:y)
        parent.addChild(n)
    }
    func label(_ parent:SKNode,_ s:String,_ x:Int,_ y:Int,_ size:CGFloat,_ color:SKColor = .white) {
        let n = SKLabelNode(fontNamed:"AvenirNext-Bold")
        n.text = s
        n.fontSize = size
        n.fontColor = color
        n.position = CGPoint(x:x,y:y)
        parent.addChild(n)
    }
    private let world = SKNode()
    private let terrain = SKNode()
    private var cameraState = TeamCamera()
    private var current = -1
    private var ledges = [SKNode]()
    private var family:Int { current / 4 }
    private var laserNodes = [Int:SKNode]()
    private var batNodes = [SKNode]()
    private func showBats(_ game:Game) {
        while batNodes.count < game.bats.count {
            let body = SKNode()
            for sign in [-1,1] {
                let wing = SKNode()
                wing.xScale = CGFloat(sign)
                wing.position = CGPoint(x:sign*7,y:2)
                rect(wing,0,-6,16,14,.systemPurple)
                rect(wing,11,-2,13,16,.systemPurple)
                rect(wing,21,6,8,11,.systemPink)
                rect(wing,5,4,12,4,.systemPink)
                body.addChild(wing)
            }
            rect(body,-12,-11,24,22,.systemIndigo)
            for x in [-10,5] {
                rect(body,x,10,5,7,.systemPurple)
                rect(body,x,0,5,5,.yellow)
                rect(body,x,-14,4,5,.white)
            }
            terrain.addChild(body)
            batNodes.append(body)
        }
        for (i,bat) in game.bats.enumerated() {
            let n = batNodes[i]
            n.alpha = CGFloat(bat.timer.opacity(game.frame))
            n.position = CGPoint(x:bat.x,y:bat.y)
            let flap = CGFloat(sin(Double(game.frame)*0.36+bat.phase))*0.66
            n.children[0].zRotation = -flap
            n.children[1].zRotation = flap
        }
    }

    private func animateWings(_ node:SKNode, _ p:Player) {
        guard family == 4 && p.role == .wing else { return }
        let angle = CGFloat(p.wingAngle)
        for wing in node.children where wing.name == "wing" {
            wing.zRotation = wing.xScale * angle
        }
    }

    private func animateFeet(_ node:SKNode, _ p:Player) {
        for (i,foot) in node.children.prefix(2).enumerated() {
            let pose = p.footPose(side:i == 0 ? -1 : 1)
            foot.position = CGPoint(x:pose.x,y:pose.y+6)
            foot.zRotation = CGFloat(pose.angle)
        }
    }

    func shatter(_ box:Box) {
        let cloud = SKNode()
        cloud.position = CGPoint(x:box.x,y:box.y+44)
        cloud.zPosition = 4
        terrain.addChild(cloud)
        let colors: [SKColor] = [.brown,.orange,.systemYellow]
        for i in 0..<36 {
            let x = CGFloat(i%6)*14-35
            let y = CGFloat(i/6)*14-35
            let size = CGFloat.random(in:5...14)
            let chip = SKSpriteNode(color:colors[i%3],size:CGSize(width:size,height:size))
            chip.position = CGPoint(x:x,y:y)
            cloud.addChild(chip)
            let vx = x*4 + CGFloat.random(in:-60...60)
            let vy = CGFloat.random(in:65...245)
            let duration = Double.random(in:0.32...0.59)
            let spin = CGFloat.random(in:-10...10)
            chip.run(.customAction(withDuration:duration) { node,t in
                node.position = CGPoint(x:x+vx*t,y:y+vy*t-540*t*t)
                node.zRotation = spin*t
                let remaining = 1-t/CGFloat(duration)
                node.setScale(remaining)
                node.alpha = min(1,remaining*2)
            })
        }
        cloud.run(.sequence([.wait(forDuration:0.6),.removeFromParent()]))
    }

    private var warnings = [SKNode]()
    private var wheelNodes = [SKNode]()
    private var monsterNodes = [SKNode]()
    private var boltNodes = [SKNode]()
    private func syncEnemies(_ g:Game) {
        while wheelNodes.count > g.wheels.count {
            wheelNodes.removeLast().removeFromParent()
            warnings.removeLast().removeFromParent()
        }
        while wheelNodes.count < g.wheels.count {
            let wheel = SKNode()
            for j in 0..<4 {
                let spoke = SKNode()
                rect(spoke,-21,-6,42,12,.orange)
                spoke.zRotation = CGFloat(j) * .pi / 4
                wheel.addChild(spoke)
            }
            rect(wheel,-7,-7,14,14,night)
            rect(wheel,-4,-4,8,8,.yellow)
            terrain.addChild(wheel)
            wheelNodes.append(wheel)
            let warning = SKNode()
            label(warning,"↓",0,4,30,.orange)
            terrain.addChild(warning)
            warnings.append(warning)
        }
        for (i,w) in g.wheels.enumerated() {
            warnings[i].isHidden = w.entry == 0
            if w.entry > 0 {
                warnings[i].position = CGPoint(x:w.x,y:Int(g.stage.ledges[w.row].height(w.x)))
                warnings[i].alpha = w.entry%16 < 8 ? 1 : 0.4
            }
            wheelNodes[i].position = CGPoint(x:w.x,y:w.y)
            wheelNodes[i].zRotation = CGFloat(w.spin) / -21
        }
        while monsterNodes.count > g.monsters.count { monsterNodes.removeLast().removeFromParent() }
        while monsterNodes.count < g.monsters.count {
            let m = SKNode()
            rect(m,-22,-15,44,30,.systemRed)
            for x in [-17,9] {
                rect(m,x,14,8,9,.orange)
                rect(m,x,-22,8,8,.systemPink)
                rect(m,x,1,8,8,.yellow)
            }
            rect(m,-12,-10,24,5,night)
            terrain.addChild(m)
            monsterNodes.append(m)
        }
        for (i,m) in g.monsters.enumerated() {
            monsterNodes[i].alpha = CGFloat(m.timer.opacity(g.frame))
            monsterNodes[i].position = CGPoint(x:m.x,y:m.y)
        }
        while boltNodes.count > g.shots.count { boltNodes.removeLast().removeFromParent() }
        while boltNodes.count < g.shots.count {
            let bolt = SKNode()
            rect(bolt,-11,-5,22,10,.orange)
            rect(bolt,-7,-2,14,4,.white)
            terrain.addChild(bolt)
            boltNodes.append(bolt)
        }
        for (i,s) in g.shots.enumerated() { boltNodes[i].position = CGPoint(x:s.x,y:s.y) }
    }

    private let accents:[SKColor] = [.systemOrange,.systemRed,.cyan,.systemPink,.systemPurple]

    override func didMove(to view:SKView) {
        backgroundColor = night
        for i in 1...150 { rect(self,i*379%1280,i*i*17%680+40,2,2,.white) }
        for i in 0...31 {
            let h = 70+i*73%190
            rect(self,i*41,0,39,h,stone.withAlphaComponent(0.45))
            for j in stride(from:35,to:h-10,by:24) {
                rect(self,i*41+8,j,6,9,.systemOrange.withAlphaComponent(0.45))
            }
        }
        addChild(world)
        world.addChild(terrain)
        world.addChild(actors)
        actors.addChild(crates)
        startMobile()
        addChild(status)

    }

    private var goalPlate = SKNode()
    private var goalSign = SKNode()
    private var boss = SKNode()
    private var bossLife = [SKNode]()

    private func buildBoss(_ accent:SKColor) {
        boss = SKNode()
        boss.zPosition = 2
        terrain.addChild(boss)
        bossLife.removeAll()
        rect(boss,-53,-40,106,82,night)
        rect(boss,-46,-46,92,94,accent)
        rect(boss,-48,-20,96,46,night)
        for side in [-1,1] {
            let x = side*27
            rect(boss,x-12,-54,24,12,night)
            rect(boss,x-10,1,20,13,.systemRed)
            rect(boss,x-4,4,8,7,.white)
            rect(boss,x-7,-26,14,12,.white)
            switch family {
            case 0:
                rect(boss,x-11,45,22,18,accent)
                rect(boss,-10,45,20,18,accent)
            case 1:
                for y in [-32,0,32] { rect(boss,side*52-9,y-9,18,18,.orange) }
            case 2:
                for i in 0..<4 { rect(boss,x-12+i*3,45+i*8,24-i*6,8,.cyan) }
            case 3:
                for i in 0..<4 { rect(boss,side*(54+i*12)-6,i*12-18,12,45-i*6,.systemPurple) }
            default:
                rect(boss,x-4,45,8,20,.systemPink)
                rect(boss,x-8,61,16,9,.white)
            }
        }
        for i in 0..<5 {
            let life = SKNode()
            label(life,"♥",(i-2)*24,78,25,.systemPink)
            boss.addChild(life)
            bossLife.append(life)
        }
    }

    private func build(_ g:Game) {
        for f in figures.values { f.node.removeFromParent() }
        figures.removeAll()
        current = g.index
        cameraState = TeamCamera()
        lastCount = -1
        terrain.removeAllChildren()
        ledges.removeAll()
        laserNodes.removeAll()
        batNodes.removeAll()
        wheelNodes.removeAll()
        warnings.removeAll()
        monsterNodes.removeAll()
        boltNodes.removeAll()
        let alternate:[[SKColor]] = [accents,[.systemTeal,.orange,.systemBlue,.systemYellow,.cyan],
                                       [.systemPink,.yellow,.systemPurple,.systemTeal,.systemOrange]]
        let accent = g.isBoss ? accents[family] : alternate[g.variation][family]
        for (row,l) in g.stage.ledges.enumerated() {
            let n = SKNode()
            terrain.addChild(n)
            ledges.append(n)
            let w = l.right-l.left
            n.position = CGPoint(x:Double(l.left),y:l.height(l.left))
            let slope = (l.height(l.right)-l.height(l.left))/Double(w)
            n.zRotation = CGFloat(atan(slope))
            n.xScale = CGFloat(sqrt(1+slope*slope))
            let depth = family == 0 || family == 3 || family == 4 ? l.top+40 : 24
            let boost = row == g.stage.boostRow
            let edge:SKColor = boost || l.kind == .spring ? .yellow : accent
            rect(n,0,-depth,w,depth,stone)
            rect(n,0,-6,w,6,current == 0 ? .white : edge)
            for x in stride(from:12,to:w-10,by:38) {
                if family == 3 && l.kind != .spring {
                    for y in stride(from:32,to:depth,by:36) {
                        rect(n,x,-y,10,14,(x+y)%5 == 0 ? .yellow : night)
                    }
                } else if family == 2 {
                    rect(n,x,-28-x%13,10,20+x%13,edge.withAlphaComponent(0.65))
                } else {
                    rect(n,x,-18,8,7,edge)
                }
            }
            if boost {
                for x in stride(from:25,to:w-8,by:48) { label(n,"⇧",x,4,22,.yellow) }
            }
            if l.kind == .spring { label(n,"⇧  ⇧  ⇧",w/2,-49,28,.yellow) }
            if l.kind == .ice { label(n,"◇   ◇   ◇",w/2,-22,16,night) }
        }
        for l in g.sideFloors {
            let width = l.right-l.left
            let isStep = g.stage.hasGoalWall && l.top > 100
            let depth = isStep ? 24 : (family == 1 || family == 2 ? 24 : l.top+40)
            rect(terrain,l.left,l.top-depth,width,depth,stone)
            rect(terrain,l.left,l.top-6,width,6,current == 0 ? .white : accent)
            if isStep {
                label(terrain,"↖",l.left+width/2,l.top-22,18,mint)
            }
        }
        for edge in [g.stage.leftEdge,g.stage.rightEdge] {
            let x = edge == g.stage.leftEdge ? edge-22 : edge
            rect(terrain,x,-120,22,1900,stone)
            for y in stride(from:0,to:1780,by:48) { rect(terrain,x+3,y,16,24,accent) }
        }
        if family == 1 {
            rect(terrain,g.padEnd,0,110,100,night)
            label(terrain,"↓",g.padEnd+55,60,24,.orange)
        }
        if family == 0 && !g.isBoss {
            let markers = current == 1 ? [(g.wall-50,100)] : [(g.wall-50,100),(g.wall-138,100),(g.wall-50,188)]
            for s in markers {
                rect(terrain,s.0-43,s.1,86,86,mint.withAlphaComponent(0.24))
                label(terrain,"+",s.0,s.1+31,34,mint)
            }
        }
        if family == 4 {
            for x in g.beams {
                let beam = SKNode()
                rect(beam,-10,0,20,1800,.systemPink.withAlphaComponent(0.5))
                rect(beam,-3,0,6,1800,.white)
                rect(beam,-13,0,26,4,.systemPink)
                terrain.addChild(beam)
                laserNodes[x] = beam
            }
        }
        let goal = g.stage.goal, last = g.stage.ledges.last!
        if g.isBoss { buildBoss(accent) }
        goalPlate = SKNode()
        goalSign = SKNode()
        ledges.last!.addChild(goalPlate)
        terrain.addChild(goalSign)
        rect(goalPlate,goal-last.left-Stage.goalRadius,0,2*Stage.goalRadius,12,mint)
        label(goalSign,"MÅL ↓",goal,Int(last.height(goal))+34,22,mint)
    }

    private func presentStage(_ g:Game, deltaTime:TimeInterval) {
        if current != g.index { build(g) }
        cameraState.follow(g,deltaTime:deltaTime)
        let s = cameraState.scale
        world.setScale(CGFloat(s))
        world.position = CGPoint(x:640-cameraState.x*s,y:360-cameraState.y*s)
        goalPlate.isHidden = g.bossHearts > 0
        goalSign.isHidden = goalPlate.isHidden
        if g.isBoss {
            boss.isHidden = g.bossHearts == 0
            boss.position = CGPoint(x:g.bossX,y:g.bossY)
            boss.alpha = g.frame-g.bossHitFrame < 10 ? 0.45 : 1
            for (i,life) in bossLife.enumerated() { life.alpha = i < g.bossHearts ? 1 : 0.2 }
        }
        syncEnemies(g)
        showBats(g)
        for (x,beam) in laserNodes { beam.position = CGPoint(x:Double(x),y:g.beamBottom(x)) }
        for (i,n) in ledges.enumerated() where g.stage.ledges[i].kind == .ice {
            n.alpha = g.missing(i) ? 0.12 : (g.cracks[i] != nil && g.frame%12<6 ? 0.45 : 1)
        }
    }
    private let crates = SKNode()
    private let status = SKNode()
    private var heartNodes = [SKNode]()
    private func showHearts(_ g:Game) {
        while heartNodes.count > g.pickups.count { heartNodes.removeLast().removeFromParent() }
        for (i,h) in g.pickups.enumerated() {
            if i == heartNodes.count {
                let n = SKNode()
                n.zPosition = 3
                let pixels = ["0110110","1111111","1111111","0111110","0011100","0001000"]
                for (row,line) in pixels.enumerated() {
                    for (col,c) in line.enumerated() where c == "1" {
                        rect(n,4*col-14,8-row*4,4,4,row==1 && col==1 ? .white : .systemPink)
                    }
                }
                n.run(.repeatForever(.sequence([.fadeAlpha(to:0.72,duration:0.4),.fadeIn(withDuration:0.4)])))
                actors.addChild(n)
                heartNodes.append(n)
            }
            heartNodes[i].position = CGPoint(x:h.x,y:h.y+4*sin(Double(g.frame)*0.08))
        }
    }
    private var crateNodes = [SKNode]()
    private var lastCount = -1
    private var lastWin = false
    private var figures = [Int:(node:SKNode, direction:Int, carrying:Bool, role:Player.Role, hearts:Int)]()

    func crate(_ parent:SKNode,_ x:Int,_ y:Int,_ size:Int) {
        rect(parent,x-size/2,y,size,size,.systemOrange)
        rect(parent,x-size/2+6,y+6,size-12,size-12,.brown)
        label(parent,"×",x,y+size/5,CGFloat(size)*0.9,.systemOrange)
    }
    var previous = 0.0, elapsed = 0.0
    override func update(_ time:TimeInterval) {
        guard let v = view as? GameView else { return }
        v.poll(time)
        let game = v.game
        let deltaTime = previous == 0 ? 1.0/60 : min(0.1,time-previous)
        elapsed += deltaTime
        previous = time
        while elapsed >= 1.0/60 { game.tick(); elapsed -= 1.0/60 }
        presentStage(game,deltaTime:deltaTime)
        if lastCount != game.players.count || lastWin != game.won {
            let waiting = game.players.isEmpty
            panel.setScale(waiting ? 1 : 0.67)
            panel.position = CGPoint(x:0,y:waiting ? 0 : 230)
            lastCount = game.players.count
            lastWin = game.won
            status.removeAllChildren()
            rect(status,240,650,1040,70,night)
            label(status,"\(current+1) / \(Stage.all.count)    \(game.stage.name.uppercased())",640,685,22,mint)
            label(status,game.stage.hint,640,658,16)
            label(status,"Spelare  \(game.players.count)",1160,680,18,mint)
            rect(status,0,0,1280,35,night)
            #if os(tvOS)
            let action = family == 4 ? "Mitten/X: Byt figur   ·   ↓: Låda" : "Mitten/X: Låda"
            label(status,"← → Gå   ·   Dubbeltryck: Spring   ·   Spela/paus/A: Hoppa/skjut   ·   \(action)   ·   Håll B 3 s: Lämna",640,12,16)
            let nextControl = "↑, Y eller mobilen"
            let joinControl = "Skanna koden eller tryck på mitten, spela/paus eller A"
            #else
            let action = family == 4 ? "↓ / X Byt   ↑ / styrkors ned Låda" : "↑ / X Ta eller lägg"
            label(status,"← →  Gå   ·   Dubbeltryck  Spring   ·   Mellanslag / A  Hoppa eller skjut   ·   \(action)   ·   Esc / håll B 3 s  Lämna   ·   R  Omstart   ·   1–9 / ⇧1–9 / 0 / ⇧0  Bana   ·   M  Ljud",640,12,14)
            let nextControl = "Enter, Y eller mobilen"
            let joinControl = "Skanna koden, tryck på en pil eller A"
            #endif
            if game.won {
                let action = current == Stage.all.count-1 ? "Spela från början" : "Nästa bana"
                rect(status,300,395,680,96,night)
                label(status,"Ni klarade \(game.stage.name)!",640,449,26,mint)
                label(status,"\(action)   ·   \(nextControl)",640,414,19)
            } else if game.players.isEmpty {
                label(status,joinControl,640,430,23)
            }
        }
        mobile?.setStage(current)
        mobile?.setWon(game.won)
        panel.isHidden = game.won
        if game.won { celebrate(time) }
        else if fireworks.children.count > 0 { fireworks.removeAllChildren() }
        showHearts(game)
        while crateNodes.count > game.boxes.count { crateNodes.removeLast().removeFromParent() }
        for (i,b) in game.boxes.enumerated() {
            if i == crateNodes.count {
                let node = SKNode()
                crate(node,0,0,86)
                crates.addChild(node)
                crateNodes.append(node)
            }
            crateNodes[i].position = CGPoint(x:b.x,y:b.y)
        }
        for id in figures.keys where game.players[id] == nil {
            figures.removeValue(forKey:id)?.node.removeFromParent()
        }
        for (id,p) in game.players {
            if id < 0 {
                mobile?.setShooter(id,p.role == .gunner)
                mobile?.setHearts(id,p.hearts)
            }
            let position = CGPoint(x:p.x,y:Int(p.y))
            if let figure = figures[id], figure.direction == p.direction, figure.carrying == p.carrying, figure.role == p.role, figure.hearts == p.hearts {
                animateFeet(figure.node,p)
                animateWings(figure.node,p)
                figure.node.position = position
                continue
            }
            figures[id]?.node.removeFromParent()
            let node = SKNode()
            node.position = position
            actors.addChild(node)
            figures[id] = (node,p.direction,p.carrying,p.role,p.hearts)
            let color:SKColor = p.ghost ? .white : [.systemPink,mint,.systemYellow,.cyan,.systemPurple][abs(id)%5]
            rect(node,-16,0,12,12,color)
            rect(node,4,0,12,12,color)
            for case let foot as SKSpriteNode in node.children.prefix(2) {
                foot.anchorPoint = CGPoint(x:0.5,y:0.5)
            }
            animateFeet(node,p)
            rect(node,-19,8,38,41,color)
            rect(node,-14,23,28,18,night)
            for i in [-7,5] { rect(node,i+2*p.direction,28,4,8,.white) }
            if family == 4 {
                if p.role == .gunner {
                    rect(node,p.direction == 1 ? 12 : -34,19,22,11,.orange)
                    rect(node,-19,44,38,7,.yellow)
                } else if p.role == .shield {
                    rect(node,-24,8,48,9,mint)
                    rect(node,-23,45,46,8,mint)
                } else {
                    for side in [-1,1] {
                        let wing = SKNode()
                        wing.name = "wing"
                        wing.position = CGPoint(x:side*18,y:37)
                        wing.xScale = CGFloat(side)
                        rect(wing,0,-5,12,10,.white)
                        rect(wing,10,0,10,7,.white)
                        rect(wing,4,-7,11,4,.cyan)
                        node.addChild(wing)
                    }
                    animateWings(node,p)
                }
            }
            if p.ghost {
                for part in node.children { part.alpha = 0.53 }
                rect(node,-12,54,24,3,mint)
            }
            if p.carrying { crate(node,0,50,44) }
            let name = names[id].map { "\($0) · \(-id)" } ?? (id==0 ? "Mac":"P\(id)")
            let role = family == 4 ? [" · Vinge"," · Sköld"," · Skytt"][p.role.rawValue] : ""
            let y = p.carrying ? 100 : 56
            label(node,name+role+(p.ghost ? " · Spöke" : ""),0,y,16)
            if !p.ghost {
                for i in 0..<3 { label(node,i < p.hearts ? "♥":"♡",(i-1)*16,y+18,18,i < p.hearts ? .systemPink:.white) }
            }
        }

    }
}
#if os(macOS)
let app = NSApplication.shared
app.setActivationPolicy(.regular)
let window = NSWindow(contentRect:NSMakeRect(0,0,1024,576),styleMask:[.titled,.closable,.resizable,.miniaturizable],backing:.buffered,defer:false)
window.title = "Operation Midnatt"
window.isReleasedWhenClosed = false
let view = GameView(frame:window.contentView!.bounds)
window.contentView = view
view.startGame()
window.center()
window.makeKeyAndOrderFront(nil)
window.makeFirstResponder(view)
NotificationCenter.default.addObserver(view,selector:#selector(GameView.releaseKeys),name:NSWindow.didResignKeyNotification,object:window)
NotificationCenter.default.addObserver(forName:NSWindow.willCloseNotification,object:window,queue:.main) { _ in app.terminate(nil) }
app.activate(ignoringOtherApps:true)
app.run()
#elseif os(tvOS)
UIApplicationMain(CommandLine.argc,CommandLine.unsafeArgv,nil,NSStringFromClass(TVAppDelegate.self))
#endif
