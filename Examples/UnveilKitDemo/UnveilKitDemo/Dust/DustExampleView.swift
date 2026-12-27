//
//  DustExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI
import UnveilKit

struct DustExampleView: View {
    @State private var isRevealed = false
    @State private var animateParticles = true
    @State private var preset = DustPresetPicker.Preset.standard

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Tap anywhere on the dust to reveal the landscape.")
                .foregroundStyle(.secondary)
            DustRevealView(
                isRevealed: $isRevealed,
                color: .white,
                background: Color(red: 0.13, green: 0.12, blue: 0.22),
                particles: preset.particles,
                isAnimated: animateParticles,
                revealLabel: Text("Reveal the hidden landscape")
            ) {
                LandscapeArtworkView().frame(height: 260)
            }
            .clipShape(.rect(cornerRadius: 28))
            DustPresetPicker(selection: $preset)
            Toggle("Animate particles", isOn: $animateParticles)
            Button("Reset", systemImage: "arrow.counterclockwise") {
                isRevealed = false
            }
            .buttonStyle(.bordered)
        }
    }
}

#Preview { ScrollView { DustExampleView().padding() } }
