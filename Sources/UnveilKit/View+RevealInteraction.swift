//
//  View+RevealInteraction.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI

extension View {
    // Apply before overlay so the cover keeps its own gestures and VoiceOver action.
    func revealInteraction(isRevealed: Bool) -> some View {
        disabled(!isRevealed)
            .allowsHitTesting(isRevealed)
            .accessibilityHidden(!isRevealed)
    }
}
