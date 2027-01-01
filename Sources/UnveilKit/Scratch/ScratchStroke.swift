//
//  ScratchStroke.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import CoreGraphics

/// Keep the radius fixed for the whole gesture. After a missing sample,
/// resume at the next valid point instead of drawing back to the gesture origin.
enum ScratchStroke {
    case idle
    case drawing(previous: CGPoint, radius: CGFloat)
    case interrupted(radius: CGFloat?)
    case cancelled

    mutating func interrupt(untilEnd: Bool = false) {
        switch self {
        case let .drawing(_, radius):
            self = untilEnd ? .cancelled : .interrupted(radius: radius)
        case .interrupted where untilEnd:
            self = .cancelled
        case .idle, .interrupted, .cancelled:
            break
        }
    }

    mutating func update(from start: CGPoint, to point: CGPoint, radius: CGFloat) -> ScratchSegment? {
        let origin: CGPoint
        let fixedRadius: CGFloat?
        switch self {
        case .cancelled:
            return nil
        case .idle:
            origin = start
            fixedRadius = nil
        case let .drawing(previous, initialRadius):
            origin = previous
            fixedRadius = initialRadius
        case let .interrupted(initialRadius):
            origin = point
            fixedRadius = initialRadius
        }

        guard let segment = ScratchSegment(from: origin, to: point, radius: fixedRadius ?? radius) else {
            // Missing samples break the path, but keep the active gesture's brush.
            self = .interrupted(radius: fixedRadius)
            return nil
        }
        self = .drawing(previous: point, radius: segment.radius)
        return segment
    }
}
