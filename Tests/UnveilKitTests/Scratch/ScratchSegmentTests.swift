//
//  ScratchSegmentTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import CoreGraphics
import Testing
@testable import UnveilKit

struct ScratchSegmentTests {
    @Test func roundCapsAndEdges() throws {
        let segment = try #require(ScratchSegment(
            from: CGPoint(x: 10, y: 20), to: CGPoint(x: 90, y: 20), radius: 5
        ))
        for point in [CGPoint(x: 5, y: 20), CGPoint(x: 95, y: 20), CGPoint(x: 50, y: 25)] {
            #expect(segment.contains(point))
        }
        #expect(segment.contains(CGPoint(x: 5, y: 25)) == false)
        #expect(segment.contains(CGPoint(x: 50, y: 25.01)) == false)
        #expect(segment.bounds == CGRect(x: 5, y: 15, width: 90, height: 10))
    }

    @Test func diagonalAndReversedSegmentsHaveTheSameArea() throws {
        let start = CGPoint(x: 10, y: 10)
        let end = CGPoint(x: 90, y: 90)
        let forward = try #require(ScratchSegment(from: start, to: end, radius: 3))
        let reverse = try #require(ScratchSegment(from: end, to: start, radius: 3))
        #expect(forward.contains(CGPoint(x: 50, y: 50)))
        #expect(forward.contains(CGPoint(x: 50, y: 60)) == false)
        for x in stride(from: 0, through: 100, by: 5) {
            for y in stride(from: 0, through: 100, by: 5) {
                let point = CGPoint(x: x, y: y)
                #expect(forward.contains(point) == reverse.contains(point))
            }
        }
    }

    @Test func stationarySampleIsACircle() throws {
        let segment = try #require(ScratchSegment(from: .zero, to: .zero, radius: 5))
        #expect(segment.contains(CGPoint(x: 3, y: 4)))
        #expect(segment.contains(CGPoint(x: 4, y: 4)) == false)
    }

    @Test(arguments: [CGFloat.zero, -1, .nan, .infinity, .greatestFiniteMagnitude])
    func rejectsInvalidRadius(_ radius: CGFloat) {
        #expect(ScratchSegment(from: .zero, to: .zero, radius: radius) == nil)
    }

    @Test(arguments: [CGFloat.nan, .infinity, -.infinity, .greatestFiniteMagnitude])
    func rejectsUnrepresentableCoordinates(_ value: CGFloat) {
        #expect(ScratchSegment(from: .zero, to: CGPoint(x: value, y: 0), radius: 5) == nil)
    }
}
