import SwiftUI
import UIKit

struct ContentView: View {
    @EnvironmentObject private var voice: VoiceEngine

    @State private var pitch: Double = 0
    @State private var timbre: Double = 0
    @State private var reverb: Double = 0
    @State private var echo: Double = 0
    @State private var volume: Double = 0
    @State private var selected = 0
    @State private var showRecord = false

    private let bg = Color(red: 0.027, green: 0.027, blue: 0.06)
    private let card = Color(red: 0.071, green: 0.071, blue: 0.122)
    private let subText = Color(red: 0.545, green: 0.545, blue: 0.655)
    private let purple = Color(red: 0.66, green: 0.33, blue: 0.97)
    private let cyan = Color(red: 0.13, green: 0.83, blue: 0.93)

    var body: some View {
        ZStack {
            bg.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 12) {
                    header
                    MascotView(active: voice.isRunning)
                        .frame(height: 170)
                    LevelMeter(level: voice.level, wave: voice.wave, running: voice.isRunning)
                        .frame(height: 56)

                    Text(voice.message)
                        .font(.system(size: 12))
                        .foregroundColor(subText)
                        .frame(maxWidth: .infinity, alignment: .center)

                    controlRow
                    Text("建议戴耳机，开外放容易产生啸叫")
                        .font(.system(size: 11))
                        .foregroundColor(Color(red: 0.36, green: 0.36, blue: 0.47))
                        .frame(maxWidth: .infinity, alignment: .center)

                    Text("音色库")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                        .padding(.top, 8)

                    presetGrid
                    slidersBlock
                    recordBlock
                    tipsBlock
                }
                .padding(.horizontal, 18)
                .padding(.top, 18)
                .padding(.bottom, 30)
            }
        }
        .tint(purple)
        .onAppear { applyPreset(0) }
    }

    private var header: some View {
        HStack(alignment: .center) {
            Text("喵音变声")
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(.white)
            Spacer()
            Text("实时耳返")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(Color(red: 0.04, green: 0.03, blue: 0.08))
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(
                    LinearGradient(colors: [cyan, purple], startPoint: .leading, endPoint: .trailing)
                )
                .clipShape(Capsule())
        }
    }

    private var controlRow: some View {
        HStack(spacing: 10) {
            Button {
                voice.toggle()
            } label: {
                Text(voice.isRunning ? "停止变声" : "开始变声")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(
                        LinearGradient(colors: voice.isRunning
                                       ? [Color(red: 0.96, green: 0.25, blue: 0.37), purple]
                                       : [purple, cyan],
                                       startPoint: .leading, endPoint: .trailing)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 18))
            }

            Button {
                voice.setEarback(!voice.earback)
            } label: {
                Text(voice.earback ? "耳返 开" : "耳返 关")
                    .font(.system(size: 14))
                    .foregroundColor(voice.earback ? cyan : subText)
                    .frame(width: 88, height: 56)
                    .background(card)
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color(red: 0.16, green: 0.16, blue: 0.25)))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
            }

            Button {
                voice.toggleRecording()
                showRecord = true
            } label: {
                Text(voice.isRecording ? "停止 \(voice.recordSeconds)s" : "录音")
                    .font(.system(size: 14))
                    .foregroundColor(voice.isRecording
                                     ? Color(red: 1, green: 0.42, blue: 0.51)
                                     : Color(red: 0.77, green: 0.71, blue: 0.99))
                    .frame(width: 88, height: 56)
                    .background(card)
                    .overlay(RoundedRectangle(cornerRadius: 18).stroke(Color(red: 0.16, green: 0.16, blue: 0.25)))
                    .clipShape(RoundedRectangle(cornerRadius: 18))
            }
        }
    }

    private var presetGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: 3), spacing: 8) {
            ForEach(PresetLibrary.all) { preset in
                Button {
                    applyPreset(preset.id)
                } label: {
                    VStack(spacing: 2) {
                        Text(preset.name)
                            .font(.system(size: 13, weight: .bold))
                            .foregroundColor(.white)
                        Text(preset.hint)
                            .font(.system(size: 9))
                            .foregroundColor(subText)
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity, minHeight: 58)
                    .background(selected == preset.id ? purple.opacity(0.28) : card)
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(selected == preset.id ? purple : Color(red: 0.14, green: 0.14, blue: 0.23),
                                    lineWidth: selected == preset.id ? 2 : 1)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 16))
                }
            }
        }
    }

    private var slidersBlock: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("变声调节")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 12)

            sliderRow(title: "音调", text: pitchText) {
                Slider(value: $pitch, in: -12...12, step: 1)
                    .onChange(of: pitch) { value in
                        voice.setPitch(Float(value))
                    }
            }
            sliderRow(title: "音色", text: timbreText) {
                Slider(value: $timbre, in: -100...100, step: 1)
                    .onChange(of: timbre) { value in
                        voice.setTimbre(Float(value / 100))
                    }
            }
            sliderRow(title: "混响", text: "\(Int(reverb))%") {
                Slider(value: $reverb, in: 0...100, step: 1)
                    .onChange(of: reverb) { value in
                        voice.setReverb(Float(value / 100))
                    }
            }
            sliderRow(title: "回声", text: "\(Int(echo))%") {
                Slider(value: $echo, in: 0...100, step: 1)
                    .onChange(of: echo) { value in
                        voice.setEcho(Float(value / 100))
                    }
            }
            sliderRow(title: "音量", text: "\(Int(volume)) 分贝") {
                Slider(value: $volume, in: -12...12, step: 1)
                    .onChange(of: volume) { value in
                        voice.setVolume(Float(value))
                    }
            }
        }
    }

    private func sliderRow<Content: View>(title: String, text: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(spacing: 0) {
            HStack {
                Text(title).font(.system(size: 13)).foregroundColor(.white)
                Spacer()
                Text(text).font(.system(size: 12)).foregroundColor(cyan)
            }
            content()
        }
        .padding(.top, 10)
    }

    private var recordBlock: some View {
        Group {
            if showRecord, let url = voice.lastRecording {
                VStack(alignment: .leading, spacing: 8) {
                    Text("我的录音")
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(.white)
                    Text("刚刚录制：\(url.lastPathComponent)")
                        .font(.system(size: 12))
                        .foregroundColor(subText)
                    HStack(spacing: 10) {
                        Button {
                            _ = voice.playLast()
                        } label: {
                            Text("播放")
                                .font(.system(size: 14))
                                .foregroundColor(cyan)
                                .frame(maxWidth: .infinity, minHeight: 46)
                                .background(card)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                        Button {
                            share(url)
                        } label: {
                            Text("分享")
                                .font(.system(size: 14))
                                .foregroundColor(Color(red: 0.77, green: 0.71, blue: 0.99))
                                .frame(maxWidth: .infinity, minHeight: 46)
                                .background(card)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }
                    }
                }
                .padding(.top, 14)
            }
        }
    }

    private var tipsBlock: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("小提示")
                .font(.system(size: 15, weight: .bold))
                .foregroundColor(.white)
                .padding(.top, 14)
            Text("1. 戴好耳机再点「开始变声」，外放容易啸叫。\n2. 边说边调音调、音色，声音会立刻变化。\n3. 想留住好声音就点「录音」，之后可以回放或分享。\n4. 本软件只改变你自己听到的声音，不会占用其他应用的麦克风。")
                .font(.system(size: 12))
                .foregroundColor(subText)
                .lineSpacing(4)
        }
    }

    private var pitchText: String {
        let v = Int(pitch)
        return v > 0 ? "+\(v) 半音" : "\(v) 半音"
    }

    private var timbreText: String {
        if timbre > 12 { return "偏亮" }
        if timbre < -12 { return "偏厚" }
        return "中性"
    }

    private func applyPreset(_ index: Int) {
        guard index >= 0, index < PresetLibrary.all.count else { return }
        selected = index
        let preset = PresetLibrary.all[index]
        pitch = Double(preset.semitones)
        timbre = Double(preset.timbre * 100)
        reverb = Double(preset.reverb * 100)
        echo = Double(preset.echo * 100)
        volume = 0
        voice.apply(preset)
    }

    private func share(_ url: URL) {
        let activity = UIActivityViewController(activityItems: [url], applicationActivities: nil)
        if let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let root = scene.windows.first?.rootViewController {
            root.present(activity, animated: true)
        }
    }
}

/// 波形电平条。
struct LevelMeter: View {
    var level: Float
    var wave: [Float]
    var running: Bool

    var body: some View {
        Canvas { context, size in
            let h = size.height
            let w = size.width
            let rect = CGRect(x: 0, y: 0, width: w, height: h)
            context.fill(Path(roundedRect: rect, cornerRadius: h * 0.35),
                         with: .color(Color(red: 0.06, green: 0.06, blue: 0.13).opacity(0.6)))

            let bars = 48
            let gap = w * 0.005
            let bw = (w - gap * Double(bars + 1)) / Double(bars)
            for i in 0..<bars {
                var amp = 0.03
                if running, !wave.isEmpty {
                    let idx = min(wave.count - 1, Int(Double(i) / Double(bars) * Double(wave.count)))
                    amp = min(1, sqrt(abs(Double(wave[idx]))) * 1.6)
                    amp = max(amp, 0.03)
                }
                let bh = amp * (h / 2 - h * 0.12)
                let x = gap + Double(i) * (bw + gap)
                let barRect = CGRect(x: x, y: h / 2 - bh, width: bw, height: bh * 2)
                context.fill(Path(roundedRect: barRect, cornerRadius: bw / 2),
                             with: .linearGradient(Gradient(colors: [
                                Color(red: 0.13, green: 0.83, blue: 0.93),
                                Color(red: 0.66, green: 0.33, blue: 0.97)
                             ]), startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: h)))
            }
        }
    }
}
