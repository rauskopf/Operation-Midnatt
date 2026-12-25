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
    var lasers:[Int] = []

    private static func clock(_ title:String,_ width:Int,_ goal:Int,_ spans:[(Int,Int,Int)]) -> Stage {
        let ramps = spans.enumerated().map { i,s in Ledge(s.0,s.1,100+94*i,downhill:s.2) }
        return Stage(name:title,hint:"Hoppa över hålet och undvik kugghjulen. En träff skickar dig till start.",
                     width:width,ledges:ramps,goal:goal)
    }
    static let all:[Stage] = [
        Stage(name:"Muren I · Trappan",hint:"Bygg en trappa av lådor. Släpp i luften för att kasta.",width:1280,
              ledges:[Ledge(0,1280,100),Ledge(886,1280,364)],goal:1165),
        Stage(name:"Muren II · Vakttornen",hint:"Flytta lådorna till den låga muren. Hoppa sedan mellan tornen.",width:1680,
              ledges:[Ledge(0,620,100),Ledge(620,880,288),Ledge(940,1110,378),
                      Ledge(1180,1330,300),Ledge(1400,1680,390)],goal:1570),
        Stage(name:"Muren III · Magasinet",hint:"Hämta lådor ur staplarna. Från murkrönet tar fjädern dig till taket.",width:2050,
              ledges:[Ledge(0,1080,100),Ledge(1080,1280,384),Ledge(1370,1540,320,.spring),
                      Ledge(1590,1800,530),Ledge(1860,2050,620)],goal:1960),
        clock("Klockverket I · Pendeln",1360,1220,[
            (258,1360,-1),(1040,1340,-1),(350,1100,1),(90,390,1),(300,1060,-1),(990,1340,-1)]),
        clock("Klockverket II · Spiralen",1150,260,[
            (340,1150,-1),(550,1130,-1),(120,940,1),(255,1080,-1),
            (65,820,1),(215,1100,-1),(95,925,1),(165,1070,-1)]),
        clock("Klockverket III · Dubbelverket",1620,1430,[
            (420,1620,-1),(730,1290,-1),(1170,1590,-1),(530,1220,1),
            (60,620,1),(480,1350,-1),(1160,1610,-1),(240,1230,1),
            (80,410,1),(280,1530,-1)]),
        Stage(name:"Islyktan I · Froststigen",hint:"Is med diamanter brister och fryser sedan igen.",width:1100,
              ledges:[Ledge(0,1100,100),Ledge(230,455,195,.ice),Ledge(520,730,290),
                      Ledge(790,1030,385,.ice),Ledge(540,740,480),Ledge(300,490,575,.ice),
                      Ledge(60,260,670),Ledge(320,530,765,.ice),Ledge(590,820,860),
                      Ledge(850,1090,955,.ice),Ledge(530,800,1050)],goal:620),
        Stage(name:"Islyktan II · Tvillingtopparna",hint:"Välj vänster eller höger väg. Lederna möts vid toppen.",width:1100,
              ledges:[Ledge(420,680,100),Ledge(210,360,195,.ice),Ledge(740,890,195),
                      Ledge(30,170,290),Ledge(930,1070,290,.ice),Ledge(220,380,385,.ice),
                      Ledge(720,880,385,.ice),Ledge(430,670,480),Ledge(255,395,575,.ice),
                      Ledge(705,845,575,.ice),Ledge(435,665,670,.ice),Ledge(255,395,765),
                      Ledge(705,845,765),Ledge(440,660,860)],goal:550,start:550),
        Stage(name:"Islyktan III · Motvind",hint:"Börja åt vänster. Håll farten över de smala isflaken.",width:1260,
              ledges:[Ledge(1000,1260,100),Ledge(790,925,200,.ice),Ledge(590,720,300,.ice),
                      Ledge(395,525,390,.ice),Ledge(175,325,490),Ledge(25,135,590,.ice),
                      Ledge(185,325,690,.ice),Ledge(390,530,790),Ledge(590,745,885,.ice),
                      Ledge(805,945,980,.ice),Ledge(1010,1240,1080)],goal:1140,start:1160),
        Stage(name:"Takfesten I · Neon",hint:"Landa på gula fjädrar för ett extra lyft.",width:2660,
              ledges:[Ledge(0,380,100),Ledge(480,740,146),Ledge(820,975,120,.spring),
                      Ledge(1030,1440,320),Ledge(1550,1770,245),Ledge(1870,2040,200,.spring),
                      Ledge(2080,2360,390),Ledge(2430,2660,455)],goal:2560),
        Stage(name:"Takfesten II · Katapulten",hint:"Sikta mot nästa gula tak. Två fjädrar i rad!",width:2310,
              ledges:[Ledge(0,210,100),Ledge(275,420,100,.spring),Ledge(465,630,290,.spring),
                      Ledge(670,985,465),Ledge(1080,1320,375),Ledge(1420,1650,285),
                      Ledge(1730,1900,245,.spring),Ledge(1960,2310,445)],goal:2200),
        Stage(name:"Takfesten III · Skyskraporna",hint:"Ta höjd på de smala taken och hoppa långt över gränderna.",width:2800,
              ledges:[Ledge(0,240,100),Ledge(300,450,190),Ledge(520,690,280),Ledge(760,920,360),
                      Ledge(1020,1220,290),Ledge(1320,1540,205,.spring),Ledge(1580,1800,400),
                      Ledge(1880,2040,475),Ledge(2110,2260,550),Ledge(2340,2500,470),
                      Ledge(2600,2800,500)],goal:2700),
        Stage(name:"Pulsverket I · Porten",hint:"↑ / X  Byt även i luften   ·   Vinge hoppar högt   ·   Sköld tål laser   ·   Skytt skjuter med F / RT",width:2060,
              ledges:[Ledge(0,410,100),Ledge(455,980,280),Ledge(1040,1340,350),
                      Ledge(1400,2060,530)],goal:1950,lasers:[740,1680]),
        Stage(name:"Pulsverket II · Laserslussen",hint:"Börja med Sköld vid lasern. Växla till Skytt för att rensa vägen.",width:2390,
              ledges:[Ledge(0,760,100),Ledge(830,1240,175),Ledge(1310,1640,360),
                      Ledge(1710,2390,430)],goal:2270,lasers:[230,1020,1960,2130]),
        Stage(name:"Pulsverket III · Luftstriden",hint:"Hoppa med Vinge. Byt två gånger i luften och skjut med F / RT.",width:2580,
              ledges:[Ledge(0,235,100),Ledge(305,790,295),Ledge(865,1230,475),
                      Ledge(1300,1840,385),Ledge(1910,2580,565)],goal:2470,lasers:[620,1520,2230])
    ]
}
struct Box: Equatable {
    var x: Double
    var y: Double
    var vx = 0.0, vy = 0.0
}

final class Player {
    var x = 100, direction = 1, buttons = 0, pressed = 0
    var y = 100.0, velocity = 0.0
    var lastTap = 0, tapFrame = -100, sprint = 0
    var dx: Int { ((buttons >> 1)&1) - (buttons&1) }
    var speed: Int { dx * (sprint == dx ? 7 : 4) }
    enum Role:Int { case wing, shield, gunner }
    var role = Role.wing
    var immunity = 0, cooldown = 0
    var grounded = true, carrying = false
}

final class Game {
    private(set) var frame = 0
    private(set) var index = 0
    var stage: Stage { Stage.all[index] }
    private(set) var cracks = [Int:Int]()
    func missing(_ i:Int) -> Bool { frame - (cracks[i] ?? frame) >= 70 }
    var family:Int { index / 3 }
    var variation:Int { index % 3 }
    var beams:[Int] { stage.lasers }
    var padEnd:Int { stage.ledges[0].left-110 }
    var wall:Int { stage.ledges[1].left }
    struct Wheel {
        var row:Int, x:Int, y:Int, direction:Int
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
            if a.fall == 0 {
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
        var x:Int, y:Int, left:Int, right:Int, speed:Int
    }
    struct Shot {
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
            if let hit = monsters.firstIndex(where:{ abs(s.x-$0.x)<28 && abs(s.y-$0.y)<25 }) {
                monsters.remove(at:hit)
                shots[i].life = 0
            }
        }
        shots.removeAll { $0.life <= 0 }
    }
    func select(_ n:Int) {
        guard Stage.all.indices.contains(n) else { return }
        index = n
        restart()
    }
    func advance() {
        if won { select((index+1) % Stage.all.count) }
    }
    private func respawn(_ p:Player) {
        p.x = stage.start
        p.y = 100
        p.velocity = 0
        p.grounded = true
        p.immunity = 75
    }

    static let initialBoxes = [240,365,490,610].map { Box(x:Double($0),y:100) }
    var boxes = Game.initialBoxes
    var players = [Int:Player]()
    var won = false

    private func newcomer() -> Player {
        let p = Player()
        p.x = stage.start
        p.direction = p.x > stage.width/2 ? -1 : 1
        return p
    }

    func restart() {
        won = false
        frame = 0
        cracks.removeAll()
        wheels.removeAll()
        shots.removeAll()
        monsters.removeAll()
        if family == 4 {
            for (i,l) in stage.ledges.enumerated() where i != 2 {
                let left = l.left + (i == 0 ? (variation == 1 ? 440 : 240) : 130)
                let right = l.right-70
                if right <= left { continue }
                monsters.append(Monster(x:right,y:l.top+22,left:left,right:right,speed: -2-variation))
            }
        }
        switch index {
        case 0: boxes = Game.initialBoxes
        case 1: boxes = [Box(x:275,y:100),Box(x:275,y:188),Box(x:400,y:100)]
        case 2: boxes = [295,545,810].flatMap { x in [Box(x:Double(x),y:100),Box(x:Double(x),y:188)] }
        default: boxes = []
        }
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

    func drop(_ p: Player) {
        let airborne = !p.grounded
        let offset = airborne ? 0 : p.direction * 67
        let x = min(Double(wall-44),max(44,Double(p.x + offset)))
        var box = Box(x:x,y:p.y + (airborne ? 50 : 0))
        box.vx = Double(p.speed)
        box.vy = airborne ? 8 : 0
        // A moving release must not skip past the near face of an obstacle.
        if !airborne && p.speed != 0 {
            for other in boxes where abs(other.y-box.y)<88 {
                if p.speed > 0 && Double(p.x) <= other.x-88 {
                    box.x = min(box.x,other.x-88)
                }
                if p.speed < 0 && Double(p.x) >= other.x+88 {
                    box.x = max(box.x,other.x+88)
                }
            }
        }
        while let other = boxes.first(where: { abs($0.x-box.x)<88 && abs($0.y-box.y)<88 }) {
            box.y = other.y + 88
        }
        boxes.append(box)
        p.carrying = false
    }

    private func moveBoxes() {
        // Resolve each axis separately. Lower boxes move first so stacks can fall.
        for i in boxes.indices.sorted(by: { boxes[$0].y < boxes[$1].y }) {
            var b = boxes[i]
            var x = min(Double(wall-44),max(44,b.x+b.vx))
            for j in boxes.indices where i != j {
                let other = boxes[j]
                guard abs(b.y-other.y)<88 else { continue }
                if other.x>b.x { x = min(x,other.x-88) }
                if other.x<b.x { x = max(x,other.x+88) }
            }
            if x != b.x+b.vx { b.vx = 0 }
            b.x = x
            var floor = 100.0
            var ceiling = Double.infinity
            for j in boxes.indices where i != j && abs(boxes[j].x-x)<88 {
                let other = boxes[j]
                if other.y<b.y { floor = max(floor,other.y+88) }
                else { ceiling = min(ceiling,other.y-88) }
            }
            b.vy -= 0.68
            b.y = max(floor,min(ceiling,b.y+b.vy))
            if b.y == ceiling || b.y == floor { b.vy = 0 }
            if b.y == floor {
                // At walking speed the crate slides 34 points in 16 frames.
                b.vx -= min(0.25,max(-0.25,b.vx))
            }
            boxes[i] = b
        }
    }

    func take(_ p: Player) {
        if p.carrying { drop(p); return }
        let nearby = boxes.filter { b in
            abs(b.x-Double(p.x))<106 && abs(b.y-p.y)<105 &&
            !boxes.contains { $0.y>b.y && abs($0.x-b.x)<88 }
        }
        if let b = nearby.min(by: { abs($0.x-Double(p.x))<abs($1.x-Double(p.x)) }) {
            boxes.removeAll { $0 == b }
            p.carrying = true
        }
    }

    // One fixed 1/60 s step, with positive y pointing upwards.
    func tick() {
        guard !won else { return }
        frame += 1
        if family == 1 { roll() }
        if family == 4 { combat() }
        for (i,t) in cracks where frame-t >= 210 { cracks[i] = nil }
        for id in players.keys.sorted() {
            guard let p = players[id] else { continue }
            let dx = p.dx
            if dx != 0 { p.direction = dx }
            if p.immunity > 0 { p.immunity -= 1 }
            if family == 4 {
                if p.pressed & 8 != 0 {
                    p.role = Player.Role(rawValue:(p.role.rawValue+1)%3) ?? .wing
                }
                if p.cooldown>0 { p.cooldown -= 1 }
                if p.role == .gunner && (p.buttons | p.pressed) & 16 != 0 && p.cooldown == 0 {
                    shots.append(Shot(x:p.x+20*p.direction,y:Int(p.y)+24,dx:12*p.direction))
                    p.cooldown = 12
                }
            }
            if p.pressed & 4 != 0 && p.grounded {
                p.velocity = family == 4 && p.role == .wing ? 18 : 13
                p.grounded = false
            }
            if family == 0 && p.pressed & 8 != 0 { take(p) }
            p.pressed = 0
            let limit = family == 0 && p.x < wall && p.y<Double(stage.ledges[1].top) ? wall-1 : stage.width-22
            p.x = min(limit,max(22,p.x+p.speed))
            var floor = -1000.0
            if family == 1 && p.x<=padEnd+12 && p.y>=100 { floor = 100 }
            var landing: Int?
            for (i,l) in stage.ledges.enumerated() where !missing(i) {
                let margin = family == 0 ? 0 : 12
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
            for q in players.values where q !== p && q.grounded && abs(q.x-p.x)<28 && p.y>=q.y+49 {
                floor = max(floor,q.y+49)
            }
            p.velocity -= 0.68
            p.y += p.velocity
            p.grounded = p.y<=floor
            if p.grounded { p.y = floor; p.velocity = 0 }
            if p.grounded, let i = landing, floor == stage.ledges[i].height(p.x) {
                switch stage.ledges[i].kind {
                case .ice: if cracks[i] == nil { cracks[i] = frame }
                case .spring: p.velocity = 20; p.grounded = false
                case .normal: break
                }
            }
            if p.y < -50 { respawn(p); continue }
            if p.immunity == 0 {
                let hitWheel = wheels.contains { abs(p.x-$0.x)<36 && abs(p.y+24-Double($0.y))<41 }
                let hitMonster = monsters.contains { abs(p.x-$0.x)<38 && abs(p.y+24-Double($0.y))<42 }
                if hitWheel || hitMonster { respawn(p); continue }
            }
            if family == 4 && p.role != .shield {
                for x in beams where abs(p.x-x)<23 {
                    p.x = p.speed < 0 ? x+23 : x-23
                }
            }
            if abs(p.x-stage.goal)<=65 && p.y==stage.ledges.last!.height(p.x) { won = true }
        }
        moveBoxes()
    }
}

// Camera coordinates are in world points. Clamp after smoothing to keep late joiners visible.
struct TeamCamera {
    var x = 640.0, y = 360.0, scale = 1.0
    mutating func follow(_ game:Game) {
        var left = Double.infinity, right = -Double.infinity
        var low = Double.infinity, high = -Double.infinity
        for p in game.players.values {
            left = min(left,Double(p.x)-85)
            right = max(right,Double(p.x)+85)
            low = min(low,p.y-55)
            high = max(high,p.y+140)
        }
        guard !game.players.isEmpty else { self = TeamCamera(); return }
        let target = min(1,1280/(right-left),460/(high-low))
        scale = min(target,scale+(target-scale)*0.065)
        let half = 640/scale
        let center = max(half,min(Double(game.stage.width)-half,(left+right)/2))
        x = max(right-half,min(left+half,x+(center-x)*0.11))
        let vertical = max(360/scale,(low+high)/2+80/scale)
        y = max(high-150/scale,min(low+310/scale,y+(vertical-y)*0.1))
    }
}
