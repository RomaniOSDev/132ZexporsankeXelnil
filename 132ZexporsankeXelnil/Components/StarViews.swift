//
//  StarViews.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct StarGlyph: View {
    var filled: Bool
    var glow: Bool
    var size: CGFloat = 26

    var body: some View {
        FivePointStarShape()
            .fill(
                filled
                    ? LinearGradient(
                        colors: [Color.appAccent, Color.appPrimary.opacity(0.85)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    : LinearGradient(
                        colors: [
                            Color.appTextSecondary.opacity(0.4),
                            Color.appTextSecondary.opacity(0.2)
                        ],
                        startPoint: .top,
                        endPoint: .bottom
                    )
            )
            .frame(width: size, height: size)
            .shadow(color: filled ? Color.black.opacity(0.35) : .clear, radius: filled ? 4 : 0, x: 0, y: 2)
            .shadow(color: glow && filled ? Color.appAccent.opacity(0.9) : .clear, radius: glow ? 12 : 0)
            .accessibilityHidden(true)
    }
}

private struct FivePointStarShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let outer = min(rect.width, rect.height) / 2
        let inner = outer * 0.42
        let points = 5
        for i in 0..<(points * 2) {
            let angle = CGFloat(i) * .pi / CGFloat(points) - .pi / 2
            let radius = i.isMultiple(of: 2) ? outer : inner
            let pt = CGPoint(
                x: center.x + cos(angle) * radius,
                y: center.y + sin(angle) * radius
            )
            if i == 0 {
                path.move(to: pt)
            } else {
                path.addLine(to: pt)
            }
        }
        path.closeSubpath()
        return path
    }
}

struct StarRow: View {
    let earned: Int
    let animatedIndex: Int

    var body: some View {
        HStack(spacing: 10) {
            ForEach(0..<3, id: \.self) { idx in
                StarGlyph(filled: idx < earned, glow: idx < animatedIndex)
            }
        }
    }
}

struct AnimatedResultStars: View {
    let total: Int
    @State private var visible = 0

    var body: some View {
        HStack(spacing: 14) {
            ForEach(0..<3, id: \.self) { idx in
                StarGlyph(filled: idx < total, glow: idx < visible)
                    .scaleEffect(idx < visible ? 1 : 0.01)
                    .animation(
                        .spring(response: 0.55, dampingFraction: 0.62),
                        value: visible
                    )
            }
        }
        .onAppear {
            guard total > 0 else { return }
            for i in 0..<min(total, 3) {
                let delay = Double(i) * 0.15
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    withAnimation(.spring(response: 0.55, dampingFraction: 0.62)) {
                        visible = i + 1
                    }
                }
            }
        }
    }
}
