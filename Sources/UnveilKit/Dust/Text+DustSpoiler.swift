//
//  Text+DustSpoiler.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

public extension Text {
    /// Hides this text with dust that follows its lines. Apply padding and backgrounds afterwards.
    ///
    /// - Parameters:
    ///   - isRevealed: Set to true to show the text or false to hide it again.
    ///   - revealsOnTap: Set to false to use an accessible external control.
    ///   - color: Particle tint. Defaults to the primary foreground color.
    ///   - isAnimated: Whether the dust drifts while covered.
    ///   - revealAnimation: A finite, nonrepeating fade. Links become interactive after the fade.
    ///     Pass nil to skip the fade and particle dissolution.
    ///   - revealLabel: VoiceOver action label when tap to reveal is enabled.
    @MainActor
    func dustSpoiler(
        isRevealed: Binding<Bool>,
        revealsOnTap: Bool = true,
        color: Color = .primary,
        isAnimated: Bool = true,
        revealAnimation: Animation? = .easeOut(duration: 0.6),
        revealLabel: Text = Text("Reveal text")
    ) -> some View {
        dustSpoiler(
            isRevealed: isRevealed, revealsOnTap: revealsOnTap, color: color, particles: .standard,
            isAnimated: isAnimated, revealAnimation: revealAnimation, revealLabel: revealLabel
        )
    }

    /// Hides the text with custom dust particles that follow its lines.
    ///
    /// - Parameters:
    ///   - isRevealed: Set to true to show the text or false to hide it again.
    ///   - revealsOnTap: Set to false to use an accessible external control.
    ///   - color: Particle tint. Defaults to the primary foreground color.
    ///   - particles: A preset or custom settings relative to the text defaults.
    ///   - isAnimated: Whether the particle field animates while covered. Reduce Motion freezes it.
    ///   - revealAnimation: A finite, nonrepeating fade. Links become interactive after the fade.
    ///     Pass nil to skip the fade and particle dissolution.
    ///   - revealLabel: VoiceOver action label when tap to reveal is enabled.
    @MainActor
    func dustSpoiler(
        isRevealed: Binding<Bool>,
        revealsOnTap: Bool = true,
        color: Color = .primary,
        particles: DustParticleConfiguration,
        isAnimated: Bool = true,
        revealAnimation: Animation? = .easeOut(duration: 0.6),
        revealLabel: Text = Text("Reveal text")
    ) -> some View {
        DustSpoiler(
            text: self, isRevealed: isRevealed, revealsOnTap: revealsOnTap,
            color: color, particles: particles, isAnimated: isAnimated, revealAnimation: revealAnimation,
            revealLabel: revealLabel
        )
    }
}

private struct DustSpoiler: View {
    let text: Text
    @Binding var isRevealed: Bool
    let revealsOnTap: Bool
    let color: Color
    let particles: DustParticleConfiguration
    let isAnimated: Bool
    let revealAnimation: Animation?
    let revealLabel: Text

    var body: some View {
        RevealTransition(isRevealed: isRevealed, animation: revealAnimation) { transition in
            text
                .opacity(isRevealed ? 1 : 0)
                .modifier(transition)
                .revealInteraction(enabled: transition.isInteractive)
                .overlay {
                    DustCoverLayer(
                        isRevealed: $isRevealed, revealsOnTap: revealsOnTap,
                        color: color, background: .clear, particles: particles, isAnimated: isAnimated,
                        transition: transition, revealLabel: revealLabel,
                        spoilerText: text
                    )
                }
        }
    }
}
