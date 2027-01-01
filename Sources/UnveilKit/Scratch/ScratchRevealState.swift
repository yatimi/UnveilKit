//
//  ScratchRevealState.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 25.12.2026.
//

import SwiftUI

/// Observe the binding and the threshold decision together so a reset takes
/// precedence over changes to the completion rule in the same update.
struct ScratchRevealState: Equatable {
    private let generation: UInt
    private let layoutRevision: UInt
    private let isRevealed: Bool
    private let progress: Double
    private let shouldReveal: Bool

    @MainActor
    init(state: ScratchState, surface: ScratchSurface, completion: ScratchRevealCompletion) {
        generation = state.resetGeneration
        layoutRevision = surface.layoutRevision
        isRevealed = state.isRevealed
        // Discard the previous cycle before evaluating a new threshold or reporting progress.
        progress = !isRevealed && generation == surface.generation ? surface.progress : 0
        shouldReveal = completion.shouldReveal(progress: progress)
    }

    @MainActor
    func apply(
        from previous: Self,
        to surface: ScratchSurface,
        state: Binding<ScratchState>,
        onProgressChange: (Double) -> Void
    ) {
        // A child can reset or reveal the card before this onChange runs.
        guard matches(state.wrappedValue) else { return }

        if isRevealed || previous.isRevealed || generation != surface.generation {
            surface.reset(to: generation)
            surface.reportProgress(isRevealed ? 1 : 0, to: onProgressChange)
            return
        }

        // The cover can clear its marks between body evaluation and onChange.
        guard layoutRevision == surface.layoutRevision else { return }

        let wasAtThreshold = layoutRevision == previous.layoutRevision && previous.shouldReveal
        if shouldReveal, !wasAtThreshold {
            state.wrappedValue.reveal()
            // An accepted reveal or a reset in the setter gets its own snapshot.
            guard matches(state.wrappedValue) else { return }
        }

        // More input preserves the crossing but supersedes the older coverage value.
        guard progress == surface.progress else { return }
        surface.reportProgress(progress, to: onProgressChange)
    }

    private func matches(_ state: ScratchState) -> Bool {
        generation == state.resetGeneration && isRevealed == state.isRevealed
    }
}
