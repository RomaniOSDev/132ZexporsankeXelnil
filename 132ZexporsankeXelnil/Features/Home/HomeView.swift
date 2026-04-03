//
//  HomeView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var store: GameProgressStore
    @Binding var path: NavigationPath
    @Binding var selectedTab: Int

    @State private var selectedDifficulty: Difficulty = .easy
    @State private var heroGlow: CGFloat = 0

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                heroBlock
                difficultyPicker
                statsRow
                suggestedSection
                activitiesSection
                shortcutsSection
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .scrollIndicators(.hidden)
        .appScreenBackground()
        .navigationTitle("Home")
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationBarStyle()
        .onAppear {
            withAnimation(.easeInOut(duration: 2.4).repeatForever(autoreverses: true)) {
                heroGlow = 1
            }
        }
    }

    private var heroBlock: some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 26, style: .continuous)
                .fill(AppStyle.cardFace)
                .shadow(color: Color.black.opacity(0.5), radius: 22, x: 0, y: 12)
                .shadow(color: Color.appPrimary.opacity(0.2 + heroGlow * 0.12), radius: 18, x: 0, y: 6)
                .overlay(
                    RoundedRectangle(cornerRadius: 26, style: .continuous)
                        .stroke(
                            LinearGradient(
                                colors: [
                                    Color.appPrimary.opacity(0.55 + heroGlow * 0.25),
                                    Color.appAccent.opacity(0.35)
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
                                colors: [Color.appTextPrimary.opacity(0.08), Color.clear],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )

            HStack(alignment: .top, spacing: 16) {
                VStack(alignment: .leading, spacing: 10) {
                    Text(greetingLine)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.appAccent)
                    Text("Roll, predict, and chart your trail.")
                        .font(.title2.weight(.bold))
                        .foregroundStyle(Color.appTextPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                    Text("Pick a difficulty, then dive into any activity — progress stays in sync everywhere.")
                        .font(.footnote)
                        .foregroundStyle(Color.appTextSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                HomeHeroGlyph(glow: heroGlow)
                    .frame(width: 96, height: 96)
            }
            .padding(20)
        }
    }

    private var greetingLine: String {
        let hour = Calendar.current.component(.hour, from: Date())
        switch hour {
        case 5..<12: return "Good morning"
        case 12..<17: return "Good afternoon"
        case 17..<23: return "Good evening"
        default: return "Welcome back"
        }
    }

    private var difficultyPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Difficulty focus")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
            Picker("Difficulty", selection: $selectedDifficulty) {
                ForEach(Difficulty.allCases, id: \.self) { level in
                    Text(level.displayTitle).tag(level)
                }
            }
            .pickerStyle(.segmented)
            .tint(Color.appPrimary)
        }
        .padding(14)
        .appCardShell(cornerRadius: 16, elevated: false)
    }

    private var statsRow: some View {
        HStack(spacing: 10) {
            HomeStatTile(
                title: "Stars",
                value: "\(store.grandTotalStars())",
                caption: "Total collected"
            )
            HomeStatTile(
                title: "Cleared",
                value: "\(store.clearedStagesCount())",
                caption: "Stages done"
            )
            HomeStatTile(
                title: "Milestones",
                value: "\(store.unlockedAchievementsCount())/\(store.totalAchievementsCount())",
                caption: "Unlocked"
            )
        }
    }

    @ViewBuilder
    private var suggestedSection: some View {
        if let suggestion = store.suggestedNextAddress(difficulty: selectedDifficulty) {
            VStack(alignment: .leading, spacing: 10) {
                sectionHeader("Suggested next")
                Button {
                    path.append(RouteFactory.activityRoute(for: suggestion))
                } label: {
                    HStack(spacing: 14) {
                        SuggestedActivityGlyph(kind: suggestion.activity)
                            .frame(width: 52, height: 52)
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Continue improving")
                                .font(.caption.weight(.semibold))
                                .foregroundStyle(Color.appAccent)
                            Text("\(suggestion.activity.displayTitle) · Stage \(suggestion.levelIndex)")
                                .font(.headline)
                                .foregroundStyle(Color.appTextPrimary)
                                .adaptiveSingleLineButtonText()
                            Text("\(selectedDifficulty.displayTitle) · \(store.stars(for: suggestion)) / 3 stars")
                                .font(.caption)
                                .foregroundStyle(Color.appTextSecondary)
                        }
                        Spacer(minLength: 8)
                        ChevronGlyph()
                            .frame(width: 12, height: 18)
                    }
                    .padding(16)
                    .appCardShell()
                }
                .buttonStyle(.plain)
            }
        } else {
            VStack(alignment: .leading, spacing: 10) {
                sectionHeader("Suggested next")
                Text("Every stage at this difficulty is at three stars. Try another difficulty or revisit the grid for fun.")
                    .font(.footnote)
                    .foregroundStyle(Color.appTextSecondary)
                    .padding(16)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .appCardShell()
            }
        }
    }

    private var activitiesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Activities")
            ForEach(ActivityKind.allCases, id: \.self) { activity in
                Button {
                    path.append(AppRoute.levelBoard(activity: activity, difficulty: selectedDifficulty))
                } label: {
                    HStack(spacing: 14) {
                        SuggestedActivityGlyph(kind: activity)
                            .frame(width: 48, height: 48)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(activity.displayTitle)
                                .font(.headline)
                                .foregroundStyle(Color.appTextPrimary)
                            Text(activity.shortBlurb)
                                .font(.caption)
                                .foregroundStyle(Color.appTextSecondary)
                                .fixedSize(horizontal: false, vertical: true)
                            ProgressView(value: activityProgress(activity))
                                .tint(Color.appAccent)
                        }
                        Spacer(minLength: 4)
                        ChevronGlyph(color: Color.appTextSecondary)
                            .frame(width: 10, height: 16)
                    }
                    .padding(16)
                    .appCardShell()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func activityProgress(_ activity: ActivityKind) -> Double {
        let maxStars = LevelAddress.levelsPerTrack * 3
        let earned = store.totalStars(for: activity, difficulty: selectedDifficulty)
        return Double(earned) / Double(maxStars)
    }

    private var shortcutsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader("Shortcuts")
            shortcutRow(title: "Full stage browser", subtitle: "Every activity and difficulty") {
                selectedTab = 1
            }
            shortcutRow(title: "Challenge boards", subtitle: "Jump lists by difficulty") {
                selectedTab = 2
            }
            shortcutRow(title: "Milestones & stats", subtitle: "Achievements and reset") {
                selectedTab = 3
            }
        }
    }

    private func sectionHeader(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.caption2.weight(.bold))
            .foregroundStyle(Color.appTextSecondary)
            .tracking(0.8)
    }

    private func shortcutRow(title: String, subtitle: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.appTextPrimary)
                    Text(subtitle)
                        .font(.caption2)
                        .foregroundStyle(Color.appTextSecondary)
                }
                Spacer()
                CircleArrowGlyph()
                    .frame(width: 28, height: 28)
            }
            .padding(14)
            .appCardShell(cornerRadius: 14, elevated: false)
        }
        .buttonStyle(.plain)
    }
}

private struct HomeStatTile: View {
    let title: String
    let value: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title.uppercased())
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Color.appTextSecondary)
            Text(value)
                .font(.headline.weight(.bold))
                .foregroundStyle(Color.appTextPrimary)
                .minimumScaleFactor(0.65)
                .lineLimit(1)
            Text(caption)
                .font(.system(size: 9))
                .foregroundStyle(Color.appTextSecondary)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .appCardShell(cornerRadius: 14, elevated: false)
    }
}

private struct HomeHeroGlyph: View {
    let glow: CGFloat

    var body: some View {
        TimelineView(.animation(minimumInterval: 0.03, paused: false)) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let center = CGPoint(x: size.width / 2, y: size.height / 2)
                let wobble = sin(t * 2.2) * 3
                let glowBoost = Double(glow) * 0.08
                for ring in 0..<3 {
                    let r = size.width * 0.42 - CGFloat(ring) * 10 + wobble * 0.3
                    let ellipse = Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2, height: r * 2))
                    context.stroke(
                        ellipse,
                        with: .color(Color.appAccent.opacity(0.22 + Double(ring) * 0.12 + glowBoost)),
                        lineWidth: 1.2
                    )
                }
                let face = CGRect(x: center.x - 22, y: center.y - 22, width: 44, height: 44)
                let die = Path(roundedRect: face, cornerRadius: 10)
                context.fill(die, with: .color(Color.appPrimary.opacity(0.92)))
                context.stroke(die, with: .color(Color.appAccent), lineWidth: 1.5)
                let pipR: CGFloat = 4
                func pip(_ ox: CGFloat, _ oy: CGFloat) {
                    let p = CGPoint(x: center.x + ox, y: center.y + oy)
                    let r = CGRect(x: p.x - pipR, y: p.y - pipR, width: pipR * 2, height: pipR * 2)
                    context.fill(Path(ellipseIn: r), with: .color(Color.appTextPrimary))
                }
                pip(-10, -10)
                pip(10, 10)
                pip(0, 0)
            }
        }
    }
}

private struct ChevronGlyph: View {
    var color: Color = Color.appPrimary

    var body: some View {
        Canvas { context, size in
            var p = Path()
            p.move(to: CGPoint(x: size.width * 0.15, y: size.height * 0.12))
            p.addLine(to: CGPoint(x: size.width * 0.82, y: size.height * 0.5))
            p.addLine(to: CGPoint(x: size.width * 0.15, y: size.height * 0.88))
            context.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
    }
}

private struct CircleArrowGlyph: View {
    var body: some View {
        Canvas { context, size in
            let inset: CGFloat = 1
            let circle = Path(ellipseIn: CGRect(x: inset, y: inset, width: size.width - inset * 2, height: size.height - inset * 2))
            context.stroke(circle, with: .color(Color.appPrimary), lineWidth: 2)
            var arrow = Path()
            arrow.move(to: CGPoint(x: size.width * 0.38, y: size.height * 0.52))
            arrow.addLine(to: CGPoint(x: size.width * 0.68, y: size.height * 0.52))
            arrow.move(to: CGPoint(x: size.width * 0.58, y: size.height * 0.38))
            arrow.addLine(to: CGPoint(x: size.width * 0.68, y: size.height * 0.52))
            arrow.addLine(to: CGPoint(x: size.width * 0.58, y: size.height * 0.66))
            context.stroke(arrow, with: .color(Color.appAccent), style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
        }
    }
}

private struct SuggestedActivityGlyph: View {
    let kind: ActivityKind

    var body: some View {
        Canvas { context, size in
            let stroke = Color.appPrimary
            switch kind {
            case .diceDuel:
                let rect = CGRect(x: 8, y: 8, width: size.width - 16, height: size.height - 16)
                let p = Path(roundedRect: rect, cornerRadius: 8)
                context.fill(p, with: .color(Color.appSurface))
                context.stroke(p, with: .color(stroke), lineWidth: 2)
                let dot = min(size.width, size.height) * 0.08
                let c = CGPoint(x: size.width / 2, y: size.height / 2)
                context.fill(
                    Path(ellipseIn: CGRect(x: c.x - dot, y: c.y - dot, width: dot * 2, height: dot * 2)),
                    with: .color(Color.appAccent)
                )
            case .fortunesRoll:
                for i in 0..<3 {
                    let x = 6 + CGFloat(i) * (size.width - 12) / 3
                    let r = CGRect(x: x, y: size.height * 0.28, width: size.width * 0.22, height: size.width * 0.22)
                    let rp = Path(roundedRect: r, cornerRadius: 4)
                    context.stroke(rp, with: .color(stroke), lineWidth: 1.5)
                }
            case .luckyPath:
                var path = Path()
                path.move(to: CGPoint(x: 8, y: size.height * 0.65))
                path.addQuadCurve(
                    to: CGPoint(x: size.width - 8, y: size.height * 0.35),
                    control: CGPoint(x: size.width * 0.5, y: size.height * 0.2)
                )
                context.stroke(path, with: .color(Color.appAccent), style: StrokeStyle(lineWidth: 3, lineCap: .round))
                let hero = CGRect(x: size.width * 0.55, y: size.height * 0.22, width: 10, height: 10)
                context.fill(Path(ellipseIn: hero), with: .color(stroke))
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(AppStyle.cardFace)
                .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(AppStyle.cardRim, lineWidth: 1)
        )
    }
}
