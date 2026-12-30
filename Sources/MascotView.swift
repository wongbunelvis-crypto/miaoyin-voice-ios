import SwiftUI

/// 猫咪麦克风主视觉。
struct MascotView: View {
    var active: Bool = false
    @State private var phase: Double = 0

    var body: some View {
        Canvas { context, size in
            let w = size.width
            let h = size.height
            let cx = w / 2
            let cy = h / 2 + h * 0.06
            let r = min(w, h) * 0.33
            let breath = 0.5 + 0.5 * sin(phase)

            let glowRect = CGRect(x: cx - r * 2, y: cy - r * 2.1, width: r * 4, height: r * 4)
            context.fill(Path(ellipseIn: glowRect),
                         with: .radialGradient(Gradient(colors: [
                            Color(red: 0.2, green: 0.65, blue: 0.95).opacity(0.28),
                            Color(red: 0.55, green: 0.25, blue: 0.95).opacity(0.16),
                            Color.clear
                         ]), center: CGPoint(x: cx, y: cy - r * 0.2), startRadius: 0, endRadius: r * 1.9))

            for side in [-1.0, 1.0] {
                let bx = cx + side * r * 0.62
                var ear = Path()
                ear.move(to: CGPoint(x: bx - side * r * 0.30, y: cy - r * 0.55))
                ear.addLine(to: CGPoint(x: bx, y: cy - r * 1.28))
                ear.addLine(to: CGPoint(x: bx + side * r * 0.34, y: cy - r * 0.60))
                ear.closeSubpath()
                context.fill(ear, with: .color(Color(red: 0.17, green: 0.10, blue: 0.29)))
                context.stroke(ear, with: .color(Color(red: 0.66, green: 0.33, blue: 0.97)), lineWidth: 2)

                var inner = Path()
                inner.move(to: CGPoint(x: bx - side * r * 0.14, y: cy - r * 0.62))
                inner.addLine(to: CGPoint(x: bx, y: cy - r * 1.05))
                inner.addLine(to: CGPoint(x: bx + side * r * 0.16, y: cy - r * 0.64))
                inner.closeSubpath()
                context.fill(inner, with: .color(Color(red: 0.13, green: 0.83, blue: 0.93).opacity(active ? 0.55 : 0.32)))
            }

            let head = Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2, height: r * 2))
            context.fill(head, with: .radialGradient(Gradient(colors: [
                Color(red: 0.24, green: 0.14, blue: 0.34),
                Color(red: 0.11, green: 0.06, blue: 0.19),
                Color(red: 0.04, green: 0.03, blue: 0.08)
            ]), center: CGPoint(x: cx - r * 0.35, y: cy - r * 0.45), startRadius: 0, endRadius: r * 1.7))

            context.clip(to: head)
            var mesh = Path()
            for i in -6...6 {
                let off = Double(i) * r / 6.5
                mesh.move(to: CGPoint(x: cx - r, y: cy + off))
                mesh.addLine(to: CGPoint(x: cx + r, y: cy + off))
                mesh.move(to: CGPoint(x: cx + off, y: cy - r))
                mesh.addLine(to: CGPoint(x: cx + off, y: cy + r))
            }
            context.stroke(mesh, with: .color(Color(red: 0.43, green: 0.16, blue: 0.85).opacity(0.35)), lineWidth: 1)
            context.stroke(head, with: .color(Color(red: 0.66, green: 0.33, blue: 0.97).opacity(0.9)), lineWidth: 2.5)

            let eyeColor = active ? Color(red: 0.40, green: 0.91, blue: 0.98) : Color(red: 0.13, green: 0.83, blue: 0.93)
            for side in [-1.0, 1.0] {
                let ex = cx + side * r * 0.42
                var eye = Path()
                eye.move(to: CGPoint(x: ex - r * 0.22, y: cy + r * 0.06))
                eye.addLine(to: CGPoint(x: ex + side * r * 0.22, y: cy - r * 0.18 * (0.9 + 0.1 * breath)))
                eye.addLine(to: CGPoint(x: ex + side * r * 0.14, y: cy + r * 0.09))
                eye.closeSubpath()
                context.fill(eye, with: .color(eyeColor))
            }

            var mouth = Path()
            mouth.move(to: CGPoint(x: cx - r * 0.07, y: cy + r * 0.42))
            mouth.addLine(to: CGPoint(x: cx + r * 0.07, y: cy + r * 0.42))
            mouth.addLine(to: CGPoint(x: cx, y: cy + r * 0.53))
            mouth.closeSubpath()
            context.fill(mouth, with: .color(eyeColor.opacity(0.7)))

            let handleRect = CGRect(x: cx - r * 0.36, y: cy + r * 0.92, width: r * 0.72, height: r * 0.93)
            let handle = Path(roundedRect: handleRect, cornerRadius: r * 0.18)
            context.fill(handle, with: .linearGradient(Gradient(colors: [
                Color(red: 0.14, green: 0.08, blue: 0.22),
                Color(red: 0.23, green: 0.15, blue: 0.35),
                Color(red: 0.14, green: 0.08, blue: 0.22)
            ]), startPoint: CGPoint(x: handleRect.minX, y: 0), endPoint: CGPoint(x: handleRect.maxX, y: 0)))

            let btnR = r * 0.30 * (0.85 + 0.25 * breath)
            let btnCenter = CGPoint(x: cx, y: cy + r * 1.36)
            context.fill(Path(ellipseIn: CGRect(x: btnCenter.x - btnR, y: btnCenter.y - btnR,
                                                width: btnR * 2, height: btnR * 2)),
                         with: .radialGradient(Gradient(colors: [
                            (active ? Color(red: 0.4, green: 0.9, blue: 0.98) : Color(red: 0.66, green: 0.33, blue: 0.97)).opacity(0.75),
                            Color.clear
                         ]), center: btnCenter, startRadius: 0, endRadius: btnR))
            let dot = r * 0.085
            context.fill(Path(ellipseIn: CGRect(x: btnCenter.x - dot, y: btnCenter.y - dot,
                                               width: dot * 2, height: dot * 2)),
                         with: .color(active ? Color(red: 0.4, green: 0.9, blue: 0.98) : Color(red: 0.66, green: 0.33, blue: 0.97)))

            var whisker = Path()
            for i in 0..<3 {
                let y = cy + r * (0.30 + Double(i) * 0.09)
                let len = r * (0.55 - Double(i) * 0.06)
                whisker.move(to: CGPoint(x: cx - r * 0.95, y: y))
                whisker.addLine(to: CGPoint(x: cx - r * 0.95 - len, y: y - r * 0.12 * Double(i - 1)))
                whisker.move(to: CGPoint(x: cx + r * 0.95, y: y))
                whisker.addLine(to: CGPoint(x: cx + r * 0.95 + len, y: y - r * 0.12 * Double(i - 1)))
            }
            context.stroke(whisker, with: .color(Color(red: 0.66, green: 0.33, blue: 0.97).opacity(0.45)), lineWidth: 1.5)

            if active {
                for i in 0..<3 {
                    let t = (phase * 0.28 + Double(i) / 3).truncatingRemainder(dividingBy: 1)
                    let ringR = r * (1.05 + t * 0.75)
                    let rect = CGRect(x: cx - ringR, y: cy - ringR, width: ringR * 2, height: ringR * 2)
                    context.stroke(Path(ellipseIn: rect),
                                   with: .color(Color(red: 0.13, green: 0.83, blue: 0.93).opacity(0.5 * (1 - t))),
                                   lineWidth: 2)
                }
            }
        }
        .onAppear { startAnimating() }
    }

    private func startAnimating() {
        Timer.scheduledTimer(withTimeInterval: active ? 0.03 : 0.08, repeats: true) { _ in
            phase += active ? 0.06 : 0.03
            if phase > 1000 { phase = 0 }
        }
    }
}
