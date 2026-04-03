//
//  DiceDrawing.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct DiceFaceShape: View {
    let value: Int
    var edge: CGFloat = 56
    var isHeld: Bool = false
    var isRolling: Bool = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: edge * 0.18, style: .continuous)
                .fill(AppStyle.cardFace)
                .shadow(color: Color.black.opacity(0.4), radius: isHeld ? 10 : 6, x: 0, y: isHeld ? 5 : 3)
                .shadow(color: Color.appPrimary.opacity(isHeld ? 0.22 : 0.1), radius: isHeld ? 8 : 4, x: 0, y: 2)
                .overlay(
                    RoundedRectangle(cornerRadius: edge * 0.18, style: .continuous)
                        .stroke(isHeld ? Color.appAccent : Color.appPrimary.opacity(0.4), lineWidth: isHeld ? 3 : 1.5)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: edge * 0.18, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [Color.appTextPrimary.opacity(0.2), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .center
                            ),
                            lineWidth: 1
                        )
                )
                .shadow(color: isHeld ? Color.appAccent.opacity(0.5) : .clear, radius: isHeld ? 10 : 0)

            PipLayout(value: clampedValue)
                .frame(width: edge * 0.62, height: edge * 0.62)
                .opacity(isRolling ? 0.35 : 1)

            if isRolling {
                ProgressView()
                    .tint(Color.appAccent)
                    .scaleEffect(0.85)
            }
        }
        .frame(width: edge, height: edge)
        .accessibilityLabel(Text("Die face \(clampedValue)"))
    }

    private var clampedValue: Int {
        min(6, max(1, value))
    }
}

private struct PipLayout: View {
    let value: Int

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let r = min(w, h) * 0.11
            Canvas { context, _ in
                func dot(_ p: CGPoint) {
                    let rect = CGRect(x: p.x - r, y: p.y - r, width: r * 2, height: r * 2)
                    context.fill(Path(ellipseIn: rect), with: .color(Color.appTextPrimary))
                }
                let c = CGPoint(x: w / 2, y: h / 2)
                let tl = CGPoint(x: w * 0.2, y: h * 0.2)
                let tr = CGPoint(x: w * 0.8, y: h * 0.2)
                let bl = CGPoint(x: w * 0.2, y: h * 0.8)
                let br = CGPoint(x: w * 0.8, y: h * 0.8)
                switch value {
                case 1:
                    dot(c)
                case 2:
                    dot(tl)
                    dot(br)
                case 3:
                    dot(tl)
                    dot(c)
                    dot(br)
                case 4:
                    dot(tl)
                    dot(tr)
                    dot(bl)
                    dot(br)
                case 5:
                    dot(tl)
                    dot(tr)
                    dot(c)
                    dot(bl)
                    dot(br)
                default:
                    dot(tl)
                    dot(tr)
                    dot(bl)
                    dot(br)
                    dot(CGPoint(x: w * 0.2, y: h * 0.5))
                    dot(CGPoint(x: w * 0.8, y: h * 0.5))
                }
            }
        }
    }
}

struct MiniDieGlyph: View {
    var body: some View {
        DiceFaceShape(value: Int.random(in: 1...6), edge: 28, isHeld: false, isRolling: false)
    }
}
