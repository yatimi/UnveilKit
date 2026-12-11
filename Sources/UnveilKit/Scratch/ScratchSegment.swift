//
//  ScratchSegment.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import CoreGraphics

/// The swept area of a circular, hard-edged brush in local view points.
/// A stationary segment represents a single brush impression.
struct ScratchSegment: Sendable {
    let start: CGPoint
    let end: CGPoint
    let radius: CGFloat
    let bounds: CGRect

    private let delta: CGVector
    private let lengthSquared: CGFloat
    private let radiusSquared: CGFloat

    /// Rejects nonfinite inputs and geometry outside the representable arithmetic range.
    init?(from start: CGPoint, to end: CGPoint, radius: CGFloat) {
        guard start.x.isFinite, start.y.isFinite,
              end.x.isFinite, end.y.isFinite,
              radius.isFinite, radius > 0 else { return nil }

        let dx = end.x - start.x
        let dy = end.y - start.y
        let lengthSquared = dx * dx + dy * dy
        let radiusSquared = radius * radius
        let minX = min(start.x, end.x) - radius
        let minY = min(start.y, end.y) - radius
        let maxX = max(start.x, end.x) + radius
        let maxY = max(start.y, end.y) + radius
        let width = maxX - minX
        let height = maxY - minY
        guard lengthSquared.isFinite, radiusSquared.isFinite, radiusSquared > 0,
              minX.isFinite, minY.isFinite, maxX.isFinite, maxY.isFinite,
              width.isFinite, height.isFinite else { return nil }

        self.start = start
        self.end = end
        self.radius = radius
        self.bounds = CGRect(x: minX, y: minY, width: width, height: height)
        self.delta = CGVector(dx: dx, dy: dy)
        self.lengthSquared = lengthSquared
        self.radiusSquared = radiusSquared
    }

    func contains(_ point: CGPoint) -> Bool {
        guard point.x.isFinite, point.y.isFinite else { return false }
        let offsetX = point.x - start.x
        let offsetY = point.y - start.y
        let projection = lengthSquared > 0
            ? (offsetX * delta.dx + offsetY * delta.dy) / lengthSquared
            : 0
        let fraction = min(max(projection, 0), 1)
        let dx = point.x - (start.x + fraction * delta.dx)
        let dy = point.y - (start.y + fraction * delta.dy)
        return dx * dx + dy * dy <= radiusSquared
    }
}
