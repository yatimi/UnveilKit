//
//  ScratchMaskTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 10.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

struct ScratchMaskTests {
    @Test func erasesAtTheTouchLocationAndKeepsEarlierSnapshotsUnchanged() throws {
        let mask = try #require(ScratchMask(size: CGSize(width: 100, height: 100), displayScale: 1))
        let before = try #require(mask.snapshot())
        #expect(mask.snapshot() === before)
        let segment = try #require(ScratchSegment(
            from: CGPoint(x: 10, y: 20), to: CGPoint(x: 80, y: 20), radius: 5
        ))
        mask.erase(segment)
        let after = try #require(mask.snapshot())
        #expect(try before.alpha(x: 40, y: 20) == 255)
        #expect(try after.alpha(x: 40, y: 20) == 0)
        #expect(try after.alpha(x: 40, y: 80) == 255)
        #expect(try after.alpha(x: 40, y: 28) == 255)
    }

    @MainActor
    @Test func aStationaryTouchErasesARoundImpression() throws {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        let point = CGPoint(x: 50, y: 50)
        surface.update(from: point, to: point, radius: 10)
        var state = ScratchState()
        func render() throws -> CGImage {
            let renderer = ImageRenderer(content:
                Color.red.frame(width: 100, height: 100).mask {
                    ScratchMaskView(surface: surface, state: state, animation: nil)
                }
            )
            return try #require(renderer.cgImage)
        }
        let image = try render()
        #expect(try image.alpha(x: 50, y: 50) == 0)
        #expect(try image.alpha(x: 58, y: 58) == 255)

        state.reset()
        #expect(try render().alpha(x: 50, y: 50) == 255)
    }

    @Test func storageIsBoundedAndRespectsAspectRatio() throws {
        let mask = try #require(ScratchMask(size: CGSize(width: 4_000, height: 2_000), displayScale: 3))
        let image = try #require(mask.snapshot())
        #expect(image.width == 1024)
        #expect(image.height == 512)
        #expect(image.bytesPerRow * image.height <= 1024 * 1024)
    }

    @Test(arguments: [CGFloat.zero, -1, .nan, .infinity])
    func rejectsInvalidConfiguration(_ value: CGFloat) {
        #expect(ScratchMask(size: CGSize(width: value, height: 100), displayScale: 2) == nil)
        #expect(ScratchMask(size: CGSize(width: 100, height: 100), displayScale: value) == nil)
    }
}
