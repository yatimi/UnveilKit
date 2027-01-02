//
//  View+RevealInteraction.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI

extension View {
    // Apply before overlay so the cover keeps its own gestures and VoiceOver action.
    func revealInteraction(enabled: Bool) -> some View {
        disabled(!enabled)
            .allowsHitTesting(enabled)
            .accessibilityHidden(!enabled)
    }

    func revealDrag(
        isDragging: GestureState<Bool>,
        onChanged: @escaping (DragGesture.Value) -> Void,
        onEnded: @escaping (DragGesture.Value) -> Void
    ) -> some View {
        // Give a scroll pan time to begin. A separate hold claims the touch
        // for the cover when the user wants to drag along the scroll axis.
        gesture(
            DragGesture(minimumDistance: 24)
                .updating(isDragging) { _, active, _ in active = true }
                .onChanged(onChanged)
                .onEnded(onEnded)
        )
        .gesture(LongPressGesture(minimumDuration: 0.18))
    }
}
