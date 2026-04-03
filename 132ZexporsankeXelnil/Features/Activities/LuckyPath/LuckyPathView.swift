//
//  LuckyPathView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct LuckyPathView: View {
    @EnvironmentObject private var store: GameProgressStore
    @StateObject private var model: LuckyPathViewModel
    @Binding var path: NavigationPath

    init(address: LevelAddress, path: Binding<NavigationPath>) {
        _model = StateObject(wrappedValue: LuckyPathViewModel(address: address))
        _path = path
    }

    var body: some View {
        ScreenScrollContainer {
            VStack(alignment: .leading, spacing: 16) {
                Text("Lucky Path")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)
                Text(model.status)
                    .foregroundStyle(Color.appTextSecondary)
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)

                branchPicker

                boardCanvas
                    .frame(height: 220)

                HStack {
                    statTile(title: "Roll", value: "\(model.lastRoll)")
                    statTile(title: "Turns", value: "\(model.turnsUsed)/\(model.turnBudget)")
                    statTile(title: "Step", value: "\(model.position + 1)/\(model.tiles.count)")
                }

                if !model.reachedEnd && !model.isFailed {
                    Button(action: { model.rollAndAdvance() }) {
                        Text("Roll & Move")
                            .adaptiveSingleLineButtonText()
                    }
                    .buttonStyle(PrimaryProminentButtonStyle())
                    .disabled(model.isAnimating)
                }

                if model.reachedEnd || model.isFailed, let outcome = model.buildOutcome() {
                    Button(action: { finalize(outcome) }) {
                        Text("View Results")
                            .adaptiveSingleLineButtonText()
                    }
                    .buttonStyle(SecondarySurfaceButtonStyle())
                }
            }
        }
        .appScreenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationBarStyle()
    }

    private var branchPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Branch bias for forks")
                .font(.caption.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
            HStack(spacing: 10) {
                branchButton(title: "Branch A", tag: 0)
                branchButton(title: "Branch B", tag: 1)
            }
        }
    }

    private func branchButton(title: String, tag: Int) -> some View {
        let selected = model.chosenBranch % 2 == tag
        return Button {
            model.chosenBranch = tag
        } label: {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color.appTextPrimary)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(
                    Group {
                        if selected {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(AppStyle.primaryButtonFill)
                                .shadow(color: Color.black.opacity(0.35), radius: 8, x: 0, y: 4)
                        } else {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .fill(AppStyle.cardFace)
                                .shadow(color: Color.black.opacity(0.25), radius: 6, x: 0, y: 3)
                        }
                    }
                )
                .overlay(
                    Group {
                        if selected {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(Color.appAccent.opacity(0.5), lineWidth: 1)
                        } else {
                            RoundedRectangle(cornerRadius: 12, style: .continuous)
                                .stroke(AppStyle.cardRim, lineWidth: 1)
                        }
                    }
                )
        }
        .buttonStyle(.plain)
    }

    private var boardCanvas: some View {
        GeometryReader { _ in
            Canvas { context, size in
                let lane = Path { p in
                    p.move(to: CGPoint(x: 16, y: size.height * 0.55))
                    p.addQuadCurve(
                        to: CGPoint(x: size.width - 16, y: size.height * 0.45),
                        control: CGPoint(x: size.width * 0.5, y: size.height * 0.2)
                    )
                }
                context.stroke(lane, with: .color(Color.appAccent.opacity(0.65)), style: StrokeStyle(lineWidth: 4, lineCap: .round, dash: [8, 6]))

                let count = max(1, model.tiles.count)
                for index in model.tiles.indices {
                    let t = CGFloat(index) / CGFloat(count - 1)
                    let x = 24 + (size.width - 48) * t
                    let y = size.height * 0.55 - sin(t * .pi) * 46
                    let rect = CGRect(x: x - 10, y: y - 10, width: 20, height: 20)
                    let tilePath = Path(ellipseIn: rect)
                    let fill: Color
                    switch model.tiles[index].kind {
                    case .plain: fill = Color.appSurface
                    case .boost: fill = Color.appAccent.opacity(0.85)
                    case .setback: fill = Color.appTextSecondary.opacity(0.55)
                    case .crossroads: fill = Color.appPrimary.opacity(0.75)
                    }
                    context.fill(tilePath, with: .color(fill))
                    context.stroke(tilePath, with: .color(Color.appTextPrimary.opacity(0.35)), lineWidth: 1)
                }

                let heroT = CGFloat(model.position) / CGFloat(max(1, count - 1))
                let hx = 24 + (size.width - 48) * heroT
                let hy = size.height * 0.55 - sin(heroT * .pi) * 46 - 22
                var hero = Path()
                hero.addEllipse(in: CGRect(x: hx - 14, y: hy - 14, width: 28, height: 28))
                context.fill(hero, with: .color(Color.appPrimary))
                context.stroke(hero, with: .color(Color.appAccent), lineWidth: 2)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(AppStyle.cardFace)
                .shadow(color: Color.black.opacity(0.45), radius: 16, x: 0, y: 8)
                .shadow(color: Color.appPrimary.opacity(0.12), radius: 10, x: 0, y: 4)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .stroke(AppStyle.cardRim, lineWidth: 1)
        )
    }

    private func statTile(title: String, value: String) -> some View {
        VStack(spacing: 4) {
            Text(title.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
            Text(value)
                .font(.headline.monospacedDigit())
                .foregroundStyle(Color.appTextPrimary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 10)
        .appCardShell(cornerRadius: 12, elevated: false)
    }

    private func finalize(_ outcome: ActivitySessionOutcome) {
        let prior = Set(store.achievements().filter(\.unlocked).map(\.id))
        store.recordSession(address: model.address, outcome: outcome)
        let fresh = store.newlyUnlockedAchievements(comparedTo: prior).map(\.id)
        path.append(AppRoute.wrapUp(address: model.address, outcome: outcome, freshAchievements: fresh))
    }
}
