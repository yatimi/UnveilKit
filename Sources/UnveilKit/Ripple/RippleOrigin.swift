//
//  RippleOrigin.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

/// Where a ripple starts within its cover.
public enum RippleOrigin: Equatable, Sendable {
    /// Start at the tap, or at the center for programmatic and accessibility actions.
    case touch

    /// Start at a relative position, respecting the layout direction.
    /// Coordinates are clamped to 0...1. Nonfinite points use the center.
    case fixed(UnitPoint)

    // Resolve to physical coordinates once. Taps are already local to the cover.
    func resolve(tap: UnitPoint?, layoutDirection: LayoutDirection) -> UnitPoint {
        switch self {
        case .touch:
            return tap ?? .center
        case .fixed(let point):
            guard point.x.isFinite, point.y.isFinite else { return .center }
            let x = min(1, max(0, point.x))
            return UnitPoint(
                x: layoutDirection == .rightToLeft ? 1 - x : x,
                y: min(1, max(0, point.y))
            )
        }
    }
}
