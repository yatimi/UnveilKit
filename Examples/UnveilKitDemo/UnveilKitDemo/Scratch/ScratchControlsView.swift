//
//  ScratchControlsView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct ScratchControlsView: View {
    @Binding var brushRadius: Double
    let isRevealed: Bool
    let reveal: () -> Void
    let reset: () -> Void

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
        Button("Reveal all", systemImage: "eye", action: reveal).disabled(isRevealed)
        Button("Reset", systemImage: "arrow.counterclockwise", action: reset)
    }
}
