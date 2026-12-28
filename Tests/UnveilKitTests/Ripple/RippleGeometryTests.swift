//
//  RippleGeometryTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

struct RippleGeometryTests {
    @Test(arguments: [
        CGSize(width: 320, height: 180), CGSize(width: 180, height: 320),
        CGSize(width: 393.5, height: 174.25), CGSize(width: 4, height: 600)
    ])
    func radiusReachesEveryCornerWithOnePixelOfBleed(size: CGSize) throws {
        for x in [CGFloat(0), 0.1, 0.5, 0.75, 1] {
            for y in [CGFloat(0), 0.25, 0.5, 0.9, 1] {
                let origin = UnitPoint(x: x, y: y)
                let geometry = try #require(RippleGeometry(size: size, origin: origin, displayScale: 3))
                let center = CGPoint(x: x * size.width, y: y * size.height)
                #expect(geometry.center == center)
                var farthest: CGFloat = 0
                for a in [0, size.width] {
                    for b in [0, size.height] {
                        farthest = max(farthest, hypot(a - center.x, b - center.y))
                    }
                }
                #expect(abs(geometry.radius - farthest - 1.0 / 3) < 0.0001)
            }
        }
    }

    @Test func tapTracksTheSameRelativePointAfterResizing() throws {
        let tap = try #require(RippleGeometry.tap(
            at: CGPoint(x: 80, y: 135), in: CGSize(width: 320, height: 180)
        ))
        let geometry = try #require(RippleGeometry(
            size: CGSize(width: 180, height: 320), origin: tap, displayScale: 2
        ))
        #expect(geometry.center == CGPoint(x: 45, y: 240))
        #expect(RippleOrigin.touch.resolve(tap: tap, layoutDirection: .rightToLeft) == tap)
        #expect(RippleOrigin.touch.resolve(tap: nil, layoutDirection: .leftToRight) == .center)
    }

    @Test func fixedOriginsRespectLayoutDirectionAndIgnoreTheTap() {
        let start = RippleOrigin.fixed(.topLeading)
        #expect(start.resolve(tap: .bottom, layoutDirection: .leftToRight) == .topLeading)
        #expect(start.resolve(tap: .bottom, layoutDirection: .rightToLeft) == .topTrailing)
        let outside = RippleOrigin.fixed(UnitPoint(x: 2, y: -1))
        #expect(outside.resolve(tap: nil, layoutDirection: .leftToRight) == .topTrailing)
        let invalid = RippleOrigin.fixed(UnitPoint(x: .infinity, y: 0))
        #expect(invalid.resolve(tap: nil, layoutDirection: .leftToRight) == .center)
    }

    @Test func invalidSizesAndTapCoordinatesAreSafe() {
        for size in [CGSize.zero, CGSize(width: -1, height: 2), CGSize(width: 10, height: CGFloat.nan)] {
            #expect(RippleGeometry(size: size, origin: .center, displayScale: 2) == nil)
            #expect(RippleGeometry.tap(at: .zero, in: size) == nil)
        }
        let size = CGSize(width: 80, height: 40)
        #expect(RippleGeometry.tap(at: CGPoint(x: -1, y: 48), in: size) == .bottomLeading)
        #expect(RippleGeometry.tap(at: CGPoint(x: CGFloat.nan, y: 10), in: size) == nil)
    }

    @Test(arguments: [CGFloat.zero, -1, .nan, .infinity])
    func invalidDisplayScalesUseOnePointOfBleed(_ scale: CGFloat) throws {
        let geometry = try #require(RippleGeometry(
            size: CGSize(width: 3, height: 4), origin: .topLeading, displayScale: scale
        ))
        #expect(geometry.radius == 6)
    }
}
