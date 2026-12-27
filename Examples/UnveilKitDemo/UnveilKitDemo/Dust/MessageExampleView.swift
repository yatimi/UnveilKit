//
//  MessageExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI
import UnveilKit

struct MessageExampleView: View {
    @State private var isRevealed = false
    @State private var preset = DustPresetPicker.Preset.standard

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("A note to my future self")
                .font(.title2.bold())
            Text("Take the long way home.")
                .dustSpoiler(
                    isRevealed: $isRevealed,
                    particles: preset.particles,
                    revealLabel: Text("Reveal message")
                )
                .font(.title3)
            DustPresetPicker(selection: $preset)
            if isRevealed {
                Button("Hide message", systemImage: "arrow.counterclockwise") {
                    isRevealed = false
                }
                .buttonStyle(.bordered)
            } else {
                Text("Tap the dust to read the message.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
