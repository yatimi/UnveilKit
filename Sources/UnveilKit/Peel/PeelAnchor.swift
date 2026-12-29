//
//  PeelAnchor.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import CoreGraphics

/// The physical edge or corner that lifts when the user drags inward.
/// Corners follow the pull direction. Edges lift as a straight strip.
public enum PeelAnchor: CaseIterable, Sendable {
    /// The nearest corner at touch-down, with an initial lift at the bottom right.
    case automatic
    /// Lift the top left corner.
    case topLeft
    /// Lift the top right corner.
    case topRight
    /// Lift the bottom left corner.
    case bottomLeft
    /// Lift the bottom right corner.
    case bottomRight
    /// Lift the left edge.
    case left
    /// Lift the right edge.
    case right
    /// Lift the top edge.
    case top
    /// Lift the bottom edge.
    case bottom

    func resolved(at start: CGPoint, in size: CGSize) -> Self {
        guard self == .automatic else { return self }
        let left = start.x < size.width / 2
        if start.y < size.height / 2 { return left ? .topLeft : .topRight }
        return left ? .bottomLeft : .bottomRight
    }

    private var inward: CGVector {
        switch self {
        case .topLeft: CGVector(dx: 1, dy: 1)
        case .topRight: CGVector(dx: -1, dy: 1)
        case .bottomLeft: CGVector(dx: 1, dy: -1)
        case .automatic, .bottomRight: CGVector(dx: -1, dy: -1)
        case .left: CGVector(dx: 1, dy: 0)
        case .right: CGVector(dx: -1, dy: 0)
        case .top: CGVector(dx: 0, dy: 1)
        case .bottom: CGVector(dx: 0, dy: -1)
        }
    }

    private func inwardTravel(_ translation: CGSize) -> (x: CGFloat, y: CGFloat) {
        let v = inward
        return (max(0, v.dx * translation.width), max(0, v.dy * translation.height))
    }

    // Corners allow a free inward pull. An edge always lifts as a straight strip.
    func pull(
        in size: CGSize, translation: CGSize = .zero, restingLift: Double = 1
    ) -> (direction: CGSize, displacement: CGSize) {
        let v = inward
        let lift = min(size.width, size.height) * (v.dx * v.dy == 0 ? 0.095 : 0.19)
        let fraction = restingLift.isFinite ? min(1, max(0, restingLift)) : 1
        let (x, y) = inwardTravel(translation)
        func vector(_ offset: CGFloat) -> CGSize {
            CGSize(width: v.dx * (offset + x), height: v.dy * (offset + y))
        }

        // Keep the original direction as a drag settles, even when the lift reaches zero.
        let direction = vector(lift)
        return (direction, fraction == 1 ? direction : vector(lift * fraction))
    }

    func shouldRelease(_ translation: CGSize, in size: CGSize, threshold: Double) -> Bool {
        guard size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0,
              translation.width.isFinite, translation.height.isFinite else { return false }
        let (x, y) = inwardTravel(translation)
        let span = size.width * x + size.height * y
        let fraction = threshold.isFinite && threshold > 0 && threshold <= 1 ? threshold : 0.38
        // Project both the drag and the rectangle onto the pull direction.
        guard span > 0 else { return false }
        let progress = (x * x + y * y) / span
        // The products and division can round an exact hit a few ULPs below the threshold.
        return progress > 0 && progress >= fraction - 4 * fraction.ulp
    }
}
