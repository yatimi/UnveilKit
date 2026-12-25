//
//  ScratchCoverageTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import CoreGraphics
import Testing
@testable import UnveilKit

struct ScratchCoverageTests {
    @Test func overlappingStrokesCountOnlyTheirUnion() throws {
        var coverage = try #require(ScratchCoverage(size: CGSize(width: 100, height: 100), columns: 100, rows: 100))
        let first = try #require(ScratchSegment(from: CGPoint(x: -10, y: 40), to: CGPoint(x: 110, y: 40), radius: 10))
        let second = try #require(ScratchSegment(from: CGPoint(x: -10, y: 50), to: CGPoint(x: 110, y: 50), radius: 10))
        coverage.apply(first)
        #expect(abs(coverage.progress - 0.2) < 0.000001)
        coverage.apply(first)
        #expect(abs(coverage.progress - 0.2) < 0.000001)
        coverage.apply(second)
        #expect(abs(coverage.progress - 0.3) < 0.000001)
    }

    @Test func sparseAndDenseSamplesProduceTheSameStraightStroke() throws {
        var sparse = try #require(ScratchCoverage(size: CGSize(width: 200, height: 100)))
        var dense = sparse
        sparse.apply(try #require(ScratchSegment(from: CGPoint(x: 10, y: 50), to: CGPoint(x: 190, y: 50), radius: 8)))
        for x in stride(from: 15, through: 190, by: 5) {
            dense.apply(try #require(ScratchSegment(
                from: CGPoint(x: x - 5, y: 50), to: CGPoint(x: x, y: 50), radius: 8
            )))
        }
        #expect(sparse.progress == dense.progress)
    }

    @Test func circleAreaMatchesAnalyticAreaWithinSamplingTolerance() throws {
        var coverage = try #require(ScratchCoverage(size: CGSize(width: 200, height: 100), columns: 400, rows: 200))
        coverage.apply(try #require(ScratchSegment(from: CGPoint(x: 100, y: 50), to: CGPoint(x: 100, y: 50), radius: 20)))
        let expected = Double.pi * 20 * 20 / (200 * 100)
        #expect(abs(coverage.progress - expected) < 0.001)
    }

    @Test func clipsAtSurfaceEdgesWithoutClampingTheStrokeCenter() throws {
        var coverage = try #require(ScratchCoverage(size: CGSize(width: 100, height: 100), columns: 400, rows: 400))
        coverage.apply(try #require(ScratchSegment(from: .zero, to: .zero, radius: 20)))
        let quarterCircle = Double.pi * 20 * 20 / 4 / 10_000
        #expect(abs(coverage.progress - quarterCircle) < 0.001)
        let before = coverage.progress
        coverage.apply(try #require(ScratchSegment(from: CGPoint(x: -20, y: 50), to: CGPoint(x: -10, y: 50), radius: 5)))
        #expect(coverage.progress == before)
    }

    @Test func fullCoverageAndResetRemainBoundedAcrossCycles() throws {
        var coverage = try #require(ScratchCoverage(size: CGSize(width: 100, height: 50)))
        // The unbounded cell indices would overflow Int before clipping.
        let segment = try #require(ScratchSegment(from: .zero, to: .zero, radius: 1e21))
        for _ in 0..<20 {
            #expect(coverage.progress == 0)
            coverage.apply(segment)
            coverage.apply(segment)
            #expect(coverage.progress == 1)
            coverage.reset()
        }
        #expect(coverage.progress == 0)
    }

    @Test(arguments: [2, 4])
    func thinParallelStrokesTrackAreaRegardlessOfGridAlignment(offset: Int) throws {
        var coverage = try #require(ScratchCoverage(size: CGSize(width: 1024, height: 1024)))
        for y in stride(from: offset, to: 1024, by: 8) {
            let line = try #require(ScratchSegment(from: CGPoint(x: 0, y: y), to: CGPoint(x: 1024, y: y), radius: 1))
            coverage.apply(line)
        }
        // Two points erased per eight-point strip, between or through the old cell centers.
        #expect(abs(coverage.progress - 0.25) < 0.01)
    }

    @Test func sampleResolutionIsAnExplicitApproximation() throws {
        var coverage = try #require(ScratchCoverage(size: CGSize(width: 100, height: 100), columns: 1, rows: 1))
        coverage.apply(try #require(ScratchSegment(from: CGPoint(x: 10, y: 10), to: CGPoint(x: 10, y: 10), radius: 1)))
        #expect(coverage.progress == 0)
    }

    @Test(arguments: [CGFloat.zero, .leastNonzeroMagnitude, -1, .nan, .infinity])
    func rejectsDimensionsThatCannotFormValidCells(_ value: CGFloat) {
        #expect(ScratchCoverage(size: CGSize(width: value, height: 100)) == nil)
        #expect(ScratchCoverage(size: CGSize(width: 100, height: value)) == nil)
    }

    @Test(arguments: [0, -1, 1025, Int.max])
    func rejectsInvalidResolution(_ value: Int) {
        #expect(ScratchCoverage(size: CGSize(width: 100, height: 100), columns: value) == nil)
        #expect(ScratchCoverage(size: CGSize(width: 100, height: 100), rows: value) == nil)
    }
}
