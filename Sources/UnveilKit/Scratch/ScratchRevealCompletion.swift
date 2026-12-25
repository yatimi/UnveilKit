//
//  ScratchRevealCompletion.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 10.12.2026.
//

/// Controls when scratching removes the remaining cover.
public enum ScratchRevealCompletion: Equatable, Sendable {
    /// Scratching never changes the reveal binding automatically.
    case manual

    /// Requests a reveal when approximate coverage reaches the given fraction in (0, 1].
    /// If the binding declines the request, progress updates continue. Another request
    /// requires a new threshold crossing.
    /// Invalid thresholds disable automatic completion. Changing the threshold
    /// applies to existing progress; it does not reset or conceal revealed content.
    case automatic(threshold: Double)

    func shouldReveal(progress: Double) -> Bool {
        guard case let .automatic(threshold) = self,
              threshold.isFinite, threshold > 0, threshold <= 1,
              progress.isFinite, (0...1).contains(progress) else { return false }
        return progress >= threshold
    }
}
