import AVFoundation
import Combine
import Foundation

/// 实时变声引擎：麦克风 → 变调 → 均衡 → 失真 → 混响 → 回声 → 输出（耳返）+ 录音。
final class VoiceEngine: ObservableObject {

    @Published var isRunning = false
    @Published var earback = true
    @Published var level: Float = 0
    @Published var wave: [Float] = Array(repeating: 0, count: 48)
    @Published var isRecording = false
    @Published var recordSeconds = 0
    @Published var lastRecording: URL?
    @Published var selectedPreset = 0
    @Published var message = "待机中 · 点「开始变声」说话就能听到变声后的自己"

    private let engine = AVAudioEngine()
    private let pitchUnit = AVAudioUnitTimePitch()
    private let eq = AVAudioUnitEQ(numberOfBands: 3)
    private let reverbUnit = AVAudioUnitReverb()
    private let delayUnit = AVAudioUnitDelay()
    private let distortion = AVAudioUnitDistortion()

    private var graphBuilt = false
    private var recorder: AVAudioFile?
    private var player: AVAudioPlayer?
    private var recordTimer: Timer?

    private var semitones: Float = 0
    private var timbre: Float = 0
    private var reverb: Float = 0
    private var echo: Float = 0
    private var gainDb: Float = 0
    private var makeupDb: Float = 0
    private var robot = false
    private var growl = false

    // MARK: - 启动与停止

    func start() {
        let session = AVAudioSession.sharedInstance()
        if session.recordPermission != .granted {
            session.requestRecordPermission { _ in }
        }
        do {
            try session.setCategory(.playAndRecord, mode: .default,
                                    options: [.defaultToSpeaker, .allowBluetooth, .mixWithOthers])
            try session.setActive(true, options: [])
        } catch {
            message = "音频通道打开失败，请重试"
            return
        }
        buildGraphIfNeeded()
        engine.prepare()
        do {
            try engine.start()
        } catch {
            message = "麦克风启动失败，请检查权限设置"
            return
        }
        isRunning = true
        message = "变声中 · 正常说话就能听到处理后的声音"
        applyParameters()
    }

    func stop() {
        if isRecording { finishRecording() }
        engine.stop()
        isRunning = false
        level = 0
        message = "已停止 · 点「开始变声」重新开启"
    }

    func toggle() {
        if isRunning { stop() } else { start() }
    }

    private func buildGraphIfNeeded() {
        guard !graphBuilt else { return }
        graphBuilt = true

        eq.bands[0].filterType = .lowShelf
        eq.bands[0].frequency = 260
        eq.bands[0].bypass = false
        eq.bands[1].filterType = .parametric
        eq.bands[1].frequency = 2600
        eq.bands[1].bandwidth = 1.0
        eq.bands[1].bypass = false
        eq.bands[2].filterType = .highShelf
        eq.bands[2].frequency = 3600
        eq.bands[2].bypass = false

        pitchUnit.overlap = 8.0

        engine.attach(pitchUnit)
        engine.attach(eq)
        engine.attach(distortion)
        engine.attach(reverbUnit)
        engine.attach(delayUnit)

        let input = engine.inputNode
        let format = input.inputFormat(forBus: 0)
        engine.connect(input, to: pitchUnit, format: format)
        engine.connect(pitchUnit, to: eq, format: format)
        engine.connect(eq, to: distortion, format: format)
        engine.connect(distortion, to: reverbUnit, format: format)
        engine.connect(reverbUnit, to: delayUnit, format: format)
        engine.connect(delayUnit, to: engine.mainMixerNode, format: format)

        engine.mainMixerNode.installTap(onBus: 0, bufferSize: 1024, format: nil) { [weak self] buffer, _ in
            self?.handle(buffer: buffer)
        }
    }

    // MARK: - 参数

    func setPitch(_ semis: Float) {
        semitones = max(-12, min(12, semis))
        applyParameters()
    }

    func setTimbre(_ value: Float) {
        timbre = max(-1, min(1, value))
        applyParameters()
    }

    func setReverb(_ value: Float) {
        reverb = max(0, min(1, value))
        applyParameters()
    }

    func setEcho(_ value: Float) {
        echo = max(0, min(1, value))
        applyParameters()
    }

    func setVolume(_ db: Float) {
        gainDb = db
        applyParameters()
    }

    func setEarback(_ on: Bool) {
        earback = on
        applyParameters()
    }

    func apply(_ preset: VoicePreset) {
        selectedPreset = preset.id
        semitones = preset.semitones
        timbre = preset.timbre
        reverb = preset.reverb
        echo = preset.echo
        robot = preset.robot
        growl = preset.growl
        makeupDb = preset.makeup
        message = "已切换音色：\(preset.name) · \(preset.hint)"
        applyParameters()
    }

    private func applyParameters() {
        pitchUnit.pitch = semitones * 100
        eq.bands[0].gain = -7.5 * timbre
        eq.bands[1].gain = 5 * timbre
        eq.bands[2].gain = 6 * timbre

        reverbUnit.loadFactoryPreset(.largeHall2)
        reverbUnit.wetDryMix = reverb * 65

        delayUnit.delayTime = 0.28
        delayUnit.feedback = 35
        delayUnit.wetDryMix = echo * 55

        if robot {
            distortion.loadFactoryPreset(.speechWaves)
            distortion.wetDryMix = 45
        } else if growl {
            distortion.loadFactoryPreset(.drumsLoFi)
            distortion.wetDryMix = 32
        } else {
            distortion.wetDryMix = 0
        }

        let volume = Float(pow(10.0, Double((gainDb + makeupDb) / 20)))
        engine.mainMixerNode.outputVolume = earback ? min(1.0, volume) : 0
    }

    // MARK: - 电平与录音

    private func handle(buffer: AVAudioPCMBuffer) {
        let pcm = buffer
        guard let channels = pcm.floatChannelData else { return }
        let frames = Int(pcm.frameLength)
        if frames == 0 { return }

        if let file = recorder {
            try? file.write(from: pcm)
        }

        let data = channels[0]
        var sum: Float = 0
        var samples = [Float]()
        samples.reserveCapacity(48)
        let step = max(1, frames / 48)
        var i = 0
        while i < frames {
            let v = data[i]
            sum += v * v
            samples.append(v)
            i += step
        }
        let rms = sqrt(sum / Float(frames))
        let levelValue = min(1, rms * 3)
        DispatchQueue.main.async {
            self.level = levelValue
            self.wave = samples
        }
    }

    func toggleRecording() {
        if isRecording {
            finishRecording()
        } else {
            beginRecording()
        }
    }

    private func beginRecording() {
        guard isRunning else { return }
        let format = engine.mainMixerNode.outputFormat(forBus: 0)
        let dir = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let formatter = DateFormatter()
        formatter.dateFormat = "MM月dd日_HH点mm分ss秒"
        let url = dir.appendingPathComponent("喵音变声_\(formatter.string(from: Date())).m4a")
        let settings: [String: Any] = [
            AVFormatIDKey: kAudioFormatMPEG4AAC,
            AVSampleRateKey: format.sampleRate,
            AVNumberOfChannelsKey: format.channelCount,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        do {
            recorder = try AVAudioFile(forWriting: url, settings: settings,
                                       commonFormat: format.commonFormat,
                                       interleaved: format.isInterleaved)
        } catch {
            message = "录音文件创建失败"
            return
        }
        lastRecording = url
        recordSeconds = 0
        isRecording = true
        recordTimer?.invalidate()
        recordTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            self.recordSeconds += 1
        }
        message = "正在录音…"
    }

    private func finishRecording() {
        recordTimer?.invalidate()
        recordTimer = nil
        recorder = nil
        isRecording = false
        message = "录音已保存"
    }

    func playLast() -> Bool {
        guard let url = lastRecording else { return false }
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
            player?.play()
            return true
        } catch {
            message = "播放失败，文件可能不完整"
            return false
        }
    }
}
