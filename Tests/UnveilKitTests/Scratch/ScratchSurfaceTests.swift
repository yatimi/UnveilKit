//
//  ScratchSurfaceTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 10.12.2026.
//

import CoreGraphics
import Testing
@testable import UnveilKit

@MainActor
struct ScratchSurfaceTests {
    @Test func resetClearsBothCoverageAndTheMask() throws {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        surface.update(from: .zero, to: CGPoint(x: 100, y: 100), radius: 10)
        #expect(surface.progress > 0)
        let scratched = try #require(surface.image)
        #expect(try scratched.alpha(x: 50, y: 50) == 0)

        surface.endStroke()
        surface.reset(to: 1)
        #expect(surface.progress == 0)
        #expect(surface.image == nil)
        let point = CGPoint(x: 10, y: 90)
        surface.update(from: point, to: point, radius: 5)
        let image = try #require(surface.image)
        #expect(image.width == 100)
        #expect(image.height == 100)
        #expect(try image.alpha(x: 50, y: 50) == 255)
    }

    @Test func maskAllocationRetriesWithoutJoiningMissedSamples() throws {
        var attempts = 0
        let surface = ScratchSurface { size, scale in
            attempts += 1
            return attempts == 1 ? nil : ScratchMask(size: size, displayScale: scale)
        }
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        #expect(attempts == 0)
        let start = CGPoint(x: 10, y: 10)
        surface.update(from: start, to: start, radius: 5)
        #expect(surface.image == nil)
        #expect(surface.progress == 0)

        surface.update(from: start, to: CGPoint(x: 90, y: 90), radius: 5)
        let image = try #require(surface.image)
        #expect(try image.alpha(x: 50, y: 50) == 255)
        #expect(try image.alpha(x: 90, y: 90) == 0)
        #expect(surface.progress > 0)
    }

    @Test func unchangedLayoutPreservesProgressButResizeStartsANewCycle() {
        let surface = ScratchSurface()
        let size = CGSize(width: 100, height: 100)
        surface.configure(size: size, displayScale: 1)
        surface.update(from: .zero, to: CGPoint(x: 100, y: 100), radius: 10)
        let progress = surface.progress
        surface.configure(size: size, displayScale: 1)
        #expect(surface.progress == progress)
        surface.configure(size: CGSize(width: 200, height: 100), displayScale: 1)
        #expect(surface.progress == 0)
        surface.update(from: .zero, to: .zero, radius: 10)
        surface.configure(size: CGSize(width: 200, height: 100), displayScale: 2)
        #expect(surface.progress == 0)
    }

    @Test func separateGesturesDoNotEraseTheSpaceBetweenThem() {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        let first = CGPoint(x: 10, y: 10)
        let second = CGPoint(x: 90, y: 90)
        surface.update(from: first, to: first, radius: 5)
        surface.endStroke()
        surface.update(from: second, to: second, radius: 5)
        let expected = 2 * Double.pi * 25 / 10_000
        #expect(abs(surface.progress - expected) < 0.002)
    }

    @Test func invalidFirstMovementDoesNotLeaveAHiddenMark() throws {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        let start = CGPoint(x: 10, y: 10)
        surface.update(from: start, to: CGPoint(x: CGFloat.nan, y: 10), radius: 5)
        #expect(surface.progress == 0)

        let next = CGPoint(x: 90, y: 90)
        surface.update(from: start, to: next, radius: 5)
        let expected = Double.pi * 25 / 10_000
        #expect(abs(surface.progress - expected) < 0.002)
        let image = try #require(surface.image)
        #expect(try image.alpha(x: 10, y: 10) == 255)
        #expect(try image.alpha(x: 50, y: 50) == 255)
    }

    @Test func invalidLayoutClearsStorageAndValidLayoutRecovers() {
        let surface = ScratchSurface()
        let size = CGSize(width: 100, height: 100)
        surface.configure(size: size, displayScale: 1)
        surface.update(from: .zero, to: CGPoint(x: 100, y: 100), radius: 10)
        surface.configure(size: .zero, displayScale: 1)
        #expect(surface.image == nil)
        #expect(surface.progress == 0)
        surface.update(from: .zero, to: CGPoint(x: 50, y: 50), radius: 10)
        #expect(surface.progress == 0)

        surface.configure(size: size, displayScale: 1)
        // The layout recovered before lift. Resume with the original 10-point brush.
        surface.update(from: .zero, to: CGPoint(x: 90, y: 90), radius: 5)
        #expect(abs(surface.progress - Double.pi * 100 / 10_000) < 0.002)
    }

    @Test(arguments: [false, true], [false, true])
    func interruptedStrokeKeepsItsRadiusWithoutBridgingTheGap(changeScale: Bool, interruptAgain: Bool) throws {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        surface.update(from: CGPoint(x: 10, y: 10), to: CGPoint(x: 20, y: 20), radius: 5)
        let previous = surface.progress
        if changeScale {
            surface.configure(size: CGSize(width: 100, height: 100), displayScale: 2)
        } else {
            surface.interruptStroke()
        }
        if interruptAgain { surface.interruptStroke() }
        let next = CGPoint(x: 90, y: 90)
        surface.update(from: CGPoint(x: 10, y: 10), to: next, radius: 20)
        let image = try #require(surface.image)
        #expect(try image.alpha(x: image.width / 2, y: image.height / 2) == 255)
        // A 20-point brush would also erase this pixel, 15 points left of the new mark.
        #expect(try image.alpha(x: image.width * 75 / 100, y: image.height * 90 / 100) == 255)
        let added = surface.progress - (changeScale ? 0 : previous)
        #expect(abs(added - Double.pi * 25 / 10_000) < 0.002)

        surface.endStroke()
        let before = surface.progress
        let center = CGPoint(x: 50, y: 50)
        surface.update(from: center, to: center, radius: 20)
        #expect(abs(surface.progress - before - Double.pi * 400 / 10_000) < 0.002)
    }
}
