//
//  ScratchRevealState.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 25.12.2026.
//

/// Observe the binding and the threshold decision together so a reset takes
/// precedence over changes to the completion rule in the same update.
struct ScratchRevealState: Equatable {
    private let generation: UInt
    private let isRevealed: Bool
    private let progress: Double
    private let shouldReveal: Bool

    @MainActor
    init(state: ScratchState, surface: ScratchSurface, completion: ScratchRevealCompletion) {
        generation = state.resetGeneration
        isRevealed = state.isRevealed
        // Discard the previous cycle before evaluating a new threshold or reporting progress.
        progress = !isRevealed && generation == surface.generation ? surface.progress : 0
        shouldReveal = completion.shouldReveal(progress: progress)
    }

    @MainActor
    func apply(
        from previous: Self,
        to surface: ScratchSurface,
        requestReveal: () -> Bool,
        onProgressChange: (Double) -> Void
    ) {
        if isRevealed || previous.isRevealed || generation != surface.generation {
            surface.reset(to: generation)
            onProgressChange(isRevealed ? 1 : 0)
            return
        }

        // Ask once per crossing. A declined write leaves the surface interactive.
        if shouldReveal, !previous.shouldReveal, requestReveal() { return }
        onProgressChange(progress)
    }
}
