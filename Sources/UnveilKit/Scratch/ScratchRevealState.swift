//
//  ScratchRevealState.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 25.12.2026.
//

/// Observe the binding and the threshold decision together so a reset takes
/// precedence over changes to the completion rule in the same update.
enum ScratchRevealState: Equatable {
    case revealed
    case covered(progress: Double, shouldReveal: Bool)

    init(isRevealed: Bool, progress: Double, completion: ScratchRevealCompletion) {
        self = isRevealed
            ? .revealed
            : .covered(progress: progress, shouldReveal: completion.shouldReveal(progress: progress))
    }

    @MainActor
    func apply(
        from previous: Self,
        to surface: ScratchSurface,
        requestReveal: () -> Bool,
        onProgressChange: (Double) -> Void
    ) {
        switch self {
        case .revealed:
            surface.endStroke()
            surface.reset()
            onProgressChange(1)
        case .covered(let progress, _) where previous == .revealed:
            surface.reset()
            // A nonzero progress change delivers zero on the next update.
            if progress == 0 { onProgressChange(0) }
        case .covered(let progress, let shouldReveal):
            // Ask once per crossing. A declined write leaves the surface interactive.
            if shouldReveal, case .covered(_, false) = previous, requestReveal() { return }
            onProgressChange(progress)
        }
    }
}
