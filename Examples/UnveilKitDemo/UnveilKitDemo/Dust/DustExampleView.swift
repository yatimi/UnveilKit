//
//  DustExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI
import UnveilKit

struct DustExampleView: View {
    @State private var revealed = false
    @State private var settings = DustSettings()

    var body: some View {
        PlaygroundView(title: "Dust", source: settings.swiftExample(in:), restore: {
            settings = DustSettings()
            revealed = false
        }) { height in
            DustRevealView(
                isRevealed: $revealed, revealsOnTap: settings.revealsOnTap,
                color: settings.color, background: settings.background,
                particles: settings.particles, isAnimated: settings.animated,
                revealLabel: Text("Reveal the landscape")
            ) {
                LandscapeArtworkView().frame(height: height)
            }
            .clipShape(.rect(cornerRadius: 28))

            RevealActions(isRevealed: $revealed)
        } controls: {
            DustControls(settings: $settings)
        }
        .onChange(of: settings) {
            if revealed { revealed = false }
        }
    }
}

#Preview { NavigationStack { DustExampleView() } }
