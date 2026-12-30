import Cocoa

// Use local system sounds without packaging Apple's sound files in the app.
final class Effects {
    private let clips: [Cue:NSSound]
    private var muted = false
    private var last = [Cue:TimeInterval]()

    init() {
        let names: [Cue:String] = [.jump:"Pop", .lift:"Tink", .drop:"Funk",
            .spring:"Bottle", .fire:"Morse", .hit:"Basso", .switchRole:"Frog", .win:"Glass", .heart:"Ping"]
        var sounds = names.compactMapValues { NSSound(named:NSSound.Name($0)) }
        let crunch = "/System/Library/Components/CoreAudio.component/Contents/SharedSupport/SystemSounds/finder/empty trash.aif"
        sounds[.crash] = NSSound(contentsOfFile:crunch,byReference:false) ?? NSSound(named:"Basso")
        clips = sounds
    }

    func toggle() {
        muted.toggle()
        if muted { for clip in clips.values { clip.stop() } }
        else { play(.lift) }
    }

    func play(_ cue:Cue) {
        let now = ProcessInfo.processInfo.systemUptime
        guard !muted, let clip = clips[cue],
              now - (last[cue] ?? 0) > 0.15 else { return }
        last[cue] = now
        if clip.isPlaying { clip.stop() }
        clip.volume = [.win, .crash, .heart].contains(cue) ? 0.45 : 0.22
        clip.play()
    }
}
