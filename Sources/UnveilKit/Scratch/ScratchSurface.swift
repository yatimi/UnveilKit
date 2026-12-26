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
    private(set) var generation: UInt = 0

    // SwiftUI builds the new content before onChange clears the previous marks.
    func image(for generation: UInt) -> CGImage? {
        self.generation == generation ? image : nil
    }

    // A render can consume several samples. Both text and cover share one snapshot.
    var image: CGImage? {
        access(keyPath: \.image)
        return mask?.snapshot()
    }

    private(set) var progress: Double = 0

    @ObservationIgnored private var mask: ScratchMask?
    @ObservationIgnored private var coverage: ScratchCoverage?
    @ObservationIgnored private var stroke = ScratchStroke.idle
    @ObservationIgnored private var size = CGSize.zero
    @ObservationIgnored private var displayScale: CGFloat = 0

    private let makeMask: (CGSize, CGFloat) -> ScratchMask?

    init(makeMask: @escaping (CGSize, CGFloat) -> ScratchMask? = ScratchMask.init) {
        self.makeMask = makeMask
    }

    func configure(size: CGSize, displayScale: CGFloat) {
        guard self.size != size || self.displayScale != displayScale else { return }
        self.size = size
        self.displayScale = displayScale
        stroke.interrupt()
        clearMarks()
    }

    func reset(to generation: UInt) {
        self.generation = generation
        stroke.interrupt(untilEnd: true)
        clearMarks()
    }

    private func clearMarks() {
        guard mask != nil else { return }
        withMutation(keyPath: \.image) { mask = nil }
        coverage = nil
        progress = 0
    }

    func update(from start: CGPoint, to point: CGPoint, radius: CGFloat) {
        guard let segment = stroke.update(from: start, to: point, radius: radius),
              segment.bounds.intersects(CGRect(origin: .zero, size: size)) else { return }

        if mask == nil {
            guard let mask = makeMask(size, displayScale), let coverage = ScratchCoverage(size: size) else {
                stroke.interrupt()
                return
            }
            self.mask = mask
            self.coverage = coverage
        }

        withMutation(keyPath: \.image) { mask?.erase(segment) }
        coverage?.apply(segment)
        progress = coverage?.progress ?? 0
    }

    func interruptStroke() {
        stroke.interrupt()
    }

    func endStroke() {
        stroke = .idle
    }
}
