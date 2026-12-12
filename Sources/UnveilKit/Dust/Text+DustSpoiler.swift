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
    ///   - revealsOnTap: Set to false to use an external accessible control.
    ///   - color: Particle tint. Defaults to the primary foreground color.
    ///   - isAnimated: Whether the dust drifts while covered.
    ///   - revealAnimation: Fade for the text. Pass nil to skip the fade and particle dissolution.
    ///   - revealLabel: VoiceOver action label while the text is hidden.
    @MainActor
    func dustSpoiler(
        isRevealed: Binding<Bool>,
        revealsOnTap: Bool = true,
        color: Color = .primary,
        isAnimated: Bool = true,
        revealAnimation: Animation? = .easeOut(duration: 0.6),
        revealLabel: Text = Text("Reveal text")
    ) -> some View {
        DustSpoiler(
            text: self, isRevealed: isRevealed, revealsOnTap: revealsOnTap,
            color: color, isAnimated: isAnimated, revealAnimation: revealAnimation,
            revealLabel: revealLabel
        )
    }
}

private struct DustSpoiler: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let text: Text
    @Binding var isRevealed: Bool
    let revealsOnTap: Bool
    let color: Color
    let isAnimated: Bool
    let revealAnimation: Animation?
    let revealLabel: Text

    var body: some View {
        text
            .opacity(isRevealed ? 1 : 0)
            .animation(isRevealed && !reduceMotion ? revealAnimation : nil, value: isRevealed)
            .revealInteraction(isRevealed: isRevealed)
            .overlay {
                DustCoverLayer(
                    isRevealed: $isRevealed, revealsOnTap: revealsOnTap,
                    color: color, background: .clear, isAnimated: isAnimated,
                    revealAnimation: revealAnimation, revealLabel: revealLabel,
                    spoilerText: text
                )
            }
    }
}
