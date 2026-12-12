//
//  ScratchStrokeTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import CoreGraphics
import Testing
@testable import UnveilKit

struct ScratchStrokeTests {
    @Test func turnsConnectAdjacentSamplesAndKeepTheInitialRadius() throws {
        var stroke = ScratchStroke.idle
        let corner = CGPoint(x: 100, y: 0)
        let first = stroke.update(from: .zero, to: corner, radius: 2)
        #expect(try #require(first).contains(CGPoint(x: 50, y: 0)))
        let next = stroke.update(from: .zero, to: CGPoint(x: 100, y: 100), radius: 20)
        let turn = try #require(next)
        #expect(turn.contains(CGPoint(x: 100, y: 50)))
        #expect(!turn.contains(CGPoint(x: 110, y: 50)))
        #expect(!turn.contains(CGPoint(x: 50, y: 50)))
    }

    @Test func invalidSampleDoesNotBridgeAcrossTheGap() throws {
        var stroke = ScratchStroke.idle
        _ = stroke.update(from: .zero, to: CGPoint(x: 10, y: 0), radius: 5)
        let invalid = stroke.update(from: .zero, to: CGPoint(x: CGFloat.nan, y: 0), radius: 5)
        #expect(invalid == nil)
        let resumed = stroke.update(from: .zero, to: CGPoint(x: 100, y: 0), radius: 20)
        let segment = try #require(resumed)
        #expect(segment.radius == 5)
        #expect(segment.contains(CGPoint(x: 100, y: 0)))
        #expect(!segment.contains(CGPoint(x: 50, y: 0)))
    }
}
