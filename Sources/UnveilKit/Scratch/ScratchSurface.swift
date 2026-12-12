//
//  ScratchSurface.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import CoreGraphics
import Observation

@MainActor
@Observable
final class ScratchSurface {
    private(set) var image: CGImage?
    private(set) var progress: Double = 0

    @ObservationIgnored private var mask: ScratchMask?
    @ObservationIgnored private var coverage: ScratchCoverage?
    @ObservationIgnored private var stroke = ScratchStroke.idle
    @ObservationIgnored private var size = CGSize.zero
    @ObservationIgnored private var displayScale: CGFloat = 0

    func configure(size: CGSize, displayScale: CGFloat) {
        guard self.size != size || self.displayScale != displayScale else { return }
        self.size = size
        self.displayScale = displayScale
        stroke.interrupt()
        mask = ScratchMask(size: size, displayScale: displayScale)
        coverage = ScratchCoverage(size: size)
        image = mask?.snapshot()
        progress = 0
    }

    func reset() {
        stroke.interrupt()
        mask?.reset()
        coverage?.reset()
        image = mask?.snapshot()
        progress = 0
    }

    func update(from start: CGPoint, to point: CGPoint, radius: CGFloat) {
        guard let mask, coverage != nil,
              let segment = stroke.update(from: start, to: point, radius: radius) else { return }
        guard segment.bounds.intersects(CGRect(origin: .zero, size: size)) else { return }
        mask.erase(segment)
        coverage?.apply(segment)
        image = mask.snapshot()
        progress = coverage?.progress ?? 0
    }

    func endStroke() {
        stroke = .idle
    }
}
