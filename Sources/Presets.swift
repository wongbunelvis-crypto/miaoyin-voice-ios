import Foundation

/// 音色预设，参数与安卓版保持一致。
struct VoicePreset: Identifiable, Equatable {
    let id: Int
    let name: String
    let hint: String
    let semitones: Float
    let timbre: Float
    let reverb: Float
    let echo: Float
    let robot: Bool
    let growl: Bool
    let chorus: Bool
    let makeup: Float
}

enum PresetLibrary {
    static let all: [VoicePreset] = [
        VoicePreset(id: 0, name: "原声", hint: "不做任何处理", semitones: 0, timbre: 0, reverb: 0,
                    echo: 0, robot: false, growl: false, chorus: false, makeup: 0),
        VoicePreset(id: 1, name: "萝莉", hint: "高甜少女音", semitones: 7, timbre: 0.55, reverb: 0.18,
                    echo: 0, robot: false, growl: false, chorus: false, makeup: 6),
        VoicePreset(id: 2, name: "少女", hint: "自然女声", semitones: 4, timbre: 0.32, reverb: 0.12,
                    echo: 0, robot: false, growl: false, chorus: false, makeup: 4),
        VoicePreset(id: 3, name: "正太", hint: "清亮少年音", semitones: 5.5, timbre: 0.18, reverb: 0.1,
                    echo: 0, robot: false, growl: false, chorus: false, makeup: 4),
        VoicePreset(id: 4, name: "大叔", hint: "低沉磁性男声", semitones: -5, timbre: -0.55, reverb: 0.16,
                    echo: 0, robot: false, growl: false, chorus: false, makeup: 0),
        VoicePreset(id: 5, name: "怪兽", hint: "沙哑嘶吼", semitones: -9, timbre: -0.85, reverb: 0.28,
                    echo: 0, robot: false, growl: true, chorus: false, makeup: 2),
        VoicePreset(id: 6, name: "机器人", hint: "金属电音", semitones: -1, timbre: -0.15, reverb: 0.1,
                    echo: 0.16, robot: true, growl: false, chorus: false, makeup: 6),
        VoicePreset(id: 7, name: "外星人", hint: "奇怪的高频", semitones: 9, timbre: 0.8, reverb: 0.15,
                    echo: 0.3, robot: false, growl: false, chorus: false, makeup: 8),
        VoicePreset(id: 8, name: "幽灵", hint: "空荡回响", semitones: -6, timbre: -0.3, reverb: 0.62,
                    echo: 0.22, robot: false, growl: false, chorus: false, makeup: 5),
        VoicePreset(id: 9, name: "卡通", hint: "动画片小黄人", semitones: 12, timbre: 0.85, reverb: 0.06,
                    echo: 0, robot: false, growl: false, chorus: false, makeup: 8),
        VoicePreset(id: 10, name: "主播", hint: "干净清晰播音", semitones: 0, timbre: 0.28, reverb: 0.08,
                    echo: 0, robot: false, growl: false, chorus: false, makeup: 3),
        VoicePreset(id: 11, name: "空灵", hint: "仙气飘渺", semitones: 3, timbre: 0.42, reverb: 0.55,
                    echo: 0.1, robot: false, growl: false, chorus: true, makeup: 5)
    ]
}
