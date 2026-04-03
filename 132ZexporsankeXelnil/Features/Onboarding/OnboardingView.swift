//
//  OnboardingView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject private var store: GameProgressStore
    @State private var page = 0
    @State private var pulse = false
    @State private var heroGlow: CGFloat = 0

    var body: some View {
        ZStack {
            AppScreenBackgroundView()

            TabView(selection: $page) {
                OnboardingPageLayout(
                    stepIndex: 1,
                    stepTotal: 3,
                    kicker: "How you play",
                    title: "Shape Every Roll",
                    detail: "Hold, reroll, and steer the outcome with gestures that feel like shaking real dice.",
                    heroGlow: heroGlow
                ) {
                    StoryDiceAnimation(pulse: pulse)
                }
                .tag(0)

                OnboardingPageLayout(
                    stepIndex: 2,
                    stepTotal: 3,
                    kicker: "Your path",
                    title: "Stories on the Table",
                    detail: "Each trail reacts to your choices, so every challenge nudges the adventure forward.",
                    heroGlow: heroGlow
                ) {
                    StoryPathAnimation(pulse: pulse)
                }
                .tag(1)

                OnboardingPageLayout(
                    stepIndex: 3,
                    stepTotal: 3,
                    kicker: "Rewards",
                    title: "Earn Every Star",
                    detail: "Tight play unlocks new stages. Chase three-star clears to open every route.",
                    heroGlow: heroGlow
                ) {
                    StoryStarAnimation(pulse: pulse)
                }
                .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            onboardingFooter
        }
        .onAppear {
            pulse = true
            withAnimation(.easeInOut(duration: 2.2).repeatForever(autoreverses: true)) {
                heroGlow = 1
            }
        }
    }

    private var onboardingFooter: some View {
        VStack(spacing: 14) {
            OnboardingPageDots(current: page, total: 3)
            Button(action: advance) {
                Text(page == 2 ? "Enter the Journey" : "Continue")
                    .adaptiveSingleLineButtonText()
            }
            .buttonStyle(PrimaryProminentButtonStyle())
        }
        .padding(.horizontal, 20)
        .padding(.top, 16)
        .padding(.bottom, 14)
        .frame(maxWidth: .infinity)
        .background(
            ZStack {
                AppStyle.tabBarFill
                LinearGradient(
                    colors: [Color.clear, Color.appBackground.opacity(0.94)],
                    startPoint: .top,
                    endPoint: .bottom
                )
                AppStyle.glowAccent
            }
        )
        .overlay(alignment: .top) {
            Rectangle()
                .fill(AppStyle.cardRim)
                .frame(height: 1)
                .padding(.horizontal, 24)
        }
        .shadow(color: Color.black.opacity(0.4), radius: 24, x: 0, y: -8)
    }

    private func advance() {
        if page < 2 {
            withAnimation(.spring(response: 0.45, dampingFraction: 0.86)) {
                page += 1
            }
        } else {
            store.completeOnboarding()
        }
    }
}

// MARK: - Page layout (matches Home hero language)

private struct OnboardingPageLayout<Hero: View>: View {
    let stepIndex: Int
    let stepTotal: Int
    let kicker: String
    let title: String
    let detail: String
    let heroGlow: CGFloat
    @ViewBuilder var hero: () -> Hero

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Step \(stepIndex) of \(stepTotal)")
                        .font(.caption.weight(.bold))
                        .foregroundStyle(Color.appAccent)
                        .tracking(0.6)
                    Text(kicker.uppercased())
                        .font(.caption2.weight(.heavy))
                        .foregroundStyle(Color.appTextSecondary)
                        .tracking(1.2)
                    Text(title)
                        .font(.largeTitle.weight(.bold))
                        .foregroundStyle(Color.appTextPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }

                Text(detail)
                    .font(.body)
                    .foregroundStyle(Color.appTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .lineSpacing(4)

                OnboardingHeroCard(glow: heroGlow) {
                    hero()
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .scrollContentBackground(.hidden)
    }
}

private struct OnboardingHeroCard<Content: View>: View {
    let glow: CGFloat
    @ViewBuilder var content: () -> Content

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(AppStyle.cardFace)
                .shadow(color: Color.black.opacity(0.5), radius: 22, x: 0, y: 12)
                .shadow(color: Color.appPrimary.opacity(0.18 + glow * 0.1), radius: 18, x: 0, y: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.appPrimary.opacity(0.55 + glow * 0.2),
                                    Color.appAccent.opacity(0.38)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.5
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.appTextPrimary.opacity(0.07), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )

            content()
                .frame(maxWidth: .infinity)
                .frame(height: 228)
                .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
                .padding(8)
        }
    }
}

private struct OnboardingPageDots: View {
    let current: Int
    let total: Int

    var body: some View {
        HStack(spacing: 8) {
            ForEach(0..<total, id: \.self) { index in
                Capsule()
                    .fill(
                        index == current
                            ? AppStyle.primaryButtonFill
                            : LinearGradient(
                                colors: [
                                    Color.appTextSecondary.opacity(0.4),
                                    Color.appTextSecondary.opacity(0.2)
                                ],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                    )
                    .frame(width: index == current ? 28 : 9, height: 9)
                    .overlay(
                        Capsule()
                            .stroke(
                                index == current ? Color.appAccent.opacity(0.45) : Color.clear,
                                lineWidth: 1
                            )
                    )
                    .shadow(
                        color: index == current ? Color.appPrimary.opacity(0.35) : .clear,
                        radius: 6,
                        x: 0,
                        y: 2
                    )
                    .animation(.spring(response: 0.4, dampingFraction: 0.78), value: current)
            }
        }
    }
}

// MARK: - Story visuals

private struct StoryDiceAnimation: View {
    let pulse: Bool
    @State private var tilt: Double = 0

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.016, paused: false)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let w = size.width
                let h = size.height
                for i in 0..<3 {
                    let x = w * 0.18 + CGFloat(i) * w * 0.24
                    let y = h * 0.5 + CGFloat(sin(t * 3 + Double(i))) * 11
                    let rect = CGRect(x: x, y: y, width: 48, height: 48)
                    let path = Path(roundedRect: rect, cornerRadius: 11)
                    context.fill(
                        path,
                        with: .linearGradient(
                            Gradient(colors: [Color.appSurface, Color.appSurface.opacity(0.75)]),
                            startPoint: CGPoint(x: rect.minX, y: rect.minY),
                            endPoint: CGPoint(x: rect.maxX, y: rect.maxY)
                        )
                    )
                    context.stroke(path, with: .color(Color.appPrimary), lineWidth: 2)
                    context.stroke(
                        Path(roundedRect: rect.insetBy(dx: 1, dy: 1), cornerRadius: 10),
                        with: .linearGradient(
                            Gradient(colors: [Color.appTextPrimary.opacity(0.2), Color.clear]),
                            startPoint: CGPoint(x: rect.minX, y: rect.minY),
                            endPoint: CGPoint(x: rect.midX, y: rect.midY)
                        ),
                        lineWidth: 1
                    )
                    let pips = Int((1 + (i * 2 + Int(t * 2)) % 6))
                    drawPips(&context, in: rect.insetBy(dx: 11, dy: 11), value: pips)
                }
            }
        }
        .rotationEffect(.degrees(tilt))
        .onAppear {
            withAnimation(.easeInOut(duration: 1.6).repeatForever(autoreverses: true)) {
                tilt = pulse ? 4 : 0
            }
        }
    }

    private func drawPips(_ context: inout GraphicsContext, in rect: CGRect, value: Int) {
        let r: CGFloat = 4
        func dot(_ center: CGPoint) {
            let d = CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2)
            context.fill(
                Path(ellipseIn: d),
                with: .radialGradient(
                    Gradient(colors: [Color.appAccent, Color.appPrimary.opacity(0.9)]),
                    center: center,
                    startRadius: 0,
                    endRadius: r
                )
            )
        }
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let tl = CGPoint(x: rect.minX, y: rect.minY)
        let tr = CGPoint(x: rect.maxX, y: rect.minY)
        let bl = CGPoint(x: rect.minX, y: rect.maxY)
        let br = CGPoint(x: rect.maxX, y: rect.maxY)
        switch value {
        case 1: dot(c)
        case 2: dot(tl); dot(br)
        case 3: dot(tl); dot(c); dot(br)
        case 4: dot(tl); dot(tr); dot(bl); dot(br)
        default: dot(tl); dot(tr); dot(bl); dot(br); dot(c)
        }
    }
}

private struct StoryPathAnimation: View {
    let pulse: Bool
    @State private var phase: CGFloat = 0

    var body: some View {
        Canvas { context, size in
            var path = Path()
            let points = stride(from: 0, to: 7, by: 1).map { idx -> CGPoint in
                let t = CGFloat(idx) / 6
                let x = size.width * 0.1 + t * size.width * 0.8
                let y = size.height * 0.52 + sin(t * .pi * 2 + phase) * 30
                return CGPoint(x: x, y: y)
            }
            path.move(to: points[0])
            for pt in points.dropFirst() {
                path.addLine(to: pt)
            }
            context.stroke(
                path,
                with: .linearGradient(
                    Gradient(colors: [Color.appAccent.opacity(0.35), Color.appPrimary.opacity(0.5)]),
                    startPoint: CGPoint(x: 0, y: size.height * 0.5),
                    endPoint: CGPoint(x: size.width, y: size.height * 0.5)
                ),
                style: StrokeStyle(lineWidth: 6, lineCap: .round, dash: [12, 10])
            )
            context.stroke(path, with: .color(Color.appAccent), style: StrokeStyle(lineWidth: 3, lineCap: .round, dash: [12, 10]))

            for (i, pt) in points.enumerated() {
                let base = Color.appPrimary.opacity(i % 2 == 0 ? 1 : 0.72)
                let outer = CGRect(x: pt.x - 11, y: pt.y - 11, width: 22, height: 22)
                context.fill(
                    Path(ellipseIn: outer),
                    with: .radialGradient(
                        Gradient(colors: [base, base.opacity(0.5)]),
                        center: pt,
                        startRadius: 0,
                        endRadius: 11
                    )
                )
                context.stroke(Path(ellipseIn: outer), with: .color(Color.appAccent.opacity(0.6)), lineWidth: 1.5)
                let inner = CGRect(x: pt.x - 5, y: pt.y - 5, width: 10, height: 10)
                context.fill(Path(ellipseIn: inner), with: .color(Color.appTextPrimary.opacity(0.35)))
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                phase = pulse ? .pi : 0
            }
        }
    }
}

private struct StoryStarAnimation: View {
    let pulse: Bool
    @State private var spread: CGFloat = 0

    var body: some View {
        Canvas { context, size in
            let center = CGPoint(x: size.width / 2, y: size.height / 2)
            for i in 0..<3 {
                let angle = CGFloat(i) / 3 * .pi * 2 + spread
                let radius: CGFloat = 50
                let p = CGPoint(x: center.x + cos(angle) * radius, y: center.y + sin(angle) * radius)
                var star = Path()
                let outer: CGFloat = 17
                let inner: CGFloat = 7
                for k in 0..<10 {
                    let a = CGFloat(k) * .pi / 5 - .pi / 2 + angle * 0.18
                    let rad = k.isMultiple(of: 2) ? outer : inner
                    let pt = CGPoint(x: p.x + cos(a) * rad, y: p.y + sin(a) * rad)
                    if k == 0 { star.move(to: pt) } else { star.addLine(to: pt) }
                }
                star.closeSubpath()
                context.fill(
                    star,
                    with: .linearGradient(
                        Gradient(colors: [Color.appAccent, Color.appPrimary.opacity(0.88)]),
                        startPoint: CGPoint(x: p.x - outer, y: p.y - outer),
                        endPoint: CGPoint(x: p.x + outer, y: p.y + outer)
                    )
                )
                context.stroke(star, with: .color(Color.appPrimary), lineWidth: 1.4)
            }
        }
        .onAppear {
            withAnimation(.spring(response: 1.1, dampingFraction: 0.65).repeatForever(autoreverses: true)) {
                spread = pulse ? .pi / 6 : 0
            }
        }
    }
}
