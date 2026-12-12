//
//  ArtworkExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI
import UnveilKit

struct ArtworkExampleView: View {
    @State private var card = ScratchCardState()

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Scratch as much as you like, or reveal the whole scene.")
                .foregroundStyle(.secondary)
            ScratchRevealView(
                isRevealed: $card.isRevealed,
                brushRadius: 32,
                revealAnimation: .easeInOut(duration: 0.6),
                revealLabel: Text("Reveal the mountain illustration")
            ) {
                LandscapeArtworkView()
                    .frame(height: 260)
                    .frame(maxWidth: .infinity)
            } cover: {
                LinearGradient(
                    colors: [.cyan, .indigo],
                    startPoint: .topLeading, endPoint: .bottomTrailing
                )
                .overlay {
                    Image(systemName: "sparkles")
                        .font(.largeTitle)
                        .foregroundStyle(.white)
                }
            }
            .id(card.cycle)
            .clipShape(.rect(cornerRadius: 28))
            VStack(alignment: .leading, spacing: 12) {
                Button("Reveal illustration", systemImage: "eye") { card.isRevealed = true }
                    .disabled(card.isRevealed)
                Button("Reset", systemImage: "arrow.counterclockwise") {
                    card.reset()
                }
            }
            .buttonStyle(.bordered)
        }
    }
}
