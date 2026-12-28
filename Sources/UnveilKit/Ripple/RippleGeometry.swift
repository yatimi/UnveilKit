//
//  RippleGeometry.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct RippleGeometry {
    let size: CGSize
    let origin: UnitPoint
    let center: CGPoint
    let radius: CGFloat
    let bandWidth: CGFloat
    let pixelLength: CGFloat

    init?(size: CGSize, origin: UnitPoint, displayScale: CGFloat) {
        guard Self.isValid(size) else { return nil }
        self.size = size
        self.origin = origin
        let x = origin.x * size.width
        let y = origin.y * size.height
        center = CGPoint(x: x, y: y)
        // The farthest corner is farthest on both axes. Extend by one pixel for antialiasing.
        let dx = max(x, size.width - x)
        let dy = max(y, size.height - y)
        pixelLength = displayScale.isFinite && displayScale > 0 ? 1 / displayScale : 1
        radius = hypot(dx, dy) + pixelLength
        bandWidth = min(36, min(size.width, size.height) * 0.18)
    }

    static func tap(at point: CGPoint, in size: CGSize) -> UnitPoint? {
        guard isValid(size), point.x.isFinite, point.y.isFinite else { return nil }
        return UnitPoint(
            x: min(1, max(0, point.x / size.width)),
            y: min(1, max(0, point.y / size.height))
        )
    }

    private static func isValid(_ size: CGSize) -> Bool {
        size.width.isFinite && size.height.isFinite && size.width > 0 && size.height > 0
    }
}
