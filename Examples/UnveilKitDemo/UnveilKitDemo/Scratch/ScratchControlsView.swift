//
//  ScratchControlsView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI
import UnveilKit

struct ScratchControlsView: View {
    @Binding var brushRadius: Double
    @Binding var card: ScratchState

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Brush size").font(.headline)
            Slider(value: $brushRadius, in: 12...48) { Text("Brush radius") }
                .accessibilityValue("\(Int(brushRadius)) points")
            ViewThatFits(in: .horizontal) {
                HStack { actions }
                VStack(alignment: .leading) { actions }
            }
            .buttonStyle(.bordered)
        }
    }

    @ViewBuilder
    private var actions: some View {
        Button("Reveal all", systemImage: "eye") { card.reveal() }
            .disabled(card.isRevealed)
        Button("Reset", systemImage: "arrow.counterclockwise") { card.reset() }
    }
}
