//
//  ScratchState.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 26.12.2026.
//

import SwiftUI

/// Controls disclosure and reset for a scratch card or text spoiler.
///
/// Store one value per surface in `@State` and pass its binding to the view.
/// The view keeps its own scratch marks and reports coverage separately.
public struct ScratchState: Sendable {
    /// Whether the surface has started or completed a full reveal.
    /// Interaction with the content waits for the opening animation to finish.
    /// In manual mode, scratching alone leaves this false even at full coverage.
    public private(set) var isRevealed: Bool

    // A partial reset must be observable even when isRevealed stays false.
    private(set) var resetGeneration: UInt = 0

    /// Creates the initial state for a scratch card or text spoiler.
    ///
    /// - Parameter isRevealed: Whether the surface starts open.
    public init(isRevealed: Bool = false) {
        self.isRevealed = isRevealed
    }

    /// Reveals the entire content.
    public mutating func reveal() {
        isRevealed = true
    }

    /// Restores the cover and clears all marks without replacing the content.
    ///
    /// Call this on the existing state, including when reusing the view for a new message.
    /// An active scratch gesture is ignored until it ends.
    public mutating func reset() {
        isRevealed = false
        resetGeneration &+= 1
    }
}

extension Binding where Value == ScratchState {
    init(isRevealed: Binding<Bool>) {
        // A key-path projection preserves the caller's transaction.
        self = isRevealed.scratchState
    }
}

private extension Bool {
    var scratchState: ScratchState {
        get { ScratchState(isRevealed: self) }
        set { self = newValue.isRevealed }
    }
}
