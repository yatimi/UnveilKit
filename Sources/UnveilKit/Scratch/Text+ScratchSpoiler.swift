//
//  Text+ScratchSpoiler.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

public extension Text {
    /// Tap to reveal or scratch this text without covering its surrounding background.
    /// Completion measures the text's rectangular layout, including line spacing.
    @MainActor
    func scratchSpoiler(
        isRevealed: Binding<Bool>,
        brushRadius: CGFloat = 12,
        completion: ScratchRevealCompletion = .automatic(threshold: 0.5),
        color: Color = .primary,
        revealLabel: Text = Text("Reveal text")
    ) -> some View {
        var spoiler = ScratchRevealView(
            isRevealed: isRevealed,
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
