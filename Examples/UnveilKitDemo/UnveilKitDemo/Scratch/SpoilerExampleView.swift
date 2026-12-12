//
//  SpoilerExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI
import UnveilKit

struct SpoilerExampleView: View {
    @State private var card = ScratchCardState()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Who was the stranger?")
                .font(.title2.bold())
            Text("It was her future self.")
                .scratchSpoiler(
                    isRevealed: $card.isRevealed,
                    revealLabel: Text("Reveal the story ending")
                )
                .font(.title3)
                .id(card.cycle)
            Text("Tap or scratch to reveal the ending.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            Button("Reset", systemImage: "arrow.counterclockwise") {
                card.reset()
            }
            .buttonStyle(.bordered)
        }
    }
}
