let game = Game()
func step(_ b:Int, _ count:Int = 1) {
    game.control(0,b)
    for _ in 0..<count { game.tick() }
}
step(2,35)
step(8)
game.leave(0)
precondition(game.boxes.count == 4 && game.players.isEmpty)
let run = Game()
func move(_ b:Int, _ n:Int = 1) {
    run.control(0,b)
    for _ in 0..<n { run.tick() }
}
for (x,target) in [(608,772),(488,680),(364,772)] {
    let start = run.players[0]?.x ?? 100
    move(start>x ? 1:2,abs(x-start)/4)
    move(8)
    precondition(run.players[0]!.carrying)
    move(2,(target-x)/4)
    move(8)
}
precondition(run.boxes.contains(Box(x:839,y:188)))
precondition(run.boxes.contains(Box(x:747,y:100)))
move(1,28)
for _ in 0..<3 { move(6); move(2,32) }
move(2,50)
precondition(run.won)
print("Muren OK")
let party = Game()
for id in -12...1 { party.control(id,0) }
precondition(party.players.count == 14)
party.control(-1,6)
party.tick()
precondition(party.players[-1]!.y > 100 && party.players[-1]!.x > 100)
party.leave(-1)
precondition(party.players.count == 13)
print("Spelarantal och samtidig gång/hopp OK")
run.control(-1,2)
run.restart()
precondition(!run.won && run.boxes == Game.initialBoxes)
precondition(Set(run.players.keys) == [0,-1])
precondition(run.players.values.allSatisfy { $0.x == 100 && !$0.carrying && $0.buttons == 0 })
print("Omstart OK")

func release(_ input:Int, obstacles:[Box] = []) -> Game {
    let g = Game()
    g.boxes = obstacles
    g.control(0,input | 8)
    g.players[0]!.carrying = true
    g.tick()
    return g
}
let slide = release(2)
precondition(slide.boxes[0].x == 171)
for _ in 0..<30 { slide.tick() }
precondition(slide.boxes[0] == Box(x:201,y:100))
let collision = release(2,obstacles:[Box(x:270,y:100)])
for _ in 0..<30 { collision.tick() }
precondition(collision.boxes.last == Box(x:182,y:100))
let up = release(4)
let arc = release(6)
for _ in 0..<10 { up.tick(); arc.tick() }
precondition(up.boxes[0].x == 100 && up.boxes[0].y > 180)
precondition(arc.boxes[0].x > 140 && arc.boxes[0].y == up.boxes[0].y)
for _ in 0..<50 { arc.tick() }
precondition(arc.boxes[0].y == 100 && arc.boxes[0].vx == 0)
let sprint = Game()
for b in [2,0,2,2] { sprint.control(0,b); sprint.tick() }
precondition(sprint.players[0]!.x == 118)
sprint.control(0,0)
for _ in 0..<20 { sprint.tick() }
sprint.control(0,2)
sprint.tick()
precondition(sprint.players[0]!.x == 122)
print("Glid, kollision, kast och sprint OK")

func clearStage(_ index:Int, delay:Int = 0) -> Bool {
    let g = Game()
    g.randomPhase = { 0.6 }
    g.select(index)
    g.control(0,0)
    let p = g.players[0]!
    func input(_ b:Int) { g.control(0,b); g.tick() }
    func walk(_ x:Int) {
        for _ in 0..<600 {
            if g.won || abs(p.x-x)<4 { break }
            input(p.x<x ? 2:1)
        }
        input(0)
    }
    func jump(_ x:Int) {
        for i in 0..<90 {
            let b = abs(p.x-x)<4 ? 0 : (p.x<x ? 2:1)
            input(b | (i==0 ? 4:0))
            if p.grounded || g.won { break }
        }
        input(0)
    }
    switch g.family {
    case 0:
        if index == 1 {
            walk(400); input(8); walk(500); input(8)
            jump(570); jump(650); walk(870); jump(965)
            walk(1100); jump(1210); walk(1320); jump(1420)
        } else {
            let places = index == 0 ? [(608,772),(488,680),(364,772)] : [(810,964),(810,872),(545,964)]
            for (x,target) in places { walk(x); input(8); walk(target); input(8) }
            let delta = index == 0 ? 0 : 192
            walk(660+delta)
            jump(748+delta); jump(840+delta); jump(935+delta)
            if index == 2 { walk(1270); jump(1640); walk(1790); jump(1890) }
        }
    case 1:
        for _ in 0..<delay { input(0) }
        walk(g.padEnd-8); jump(g.padEnd+126)
        for i in 1..<g.stage.ledges.count {
            let from = g.stage.ledges[i-1], to = g.stage.ledges[i]
            let target = (max(from.left,to.left)+min(from.right,to.right))/2
            for _ in 0..<400 {
                if p.immunity>0 { return false }
                if p.y == to.height(p.x) && (p.grounded || g.stage.boostRow == i) { break }
                let near = g.wheels.contains { w in
                    w.row==i-1 && w.direction*(p.x-w.x)>0 && abs(p.x-w.x)<100
                }
                let dx = abs(p.x-target)<4 ? 0 : (p.x<target ? 2:1)
                input(dx | (p.grounded && (near || dx==0) ? 4:0))
            }
            if p.y != to.height(p.x) { return false }
        }
        if index == 5 {
            for _ in 0..<350 {
                if g.won { break }
                let near = g.wheels.contains { $0.row==9 && $0.x>p.x && $0.x-p.x<100 }
                input(2 | (near && p.grounded ? 4:0))
            }
        }
    case 2:
        let path = [[300,600,860,670,420,180,400,670,930,700],
                    [300,100,310,550,775,550,325,550],
                    [850,650,455,250,85,255,460,665,875,1120]][g.variation]
        for x in path {
            guard let base = g.stage.ledges.first(where:{ Double($0.top)==p.y && p.x >= $0.left-12 && p.x <= $0.right+12 }) else { return false }
            walk(max(base.left+6,min(base.right-6,x>p.x ? x-90 : x+90)))
            jump(x)
        }
    case 3:
        for _ in 0..<delay { input(0) }
        if index == 9 {
            walk(370); jump(500); walk(730); jump(1200)
            walk(1430); jump(1580); walk(1760); jump(2250)
            walk(2350); jump(2450)
        } else if index == 10 {
            walk(200); jump(770)
            for _ in 0..<45 { input(2) }
            walk(975); jump(1110); walk(1310); jump(1450); walk(1640); jump(2040)
        } else {
            for (edge,dest) in [(230,325),(440,550),(680,790),(910,1050),(1210,1700),
                                (1790,1910),(2030,2140),(2250,2370),(2490,2620)] {
                walk(edge); jump(dest)
            }
        }
    case 4:
        func switchRole() { input(8); input(0) }
        func shoot() {
            switchRole(); switchRole()
            let before = g.monsters.count
            for _ in 0..<45 { input(4) }
            precondition(g.monsters.count < before)
            switchRole()
        }
        if index == 12 {
            shoot()
            walk(395); jump(480); shoot(); switchRole(); walk(970); jump(1070)
            walk(1325); switchRole(); switchRole(); jump(1420); shoot(); switchRole()
        } else if index == 13 {
            shoot(); switchRole(); walk(750); jump(850); switchRole(); switchRole()
            shoot(); switchRole(); walk(1230); switchRole(); switchRole(); jump(1330)
            walk(1630); jump(1730); shoot(); switchRole()
        } else {
            walk(225); jump(325); shoot(); switchRole()
            walk(780); switchRole(); switchRole(); jump(885)
            walk(1220); jump(1320); shoot(); switchRole()
            walk(1830); switchRole(); switchRole(); jump(1930); shoot(); switchRole()
        }
    default: break
    }
    walk(g.stage.goal)
    if !g.won { print(g.stage.name,p.x,p.y); return false }
    print(g.stage.name,delay)
    var camera = TeamCamera()
    camera.follow(g)
    g.control(-2,0)
    camera.follow(g)
    for player in g.players.values {
        let x = 640+(Double(player.x)-camera.x)*camera.scale
        let y = 360+(player.y-camera.y)*camera.scale
        precondition(x>10 && x<1270 && y>=49 && y<510)
    }
    g.advance()
    precondition(!g.won && g.players.count==2 && g.index==(index+1)%15)
    return true
}
for index in 0..<15 {
    let wait = [3:116,4:171,5:96,10:50][index] ?? 0
    precondition(clearStage(index,delay:wait))
}
let ice = Game()
ice.select(6)
ice.control(0,0)
ice.players[0]!.x = 300
ice.players[0]!.y = 195
for _ in 0..<75 { ice.tick() }
precondition(ice.missing(1) && ice.players[0]!.y < 195)
for _ in 0..<140 { ice.tick() }
precondition(!ice.missing(1))
for shieldID in [-1,1] {
    let laser = Game()
    laser.select(13)
    laser.control(0,0)
    let walker = laser.players[0]!
    walker.x = 230
    laser.tick()
    precondition(walker.x == 100)
    laser.control(shieldID,12)
    let shield = laser.players[shieldID]!
    shield.x = 230
    walker.x = 200
    laser.control(0,2)
    for _ in 0..<15 { laser.tick() }
    precondition(walker.x == 260 && laser.beamBottom(230)>200)
    laser.leave(shieldID)
    walker.x = 230
    laser.tick()
    precondition(walker.x == 100 && laser.beamBottom(230)==100)
    laser.control(0,8); laser.tick()
    laser.control(0,0); laser.tick()
    laser.control(0,12); laser.tick()
    precondition(walker.grounded && walker.y == 100 && laser.shots.count == 1)
}
print("Laser, skydd och skjutknapp OK")
for n in 3...5 {
    let c = Game()
    c.select(n)
    c.control(0,0)
    c.control(1,0)
    c.tick()
    let first = c.wheels[0]
    let player = c.players[0]!
    player.x = first.x
    player.y = Double(first.y-21)
    c.players[1]!.x = 50
    c.tick()
    precondition(player.x == 100 && player.y == 100 && c.players[1]!.x == 50)
    let untouched = c.boxes
    var breaks = 0
    c.sound = { if $0 == .hit { breaks += 1 } }
    var rows = Set<Int>()
    var reachedHole = false
    for _ in 0..<6000 {
        guard let wheel = c.wheels.first else { c.tick(); continue }
        let ramp = c.stage.ledges[wheel.row]
        precondition(wheel.direction == ramp.downhill)
        precondition((ramp.height(ramp.right)-ramp.height(ramp.left))*Double(wheel.direction)<0)
        if wheel.fall == 0 {
            precondition(abs(Double(wheel.y-21)-ramp.height(wheel.x))<=0.501)
            precondition(wheel.x >= ramp.left-22 && wheel.x <= ramp.right+22)
        }
        rows.insert(wheel.row)
        if wheel.y < 60 && wheel.row == 0 {
            precondition((c.padEnd+21...c.padEnd+89).contains(wheel.x))
            reachedHole = true
            break
        }
        c.tick()
    }
    precondition(reachedHole && rows.count == c.stage.ledges.count)
    if n == 5 { precondition(untouched.count == 5 && untouched == c.boxes && breaks == 0) }
}
print("Kugghjul och individuell omstart OK")
let air = Game()
air.select(14)
air.control(0,4)
let flyer = air.players[0]!
flyer.x = 225
for _ in 0..<12 { air.tick() }
let rising = flyer.velocity
air.control(0,8); air.tick()
air.control(0,0); air.tick()
air.control(0,12); air.tick()
precondition(!flyer.grounded && flyer.role == .gunner && air.shots.count == 1)
precondition(abs(flyer.velocity - (rising - 3*0.68)) < 0.001)
let count = air.monsters.count
air.control(0,0)
for _ in 0..<35 { air.tick() }
precondition(air.monsters.count == count-1)
print("Figurbyte och träff i högt hopp OK")

for index in 0...2 {
    let level = Game()
    level.select(index)
    level.control(0,0)
    let p = level.players[0]!
    let original = level.boxes.count
    p.x = Int(level.boxes.first!.x)
    level.take(p)
    precondition(p.carrying)
    let last = level.stage.ledges.last!
    p.x = last.left+8
    p.y = Double(last.top)
    level.take(p)
    for _ in 0..<45 { level.tick() }
    precondition(level.boxes.count == original)
    precondition(level.boxes.last == Box(x:Double(last.left+75),y:Double(last.top)))
    level.take(p)
    precondition(p.carrying)
    if index != 0 {
        let wall = level.stage.ledges[1]
        p.x = wall.right-37
        p.y = Double(wall.top)
        level.take(p)
        for _ in 0..<10 { level.tick() }
        precondition(level.boxes.last!.y < Double(wall.top))
        for _ in 0..<90 { level.tick() }
        precondition(level.boxes.count == original && level.boxes.last == Box(x:170,y:100))
    }
}
let spiral = Game()
spiral.select(4)
spiral.control(0,0)
let runner = spiral.players[0]!
runner.x = 700
for _ in 0..<200 {
    spiral.control(0,runner.grounded ? 4 : 0)
    spiral.tick()
    precondition(runner.y<250)
}
let cues = Game()
var heard = [Cue]()
cues.sound = { heard.append($0) }
cues.control(0,0)
cues.players[0]!.x = 240
for b in [8,0,8,4] { cues.control(0,b); cues.tick() }
precondition(heard == [.lift,.drop,.jump])
print("Lådor på slutplattformar, ersättning, Spiralen och ljudhändelser OK")
let rooftop = Game()
rooftop.randomPhase = { 0.6 }
rooftop.select(9)
rooftop.control(0,2)
rooftop.tick()
let hero = rooftop.players[0]!
precondition(hero.stridePhase > 0)
rooftop.control(0,0)
rooftop.tick()
precondition(hero.stridePhase == 0)
let bat = rooftop.bats[0]
hero.x = Int(bat.x)
hero.y = bat.y-24
rooftop.tick()
precondition(hero.x == 100 && hero.immunity > 0)
for _ in 0..<40 { rooftop.tick() }
precondition(abs(rooftop.bats[0].x-bat.x)>20 && abs(rooftop.bats[0].y-bat.y)>5)
print("Gång, flygbana och fladdermusträff OK")
let portable = Game()
portable.select(5)
let homes = portable.boxes
portable.control(0,8)
let carrier = portable.players[0]!
carrier.x = 135
carrier.y = homes[4].y
portable.tick()
precondition(carrier.carrying && portable.boxes.count == 4)
portable.control(0,2)
for _ in 0..<42 { portable.tick() }
portable.control(0,8)
portable.tick()
precondition(!carrier.carrying && portable.boxes.last!.x == 370)
portable.leave(0)
portable.control(1,0)
for _ in 0..<400 { portable.tick() }
precondition(portable.boxes == homes && portable.wheels.count == 1)
let walker = Player()
for phase in [0.1,1.3,2.7,4.0,5.8] {
    walker.stridePhase = phase
    for side in [-1.0,1.0] {
        walker.direction = 1
        let r = walker.footPose(side:side)
        walker.direction = -1
        let l = walker.footPose(side:side)
        precondition(l.x == -r.x && l.y == r.y && l.angle == -r.angle)
    }
}
print("Flyttbar låda, återkomst och speglade steg OK")

let pickup = Game()
pickup.select(5)
for (i,spot) in pickup.stage.crateSpots.enumerated() {
    for offset in [-50,0,50] {
        pickup.restart()
        pickup.control(0,8)
        let player = pickup.players[0]!
        player.x = spot.1 + offset
        player.y = pickup.stage.ledges[spot.0].height(player.x)
        pickup.tick()
        precondition(player.carrying && player.carriedHome == i)
        precondition(pickup.boxes.count == 4 && !pickup.boxes.contains { $0.home == i })
    }
}
pickup.select(1)
pickup.control(0,8)
pickup.players[0]!.x = 275
pickup.tick()
precondition(pickup.players[0]!.carrying && pickup.boxes.contains(Box(x:275,y:100)))
precondition(!pickup.boxes.contains(Box(x:275,y:188)))
print("Alla fem lådor från tre positioner och staplade lådor OK")

let flight = Game()
flight.select(12)
flight.control(0,4)
let wing = flight.players[0]!
precondition(wing.wingAngle == 0)
var angles = [Double]()
for _ in 0..<55 {
    flight.tick()
    if !wing.grounded { angles.append(wing.wingAngle) }
}
precondition(angles.contains { $0 > 0.5 } && angles.contains { $0 < -0.5 })
precondition(wing.grounded && wing.wingAngle == 0)
print("Vingslag och landning OK")
