//
//  Text+DustSpoiler.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

public extension Text {
    /// Conceals this entire text with dust following its lines. The surrounding
    /// background stays visible. Apply layout modifiers such as padding afterwards.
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
            .disabled(!isRevealed)
            .allowsHitTesting(isRevealed)
            .accessibilityHidden(!isRevealed)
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
