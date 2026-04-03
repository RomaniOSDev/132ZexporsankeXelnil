//
//  FortunesRollView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct FortunesRollView: View {
    @EnvironmentObject private var store: GameProgressStore
    @StateObject private var model: FortunesRollViewModel
    @Binding var path: NavigationPath

    init(address: LevelAddress, path: Binding<NavigationPath>) {
        _model = StateObject(wrappedValue: FortunesRollViewModel(address: address))
        _path = path
    }

    var body: some View {
        ScreenScrollContainer {
            VStack(alignment: .leading, spacing: 16) {
                Text("Fortune's Roll")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)
                Text("Target threshold: \(model.targetThreshold). Sums above it count as High.")
                    .foregroundStyle(Color.appTextSecondary)
                    .font(.subheadline)

                Text(model.lastVerdict)
                    .foregroundStyle(Color.appTextPrimary)
                    .font(.body)

                HStack(spacing: 10) {
                    statPill(title: "Round", value: "\(min(model.roundIndex + 1, model.totalRounds))/\(model.totalRounds)")
                    statPill(title: "Hits", value: "\(model.correctCount)")
                }

                HStack(spacing: 10) {
                    ForEach(FortunesRollViewModel.Prediction.allCases, id: \.self) { prediction in
                        Button {
                            model.selectedPrediction = prediction
                        } label: {
                            predictionChipLabel(prediction: prediction, selected: model.selectedPrediction == prediction)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .disabled(model.step != .choose)

                Button(action: { model.commitPrediction() }) {
                    Text("Reveal Roll")
                        .adaptiveSingleLineButtonText()
                }
                .buttonStyle(PrimaryProminentButtonStyle())
                .disabled(model.selectedPrediction == nil || model.step != .choose)

                diceStrip

                if model.step == .roundSummary {
                    Button(action: { model.advanceRound() }) {
                        Text("Continue")
                            .adaptiveSingleLineButtonText()
                    }
                    .buttonStyle(SecondarySurfaceButtonStyle())
                }

                if model.step == .complete, let outcome = model.buildOutcome() {
                    Button(action: { finalize(outcome) }) {
                        Text("View Results")
                            .adaptiveSingleLineButtonText()
                    }
                    .buttonStyle(PrimaryProminentButtonStyle())
                }
            }
        }
        .appScreenBackground()
        .navigationBarTitleDisplayMode(.inline)
        .appNavigationBarStyle()
    }

    @ViewBuilder
    private func predictionChipLabel(prediction: FortunesRollViewModel.Prediction, selected: Bool) -> some View {
        Text(prediction == .low ? "Low" : "High")
            .font(.headline.weight(.semibold))
            .foregroundStyle(Color.appTextPrimary)
            .frame(maxWidth: .infinity)
            .frame(minHeight: 48)
            .background(
                Group {
                    if selected {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AppStyle.primaryButtonFill)
                            .shadow(color: Color.black.opacity(0.35), radius: 10, x: 0, y: 5)
                    } else {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(AppStyle.cardFace)
                            .shadow(color: Color.black.opacity(0.28), radius: 8, x: 0, y: 4)
                    }
                }
            )
            .overlay(
                Group {
                    if selected {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(Color.appAccent.opacity(0.45), lineWidth: 1)
                    } else {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .stroke(AppStyle.cardRim, lineWidth: 1)
                    }
                }
            )
    }

    private var diceStrip: some View {
        HStack(spacing: 12) {
            ForEach(model.diceValues.indices, id: \.self) { idx in
                DiceFaceShape(
                    value: model.diceValues[idx],
                    edge: 64,
                    isHeld: false,
                    isRolling: model.isSuspense
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .padding(.vertical, 14)
        .padding(.horizontal, 10)
        .appCardShell(cornerRadius: 18, elevated: false)
    }

    private func statPill(title: String, value: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title.uppercased())
                .font(.caption2.weight(.semibold))
                .foregroundStyle(Color.appTextSecondary)
            Text(value)
                .font(.headline)
                .foregroundStyle(Color.appTextPrimary)
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .appCardShell(cornerRadius: 14, elevated: false)
    }

    private func finalize(_ outcome: ActivitySessionOutcome) {
        let prior = Set(store.achievements().filter(\.unlocked).map(\.id))
        store.recordSession(address: model.address, outcome: outcome)
        let fresh = store.newlyUnlockedAchievements(comparedTo: prior).map(\.id)
        path.append(AppRoute.wrapUp(address: model.address, outcome: outcome, freshAchievements: fresh))
    }
}
