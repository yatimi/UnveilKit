//
//  RippleExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct RippleExampleView: View {
    @State private var revealed = false
    @State private var settings = RippleSettings()

    var body: some View {
        PlaygroundView(title: "Ripple", source: { _ in settings.swiftExample }, restore: {
            settings = RippleSettings()
            revealed = false
        }) { height in
            RippleRevealView(
                isRevealed: $revealed, style: settings.style, origin: settings.rippleOrigin,
                revealsOnTap: settings.revealsOnTap,
                revealAnimation: settings.revealAnimation,
                hapticsEnabled: settings.haptics, revealLabel: Text("Reveal the landscape")
            ) {
                LandscapeArtworkView().frame(height: height)
            } cover: {
                RippleArtwork(finish: settings.finish, revealsOnTap: settings.revealsOnTap)
            }
            .clipShape(.rect(cornerRadius: 28))

            RevealActions(isRevealed: $revealed)
        } controls: {
            RippleControls(settings: $settings)
        }
        .onChange(of: settings) { previous, current in
            if revealed && current.requiresReplay(comparedTo: previous) { revealed = false }
        }
    }
}

#Preview { NavigationStack { RippleExampleView() } }
