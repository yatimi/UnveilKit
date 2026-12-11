//
//  ScratchMask.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import CoreGraphics

/// Incremental raster storage; memory does not grow with the number of touch samples.
/// The longest edge is capped at 1,024 pixels (4 MiB per RGBA image).
final class ScratchMask {
    private let context: CGContext

    init?(size: CGSize, displayScale: CGFloat) {
        guard size.width.isFinite, size.height.isFinite,
              size.width > 0, size.height > 0,
              displayScale.isFinite, displayScale > 0 else { return nil }
        let scale = min(displayScale, 1024 / max(size.width, size.height))
        let width = max(1, Int(ceil(min(1024, size.width * scale))))
        let height = max(1, Int(ceil(min(1024, size.height * scale))))
        guard let context = CGContext(
            data: nil, width: width, height: height,
            bitsPerComponent: 8, bytesPerRow: width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
        ) else { return nil }
        // Match SwiftUI’s top-left origin before converting points to pixels.
        context.translateBy(x: 0, y: CGFloat(height))
        context.scaleBy(x: 1, y: -1)
        context.scaleBy(x: CGFloat(width) / size.width, y: CGFloat(height) / size.height)
        context.setBlendMode(.clear)
        context.setLineCap(.round)
        self.context = context
        reset()
    }

    func reset() {
        context.saveGState()
        context.setBlendMode(.copy)
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(context.boundingBoxOfClipPath)
        context.restoreGState()
    }

    func erase(_ segment: ScratchSegment) {
        if segment.start == segment.end {
            context.fillEllipse(in: segment.bounds)
        } else {
            context.setLineWidth(segment.radius * 2)
            context.move(to: segment.start)
            context.addLine(to: segment.end)
            context.strokePath()
        }
    }

    func snapshot() -> CGImage? {
        context.makeImage()
    }
}
