import AVFoundation
import Foundation

final class Effects {
    private let clips: [Cue:AVAudioPlayer]
    private var last = [Cue:TimeInterval]()

    init() {
        let tones: [Cue:(Double,Double)] = [
            .jump:(420,650), .lift:(520,650), .drop:(210,120), .spring:(300,850),
            .fire:(880,200), .hit:(155,100), .switchRole:(480,350), .win:(490,980),
            .crash:(110,45), .heart:(660,840)
        ]
        clips = tones.compactMapValues { tone in
            guard let player = try? AVAudioPlayer(data:Self.wave(from:tone.0,to:tone.1)) else { return nil }
            player.volume = 0.35
            player.prepareToPlay()
            return player
        }
    }

    func play(_ cue:Cue) {
        let now = ProcessInfo.processInfo.systemUptime
        guard let clip = clips[cue], now - (last[cue] ?? 0) > 0.15 else { return }
        last[cue] = now
        clip.currentTime = 0
        clip.play()
    }

    private static func wave(from start:Double, to end:Double) -> Data {
        let rate = 22_050, count = 2_646
        var data = Data()
        func text(_ value:String) { data.append(contentsOf:value.utf8) }
        func number<T:FixedWidthInteger>(_ value:T) {
            withUnsafeBytes(of:value.littleEndian) { data.append(contentsOf:$0) }
        }
        text("RIFF"); number(UInt32(36 + 2*count)); text("WAVE")
        text("fmt "); number(UInt32(16)); number(UInt16(1)); number(UInt16(1))
        number(UInt32(rate)); number(UInt32(2*rate)); number(UInt16(2)); number(UInt16(16))
        text("data"); number(UInt32(2*count))
        var phase = 0.0
        for i in 0..<count {
            let mix = Double(i)/Double(count)
            phase += 2 * .pi * (start + (end-start)*mix)/Double(rate)
            let envelope = min(1,Double(i)/100) * (1-mix)
            number(Int16(12_000 * envelope * sin(phase)))
        }
        return data
    }
}
