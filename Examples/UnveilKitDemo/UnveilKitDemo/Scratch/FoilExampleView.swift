//
//  FoilExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI
import UnveilKit

struct FoilExampleView: View {
    @State private var card = ScratchCardState()
    @State private var animateReflection = true
    @State private var tint = Color.orange

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Scratch the foil to reveal your reward.")
                .foregroundStyle(.secondary)
            ScratchRevealView(
                isRevealed: $card.isRevealed,
                completion: .automatic(threshold: 0.65),
                revealLabel: Text("Reveal your reward")
            ) {
                ScratchRewardView()
            } cover: {
                FoilCover(tint: tint, isAnimated: animateReflection && !card.isRevealed)
                    .overlay {
                        Label("Scratch here", systemImage: "sparkles")
                            .font(.headline)
                            .foregroundStyle(.black)
                            .padding(16)
                            .background(.white.opacity(0.8), in: Capsule())
                            .padding(24)
                    }
            }
            .id(card.cycle)
            .clipShape(.rect(cornerRadius: 28))
            Toggle("Animate reflection", isOn: $animateReflection)
            ColorPicker("Foil tint", selection: $tint, supportsOpacity: false)
            Button("Reset", systemImage: "arrow.counterclockwise") {
                card.reset()
            }
            .buttonStyle(.bordered)
        }
    }
}

#Preview { ScrollView { FoilExampleView().padding() } }
