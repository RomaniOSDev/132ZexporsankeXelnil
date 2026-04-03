//
//  DiceDuelView.swift
//  132ZexporsankeXelnil
//

import SwiftUI

struct DiceDuelView: View {
    @EnvironmentObject private var store: GameProgressStore
    @StateObject private var model: DiceDuelViewModel
    @Binding var path: NavigationPath
    @State private var dragLift: CGFloat = 0

    init(address: LevelAddress, path: Binding<NavigationPath>) {
        _model = StateObject(wrappedValue: DiceDuelViewModel(address: address))
        _path = path
    }

    var body: some View {
        ScreenScrollContainer {
            VStack(alignment: .leading, spacing: 16) {
                Text("Dice Duel")
                    .font(.title2.weight(.bold))
                    .foregroundStyle(Color.appTextPrimary)
                Text(model.message)
                    .foregroundStyle(Color.appTextSecondary)
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)

                if case .intro = model.phase {
                    Button(action: { model.beginMatch() }) {
                        Text("Start Round")
                            .adaptiveSingleLineButtonText()
                    }
                    .buttonStyle(PrimaryProminentButtonStyle())
                }

                ZStack {
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .fill(AppStyle.cardFace)
                        .frame(minHeight: 180)
                        .shadow(color: Color.black.opacity(0.52), radius: 22, x: 0, y: 12)
                        .shadow(color: Color.appAccent.opacity(0.18), radius: 16, x: 0, y: 6)
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .stroke(AppStyle.cardRim, lineWidth: 1.5)
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 22, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.appTextPrimary.opacity(0.06), Color.clear],
                                        startPoint: .top,
                                        endPoint: .center
                                    )
                                )
                        )
                        .offset(y: dragLift * 0.08)
                        .gesture(
                            DragGesture(minimumDistance: 24)
                                .onChanged { value in
                                    dragLift = min(40, max(0, -value.translation.height))
                                }
                                .onEnded { _ in
                                    if dragLift > 12 {
                                        if case .intro = model.phase {
                                            model.beginMatch()
                                        } else {
                                            model.rollPlayerDice()
                                        }
                                    }
                                    withAnimation(.spring(response: 0.45, dampingFraction: 0.78)) {
                                        dragLift = 0
                                    }
                                }
                        )

                    VStack(spacing: 10) {
                        Text("Your dice")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.appTextSecondary)
                        diceRow(
                            values: model.playerDice,
                            held: model.heldIndices,
                            rolling: model.isRolling,
                            interactive: model.phase == .playerTurn,
                            onToggle: model.toggleHold
                        )
                        Divider().background(Color.appTextSecondary.opacity(0.3))
                        Text("Rival dice")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(Color.appTextSecondary)
                        diceRow(
                            values: model.rivalDice,
                            held: [],
                            rolling: model.phase == .opponentRolling,
                            interactive: false,
                            onToggle: { _ in }
                        )
                    }
                    .padding(16)
                }

                HStack(spacing: 12) {
                    Button(action: { model.rollPlayerDice() }) {
                        Text("Roll")
                            .adaptiveSingleLineButtonText()
                    }
                    .buttonStyle(SecondarySurfaceButtonStyle())
                    .disabled(!canRoll)

                    Button(action: { model.standPat() }) {
                        Text("Stand")
                            .adaptiveSingleLineButtonText()
                    }
                    .buttonStyle(PrimaryProminentButtonStyle())
                    .disabled(!canStand)
                }

                if case .finished = model.phase, let outcome = model.buildOutcome() {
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

    private var canRoll: Bool {
        guard case .playerTurn = model.phase else { return false }
        return !model.isRolling && model.rerollsLeft > 0
    }

    private var canStand: Bool {
        guard case .playerTurn = model.phase else { return false }
        return !model.isRolling
    }

    private func diceRow(
        values: [Int],
        held: Set<Int>,
        rolling: Bool,
        interactive: Bool,
        onToggle: @escaping (Int) -> Void
    ) -> some View {
        HStack(spacing: 10) {
            ForEach(values.indices, id: \.self) { idx in
                if interactive {
                    Button {
                        onToggle(idx)
                    } label: {
                        DiceFaceShape(
                            value: values[idx],
                            edge: 58,
                            isHeld: held.contains(idx),
                            isRolling: rolling
                        )
                    }
                    .buttonStyle(.plain)
                    .disabled(rolling)
                } else {
                    DiceFaceShape(
                        value: values[idx],
                        edge: 58,
                        isHeld: false,
                        isRolling: rolling
                    )
                }
            }
        }
    }

    private func finalize(_ outcome: ActivitySessionOutcome) {
        let prior = Set(store.achievements().filter(\.unlocked).map(\.id))
        store.recordSession(address: model.address, outcome: outcome)
        let fresh = store.newlyUnlockedAchievements(comparedTo: prior).map(\.id)
        path.append(AppRoute.wrapUp(address: model.address, outcome: outcome, freshAchievements: fresh))
    }
}
