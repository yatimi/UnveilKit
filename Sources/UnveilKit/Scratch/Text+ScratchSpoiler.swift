//
//  Text+ScratchSpoiler.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

public extension Text {
    /// Hides this text while preserving the background. Tap to open or scratch through the grain.
    /// Scratching starts after 24 points of movement. In a scroll view, hold briefly
    /// before scratching along the scroll direction. Links become interactive
    /// when the grain finishes fading.
    ///
    /// - Parameters:
    ///   - isRevealed: Set to true to show the text or false to restore the grain.
    ///   - brushRadius: Radius of the scratch brush in points. Defaults to 12.
    ///   - completion: Defaults to half the text rectangle, including line spacing. A tap always opens it.
    ///   - color: Grain tint. Defaults to the primary foreground color.
    ///   - revealLabel: VoiceOver action label while the text is hidden.
    @MainActor
    func scratchSpoiler(
        isRevealed: Binding<Bool>,
        brushRadius: CGFloat = 12,
        completion: ScratchRevealCompletion = .automatic(threshold: 0.5),
        color: Color = .primary,
        revealLabel: Text = Text("Reveal text")
    ) -> some View {
        scratchSpoiler(
            state: Binding(isRevealed: isRevealed),
            brushRadius: brushRadius, completion: completion, color: color, revealLabel: revealLabel
        )
    }

    /// Hides this text under scratchable grain that can be reset at any point.
    /// Links become interactive when the grain finishes fading.
    ///
    /// - Parameters:
    ///   - state: Controls disclosure and reset. Tapping the text reveals it.
    ///   - brushRadius: Radius of the scratch brush in points. Defaults to 12.
    ///   - completion: Defaults to half the text rectangle, including line spacing.
    ///   - color: Grain tint. Defaults to the primary foreground color.
    ///   - revealLabel: VoiceOver action label while the text is hidden.
    @MainActor
    func scratchSpoiler(
        state: Binding<ScratchState>,
        brushRadius: CGFloat = 12,
        completion: ScratchRevealCompletion = .automatic(threshold: 0.5),
        color: Color = .primary,
        revealLabel: Text = Text("Reveal text")
    ) -> some View {
        var spoiler = ScratchRevealView(
            state: state,
            brushRadius: brushRadius,
            completion: completion,
            revealLabel: revealLabel
        ) {
            self
        } cover: {
            ScratchTextCover(text: self, color: color)
        }
        spoiler.isTextSpoiler = true
        return spoiler
    }
}
