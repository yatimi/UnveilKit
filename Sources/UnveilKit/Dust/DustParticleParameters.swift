//
//  DustParticleParameters.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 27.12.2026.
//

import CoreGraphics

/// Bounded emitter values for a particular kind of surface.
struct DustParticleParameters: Equatable {
    private let areaPerParticle: CGFloat
    let scale: CGFloat
    let scaleRange: CGFloat
    let velocityRange: CGFloat

    init(_ configuration: DustParticleConfiguration, isText: Bool) {
        func multiplier(_ value: Double, in range: ClosedRange<Double>) -> CGFloat {
            guard value.isFinite else { return 1 }
            return CGFloat(min(range.upperBound, max(range.lowerBound, value)))
        }

        // Text masks discard particles in whitespace and between glyphs.
        areaPerParticle = (isText ? 4 : 35) / multiplier(configuration.density, in: 0.25...2)
        let size = multiplier(configuration.sizeScale, in: 0.5...2)
        scale = (isText ? 0.25 : 0.175) * size
        scaleRange = 0.075 * size * multiplier(configuration.sizeVariation, in: 0...2)
        velocityRange = 3.5 * multiplier(configuration.driftSpeed, in: 0...3)
    }

    func birthRate(for size: CGSize) -> Float {
        guard size.width.isFinite, size.height.isFinite, size.width > 0, size.height > 0 else { return 0 }
        return Float(min(2400, size.width * size.height / areaPerParticle))
    }
}
