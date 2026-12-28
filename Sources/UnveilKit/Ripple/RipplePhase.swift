//
//  RipplePhase.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

/// A run keeps its starting point and style even if the caller changes settings mid-reveal.
enum RipplePhase: Equatable {
    case covered
    case opening(id: UUID, style: RippleStyle, origin: UnitPoint)
    case revealed

    init(isRevealed: Bool) {
        self = isRevealed ? .revealed : .covered
    }

    mutating func finish(_ id: UUID) {
        // An interrupted animation can finish after a reset or another reveal.
        guard case .opening(let current, _, _) = self, current == id else { return }
        self = .revealed
    }
}
