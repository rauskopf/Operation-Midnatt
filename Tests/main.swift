let game = Game()
func step(_ b:Int, _ count:Int = 1) {
    game.control(0,b)
    for _ in 0..<count { game.tick() }
}
step(2,35)
step(8)
game.leave(0)
precondition(game.boxes.count == 4 && game.players.isEmpty)
var leaveHold = LeaveHold.idle
precondition(!leaveHold.update(pressed:true,at:0))
precondition(!leaveHold.update(pressed:false,at:2.9))
precondition(!leaveHold.update(pressed:true,at:3))
precondition(!leaveHold.update(pressed:true,at:5.99))
precondition(leaveHold.update(pressed:true,at:6))
precondition(!leaveHold.update(pressed:true,at:7))
precondition(!leaveHold.update(pressed:false,at:8))
precondition(!leaveHold.update(pressed:true,at:9))
precondition(leaveHold.update(pressed:true,at:12))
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
precondition(run.boxes.contains { $0.x == 839 && $0.y == 188 })
precondition(run.boxes.contains { $0.x == 747 && $0.y == 100 })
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
precondition(!run.won && run.boxes.map { $0.x } == Game.initialBoxes.map { $0.x })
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

// The original route scripts number only the three regular courses per world.
extension Game {
    func selectRegular(_ n:Int) { select(n+n/3) }
}
func clearStage(_ index:Int, delay:Int = 0) -> Bool {
    let g = Game()
    g.randomPhase = { 0.6 }
    g.selectRegular(index)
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
            let before = g.monsters.filter { $0.timer.activeAt <= g.frame }.count
            for _ in 0..<45 { input(4) }
            precondition(g.monsters.filter { $0.timer.activeAt <= g.frame }.count < before)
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
    for _ in 0..<180 { camera.follow(g) }
    for player in g.players.values {
        let x = 640+(Double(player.x)-camera.x)*camera.scale
        let y = 360+(player.y-camera.y)*camera.scale
        precondition(x>10 && x<1270 && y>=49 && y<510)
    }
    g.advance()
    precondition(!g.won && g.players.count==2 && g.index==index+index/3+1)
    return true
}
for index in 0..<15 {
    let wait = [3:176,4:231,5:156,10:50][index] ?? 0
    precondition(clearStage(index,delay:wait))
}
let ice = Game()
ice.selectRegular(6)
ice.control(0,0)
ice.players[0]!.x = 300
ice.players[0]!.y = 195
for _ in 0..<75 { ice.tick() }
precondition(ice.missing(1) && ice.players[0]!.y < 195)
for _ in 0..<140 { ice.tick() }
precondition(!ice.missing(1))
for shieldID in [-1,1] {
    let laser = Game()
    laser.selectRegular(13)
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
    c.selectRegular(n)
    c.control(0,0)
    c.control(1,0)
    c.tick()
    let first = c.wheels[0]
    precondition(Double(first.y) > c.stage.ledges[first.row].height(first.x)+210)
    let player = c.players[0]!
    player.x = first.x
    player.y = Double(first.y-21)
    c.players[1]!.x = 50
    c.tick()
    precondition(player.x == 100 && player.y == 100 && c.players[1]!.x == 50)
    let untouched = c.boxes
    var breaks = 0
    c.sound = { if $0 == .crash { breaks += 1 } }
    var rows = Set<Int>()
    var reachedHole = false
    for _ in 0..<6000 {
        guard let wheel = c.wheels.first else { c.tick(); continue }
        let ramp = c.stage.ledges[wheel.row]
        precondition(wheel.direction == ramp.downhill)
        precondition((ramp.height(ramp.right)-ramp.height(ramp.left))*Double(wheel.direction)<0)
        if wheel.entry == 0 && wheel.fall == 0 {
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
air.selectRegular(14)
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
let count = air.monsters.filter { $0.timer.activeAt <= air.frame }.count
air.control(0,0)
for _ in 0..<35 { air.tick() }
precondition(air.monsters.filter { $0.timer.activeAt <= air.frame }.count == count-1)
print("Figurbyte och träff i högt hopp OK")

for index in 0...2 {
    let level = Game()
    level.selectRegular(index)
    level.control(0,0)
    let p = level.players[0]!
    let original = level.boxes.count
    let origins = level.boxes
    p.x = Int(level.boxes.first!.x)
    level.take(p)
    let originalBox = origins[p.carriedHome!]
    precondition(p.carrying)
    let last = level.stage.ledges.last!
    p.x = last.left+8
    p.y = Double(last.top)
    level.take(p)
    for _ in 0..<45 { level.tick() }
    precondition(level.boxes.count == original)
    precondition(level.boxes.last == Box(x:Double(last.left+75),y:Double(last.top),home:originalBox.home))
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
        precondition(level.boxes.count == original && level.boxes.last == originalBox)
    }
}
let spiral = Game()
spiral.selectRegular(4)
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
rooftop.selectRegular(9)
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
portable.selectRegular(5)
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
pickup.selectRegular(5)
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
pickup.selectRegular(1)
pickup.control(0,8)
pickup.players[0]!.x = 275
pickup.tick()
precondition(pickup.players[0]!.carrying && pickup.boxes.contains(Box(x:275,y:100,home:0)))
precondition(!pickup.boxes.contains(Box(x:275,y:188,home:1)))
print("Alla fem lådor från tre positioner och staplade lådor OK")

let flight = Game()
flight.selectRegular(12)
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

// Build with real jump inputs, including a third player jumping from the middle.
for ids in [[3,0,-1],[-1,0,3]] {
    let tower = Game()
    let (a,b,c) = (ids[0],ids[1],ids[2])
    func press(_ id:Int,_ buttons:Int,_ frames:Int = 1) {
        tower.control(id,buttons)
        for _ in 0..<frames { tower.tick() }
    }
    press(a,0)
    press(b,4,40)
    press(c,4,40)
    press(c,0)
    press(c,4,40)
    press(c,0)
    press(b,0)
    let base = tower.players[a]!, mid = tower.players[b]!, top = tower.players[c]!
    func together() {
        precondition(mid.standingOn == a && top.standingOn == b)
        precondition(mid.x == base.x && top.x == mid.x)
        precondition(mid.y == base.y+49 && top.y == mid.y+49)
        precondition(top.stridePhase == 0 && mid.stridePhase == 0)
    }
    together()
    press(a,2,5)
    together()
    precondition(top.x == 120)
    press(a,0)
    press(a,2,3)
    together()
    precondition(top.x == 141)
    press(a,4)
    for _ in 0..<42 { together(); tower.tick() }
    precondition(base.grounded && base.y == 100)
    press(a,1,6)
    together()
    press(b,4)
    precondition(mid.standingOn == nil && top.standingOn == b && top.y == mid.y+49)
    tower.leave(b)
    tower.tick()
    precondition(top.standingOn == nil && !top.grounded)
}
print("Spelartorn med gång, sprint, hopp och avhopp OK")
let pair = Game()
pair.control(1,0)
pair.control(2,4)
for _ in 0..<40 { pair.tick() }
pair.control(2,2)
for _ in 0..<8 { pair.tick() }
precondition(pair.players[2]!.standingOn == nil && pair.players[2]!.y < 149)
pair.selectRegular(13)
let lower = pair.players[1]!, upper = pair.players[2]!
lower.x = 195
upper.x = 181
upper.y = 149
pair.tick()
precondition(upper.standingOn == 1)
pair.control(1,2)
for _ in 0..<4 { pair.tick() }
precondition(lower.x == 100 && upper.x == 197)
pair.tick()
precondition(upper.x == 197 && upper.standingOn == nil)
print("Gå av tornet och stanna kvar vid laserträff OK")

// Test both ends of each course independently of random enemies.
for index in Stage.all.indices where index%4 != 3 {
    let course = Game()
    course.select(index)
    let stage = course.stage
    let retreat = stage.start > stage.width/2 ? 2 : 1
    course.control(0,retreat)
    let p = course.players[0]!
    for _ in 0..<260 { course.tick() }
    let boundary = retreat == 1 ? stage.leftEdge+22 : stage.rightEdge-22
    precondition(p.x == boundary && p.grounded && p.y == 100)
    precondition(abs(p.x-stage.start)>400)

    let last = stage.ledges.last!
    let direction = stage.goal-last.left < last.right-stage.goal ? -1 : 1
    let movement = direction == 1 ? 2 : 1
    for jump in [true,false] {
        course.restart()
        let rider = course.players[0]!
        rider.immunity = 100
        rider.x = stage.goal-direction*62
        rider.y = last.height(rider.x)
        course.control(0,movement | (jump ? 4 : 0))
        for _ in 0..<70 {
            course.tick()
            if course.won || rider.y < Double(last.top) { break }
        }
        precondition(course.won != jump)
        if jump {
            precondition(direction*(rider.x-stage.goal)>70)
            precondition(rider.y < Double(last.top) && !rider.grounded)
        }
    }
}
print("Startväggar, målgång och hopp förbi mål på alla banor OK")

for index in Stage.all.indices {
    let course = Game()
    course.select(index)
    var camera = TeamCamera()
    course.control(0,0)
    for _ in 0..<90 { course.tick(); camera.follow(course) }
    precondition(camera.x == 640 && camera.scale == 1)
    let p = course.players[0]!
    let reverse = course.stage.start > course.stage.width/2 ? 2 : 1
    course.control(0,reverse)
    for _ in 0..<250 { course.tick(); camera.follow(course) }
    precondition(reverse == 1 ? camera.x < 640 : camera.x > 640)
    precondition(abs(Double(p.x)-camera.x)*camera.scale <= 595,
                 "Spelaren nära bildkanten på bana \(index+1): \(p.x), kamera \(camera.x)")
    course.restart()
    camera.follow(course)
    precondition(camera.x == 640 && camera.scale == 1)
}
print("Startutsnitt, bakåtrörelse och omstart på alla banor OK")

let cameraGame = Game()
cameraGame.select(12)
cameraGame.control(0,0)
cameraGame.control(1,0)
let falling = cameraGame.players[1]!
falling.x = 2300
var teamCamera = TeamCamera()
teamCamera.follow(cameraGame)
precondition(teamCamera.scale > 0.95 && teamCamera.scale < 1)
for _ in 0..<60 { teamCamera.follow(cameraGame) }
let wide = teamCamera
precondition(wide.scale < 0.6)
falling.y = -51
cameraGame.tick()
precondition(falling.hearts == 2 && falling.x == cameraGame.stage.start)
teamCamera.follow(cameraGame)
precondition(teamCamera.scale > wide.scale && teamCamera.scale-wide.scale < 0.01)
precondition(abs(teamCamera.x-wide.x) < 35)
for _ in 0..<59 { teamCamera.follow(cameraGame) }
precondition(teamCamera.scale < 0.75)
for _ in 0..<600 { teamCamera.follow(cameraGame) }
precondition(teamCamera.scale > 0.99)

falling.x = 440
let teammate = cameraGame.players[0]!
teammate.x = 1120
teammate.y = 320
for _ in 0..<120 { teamCamera.follow(cameraGame) }
let abovePit = teamCamera
var withoutFall = abovePit
falling.y = 0
for _ in 0..<15 { teamCamera.follow(cameraGame) }
falling.y = 100
for _ in 0..<15 { withoutFall.follow(cameraGame) }
precondition(teamCamera.y == withoutFall.y && teamCamera.scale == withoutFall.scale)
print("Mjuk lagkamera vid dödsfall, långsam inzoomning och oförändrat utsnitt över hål OK")

for index in Stage.all.indices {
    let course = Game()
    course.select(index)
    for direction in [-1,1] {
        course.restart()
        course.control(0,direction < 0 ? 1:2)
        let p = course.players[0]!
        let edge = direction < 0 ? course.stage.leftEdge+22 : course.stage.rightEdge-22
        p.x = edge-direction*25
        p.y = 230
        p.grounded = false
        for _ in 0..<45 { course.tick() }
        let ground = direction == 1 && course.family == 1 ? 119.0 : 100.0
        precondition(p.x == edge && p.y == ground && p.grounded)
    }
    let steps = course.sideFloors.filter { course.stage.hasGoalWall && $0.top > 100 }
    if !steps.isEmpty {
        let p = course.players[0]!
        func goLeft(_ target:Int, jump:Bool) {
            for frame in 0..<100 {
                course.control(0,(p.x > target ? 1:0) | (frame == 0 && jump ? 4:0))
                course.tick()
                if p.x <= target && p.grounded { break }
            }
        }
        goLeft(steps.last!.right+20,jump:false)
        for step in steps.reversed() {
            goLeft(step.left+8,jump:true)
            precondition(p.y == Double(step.top))
        }
        goLeft(course.stage.width-2,jump:true)
        precondition(p.y == Double(course.stage.ledges.last!.top))
        goLeft(course.stage.goal,jump:false)
        precondition(course.won)
    }
}
print("Sidogolv, väggar och returtrappor OK")

// Cross the entire base of Tvillingtopparna in both directions.
let twins = Game()
twins.selectRegular(7)
for b in [1,2] {
    twins.control(0,b)
    let p = twins.players[0]!
    for _ in 0..<500 {
        twins.tick()
        precondition(p.grounded && p.y == 100 && p.respawnFrame == -1)
    }
    precondition(p.x == (b == 1 ? twins.stage.leftEdge+22 : twins.stage.rightEdge-22))
}
for index in Stage.all.indices {
    let course = Game()
    course.select(index)
    course.control(0,1)
    let p = course.players[0]!
    p.x = course.stage.rightEdge-22
    p.y = course.family == 1 ? 119 : 100
    for _ in 0..<110 {
        course.tick()
        precondition(p.grounded && p.y >= 100 && p.respawnFrame == -1)
    }
    if course.stage.hasGoalWall {
        precondition(p.x == course.stage.width+19 && p.y == 100)
    } else {
        precondition(p.x < course.stage.width)
    }
}
print("Obrutet golv på bana 10 och alla högerskarvar OK")

for index in Stage.all.indices {
    let g = Game()
    g.select(index)
    precondition(!g.boxes.isEmpty)
    let box = g.boxes[0]
    g.control(1,g.family == 4 ? 16 : 8)
    let p = g.players[1]!
    p.x = Int(box.x)
    p.y = box.y
    g.tick()
    precondition(p.carrying && p.hearts == 3)
}

let lives = Game()
lives.selectRegular(13)
lives.control(0,0)
let spirit = lives.players[0]!
for remaining in [2,1,0] {
    spirit.x = 230
    lives.tick()
    precondition(spirit.hearts == remaining && spirit.x == 100)
}
spirit.x = 230
lives.control(0,12)
lives.tick()
precondition(spirit.ghost && spirit.x == 230 && lives.shots.isEmpty)
precondition(spirit.role == .shield)
lives.control(0,0)
lives.tick()
lives.control(0,12)
lives.tick()
precondition(spirit.role == .gunner && lives.shots.isEmpty)
lives.control(0,0)
lives.tick()
lives.control(0,8)
lives.tick()
precondition(spirit.role == .wing)
spirit.x = lives.stage.goal
spirit.y = Double(lives.stage.ledges.last!.top)
lives.tick()
precondition(!lives.won)
spirit.x = 110
spirit.y = 100
lives.control(1,0)
let visitor = lives.players[1]!
visitor.x = spirit.x
visitor.y = spirit.y+49
lives.tick()
precondition(!visitor.grounded && visitor.standingOn == nil)
lives.heartRoll = { true }
let home = lives.boxes[0]
visitor.x = Int(home.x)
visitor.y = home.y
lives.control(1,16)
lives.tick()
precondition(visitor.hearts == 3 && lives.pickups.count == 1)
spirit.x = Int(home.x)
spirit.y = home.y
spirit.velocity = 0
lives.control(0,0)
lives.tick()
precondition(spirit.ghost && lives.pickups.count == 1 && lives.pickups[0].y > home.y+88)
var lifeSounds = [Cue]()
lives.sound = { lifeSounds.append($0) }
lives.control(0,4)
for _ in 0..<12 { lives.tick() }
precondition(lifeSounds.contains(.heart))
precondition(!spirit.ghost && spirit.hearts == 1 && lives.pickups.isEmpty)
lives.won = true
lives.advance()
precondition(lives.players[0]!.hearts == 1 && lives.players[1]!.hearts == 3)
print("Tre liv, spökregler, hjärtan och återupplivning OK")

let loot = Game()
loot.selectRegular(6)
var rolls = 0
loot.heartRoll = { rolls += 1; return true }
loot.control(0,0)
let lifter = loot.players[0]!
lifter.hearts = 0
let spawn = loot.boxes[0]
let lootHomes = Set(loot.boxes.compactMap(\.home))
lifter.x = Int(spawn.x)
lifter.direction = -1
loot.take(lifter)
lifter.x += 67
loot.take(lifter)
lifter.x = Int(spawn.x)
loot.take(lifter)
precondition(rolls == 1 && lifter.carriedHome == spawn.home)
lifter.y = 300
lifter.grounded = false
loot.take(lifter)
lifter.x = 500
for _ in 0..<90 { loot.tick() }
precondition(loot.boxes.contains(spawn) && Set(loot.boxes.compactMap(\.home)) == lootHomes)
lifter.x = Int(spawn.x)
loot.take(lifter)
precondition(lifter.carriedHome == spawn.home && rolls == 2 && loot.pickups.count == 2)
print("En chans per låda, högt fall och ny chans OK")

let flightTest = Game()
flightTest.randomPhase = { 0 }
flightTest.selectRegular(9)
flightTest.control(0,0)
let jumper = flightTest.players[0]!
let victim = flightTest.bats[0]
jumper.x = Int(victim.x)
jumper.y = victim.y+15
jumper.velocity = -8
jumper.grounded = false
flightTest.tick()
precondition(jumper.velocity > 0 && jumper.hearts == 3)
let timer = flightTest.bats[0].timer
precondition(timer.opacity(600)==0 && timer.opacity(601)==0.35 && timer.opacity(780)==0.35 && timer.opacity(781)==1)
jumper.x = 100
while flightTest.frame < 601 { flightTest.tick() }
func touchBat() {
    let bat = flightTest.bats[0]
    jumper.x = Int(bat.x)
    jumper.y = bat.y-24
    jumper.velocity = 0
    flightTest.tick()
}
touchBat()
precondition(jumper.hearts == 3)
jumper.x = 100
while flightTest.frame < 780 { flightTest.tick() }
touchBat()
precondition(jumper.hearts == 2)
jumper.hearts = 0
jumper.immunity = 0
touchBat()
precondition(jumper.ghost && jumper.x != 100 && flightTest.bats[0].timer.activeAt == 781)
print("Fladdermusstuds, tio sekunders frånvaro och tre spöksekunder OK")

let patrol = Game()
patrol.selectRegular(12)
patrol.control(0,8)
patrol.tick()
patrol.control(0,0)
patrol.tick()
patrol.control(0,12)
patrol.tick()
patrol.control(0,0)
for _ in 0..<30 { patrol.tick() }
let enemyTimer = patrol.monsters[0].timer
precondition(enemyTimer.visibleAt > 600 && enemyTimer.activeAt-enemyTimer.visibleAt == 180)
while patrol.frame < enemyTimer.visibleAt { patrol.tick() }
func touchPatrol() {
    patrol.players[0]!.x = patrol.monsters[0].x
    patrol.tick()
}
touchPatrol()
precondition(patrol.players[0]!.hearts == 3)
patrol.players[0]!.x = 100
while patrol.frame < enemyTimer.activeAt-1 { patrol.tick() }
touchPatrol()
precondition(patrol.players[0]!.hearts == 2)
print("Markmonster ofarligt under spöktiden och farligt efteråt OK")

for index in [3,4,6,8,9,10,11,12,13,14] {
    let course = Game()
    course.selectRegular(index)
    course.control(0,0)
    var camera = TeamCamera()
    camera.follow(course)
    let x = course.boxes[0].x
    precondition(index == 8 ? x-44 > camera.x+640 : x+44 < camera.x-640)
}
for index in [3,4,5] {
    for buttons in [8,10] {
        let clock = Game()
        clock.selectRegular(index)
        let ramp = clock.stage.ledges[0]
        clock.control(0,buttons)
        let p = clock.players[0]!
        p.carrying = true
        p.x = ramp.left+100
        p.y = ramp.height(p.x)
        for _ in 0..<20 { clock.tick() }
        let b = clock.boxes.last!
        precondition(b.y == ramp.height(Int(b.x.rounded())))
    }
}
for height in [263,264] {
    let fall = Game()
    var events = [Cue]()
    fall.sound = { events.append($0) }
    fall.boxes = [Box(x:100,y:Double(100+height),home:0)]
    for _ in 0..<50 { fall.tick() }
    precondition(events.contains(.crash) == (height == 264))
    precondition(fall.boxes.first!.x == (height == 264 ? 240 : 100))
}
let keys = Game()
keys.selectRegular(12)
keys.control(0,keys.keyboardBit(126)!)
let holder = keys.players[0]!
holder.x = Int(keys.boxes[0].x)
keys.tick()
precondition(holder.carrying && holder.role == .wing)
let carriedHome = holder.carriedHome
keys.control(0,keys.keyboardBit(125)!)
keys.tick()
precondition(holder.carrying && holder.role == .shield)
keys.control(0,0)
holder.x = 740
holder.y = 280
holder.role = .wing
keys.tick()
precondition(!holder.carrying && holder.x == 100 && keys.boxes.contains { $0.home == carriedHome && $0.x == 740 })
for index in [9,12] {
    for isGhost in [false,true] {
        let aim = Game()
        aim.randomPhase = { 0 }
        aim.selectRegular(index)
        aim.control(0,index == 9 ? 10 : 22)
        let thrower = aim.players[0]!
        thrower.hearts = isGhost ? 0 : 3
        let original = aim.boxes
        thrower.x = Int(original[0].x)
        thrower.y = original[0].y
        aim.take(thrower)
        var bursts = 0, crashes = 0
        aim.onShatter = { _ in bursts += 1 }
        aim.sound = { if $0 == .crash { crashes += 1 } }
        let targetX = index == 9 ? aim.bats[0].x : Double(aim.monsters[0].x)
        let targetY = index == 9 ? aim.bats[0].y : Double(aim.monsters[0].y)
        thrower.x = Int(targetX)-(index == 9 ? 80 : 210)
        thrower.y = index == 9 ? targetY-100 : 100
        thrower.grounded = index == 12
        for _ in 0..<35 { aim.tick() }
        let active = index == 9 ? aim.bats[0].timer.activeAt : aim.monsters[0].timer.activeAt
        precondition(bursts == 1 && crashes == bursts)
        precondition(aim.boxes.count == original.count && original.allSatisfy { aim.boxes.contains($0) })
        precondition(active > 780)
    }
}
print("Dolda lådor, ramper, fallhöjd, knappar, tappad låda och monsterträffar OK")

precondition(Stage.all.count == 20)
for index in Stage.all.indices {
    let course = Game()
    course.select(index)
    let homes = course.boxes
    precondition(homes.count >= 3, "För få lådor på bana \(index+1)")
    course.onShatter = { _ in preconditionFailure("En orörd låda förstördes på bana \(index+1)") }
    course.control(0,0)
    var sawBottomWheel = false
    for _ in 0..<(course.family == 1 ? 4_000 : 120) {
        course.tick()
        precondition(course.boxes == homes, "En orörd låda flyttades på bana \(index+1), bildruta \(course.frame)")
        if course.wheels.contains(where: { $0.row == 0 && $0.entry == 0 }) { sawBottomWheel = true }
    }
    precondition(course.family != 1 || sawBottomWheel)
}
print("Minst tre stabila lådplatser på alla banor, utanför kugghjulens väg OK")

for world in 0..<5 {
    let game = Game()
    game.heartRoll = { false }
    game.randomPhase = { 0 }
    game.select(world*4+3)
    game.control(0,0)
    let p = game.players[0]!
    let goal = game.stage.goal
    func standAtGoal() {
        p.x = goal
        p.y = game.stage.ledges.last!.height(goal)
        p.grounded = true
        p.velocity = 0
        game.control(0,0)
        game.tick()
    }
    standAtGoal()
    precondition(!game.won && game.bossHearts == 5)
    for remaining in (0...4).reversed() {
        p.hearts = remaining < 3 ? 0 : 3
        let box = game.boxes[0]
        p.x = Int(box.x)
        p.y = box.y
        game.take(p)
        precondition(p.carrying)
        p.x = game.bossX-155
        p.y = game.stage.ledges[0].height(p.x)
        game.control(0,2 | (world == 4 ? 16 : 8))
        game.tick()
        game.control(0,0)
        game.tick()
        precondition(game.bossHearts == remaining && !game.won)
    }
    precondition(!game.pickups.isEmpty)
    standAtGoal()
    precondition(!game.won)
    p.x = Int(game.pickups[0].x)
    p.y = game.stage.ledges[0].height(p.x)
    game.control(0,4)
    for _ in 0..<18 { game.tick() }
    precondition(!p.ghost && game.pickups.isEmpty)
    standAtGoal()
    precondition(game.won)
    game.advance()
    precondition(game.index == (world*4+4)%20 && !game.isBoss)
    game.select(world*4+3)
    let homes = game.boxes
    precondition(homes.allSatisfy { $0.x <= 335 })
    var crushed = 0
    game.onShatter = { box in
        precondition(!box.thrown && box.x == 780)
        crushed += 1
    }
    game.boxes[0].x = 780
    game.boxes[0].y = game.stage.ledges[0].height(780)
    for _ in 0..<90 { game.tick() }
    precondition(crushed == 1 && game.bossHearts == 5)
    precondition(game.boxes.contains(homes[0]))
}
print("Alla fem bossar, lådträffar, spöken, mål och progression OK")
