//
//  PeelTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

struct PeelTests {
    private let size = CGSize(width: 300, height: 200)

    @Test func automaticUsesTheTouchDownQuadrant() {
        for (x, y, expected) in [(0, 0, PeelAnchor.topLeft), (260, 20, .topRight),
                                 (20, 150, .bottomLeft), (150, 100, .bottomRight)] {
            let start = CGPoint(x: x, y: y)
            #expect(PeelAnchor.automatic.resolved(at: start, in: size) == expected)
            #expect(PeelAnchor.right.resolved(at: start, in: size) == .right)
        }
    }

    @Test(arguments: PeelAnchor.allCases)
    func releaseUsesOnlyInwardTravel(_ anchor: PeelAnchor) {
        let lift = anchor.pull(in: size).displacement
        func travel(_ fraction: CGFloat) -> CGSize {
            CGSize(
                width: lift.width == 0 ? 0 : copysign(size.width, lift.width) * fraction,
                height: lift.height == 0 ? 0 : copysign(size.height, lift.height) * fraction
            )
        }
        #expect(anchor.pull(in: size, translation: travel(-1)).displacement == lift)
        #expect(!anchor.shouldRelease(travel(-1), in: size, threshold: 0.5))
        #expect(!anchor.shouldRelease(travel(0.49), in: size, threshold: 0.5))
        #expect(anchor.shouldRelease(travel(0.5), in: size, threshold: 0.5))
        #expect(!anchor.shouldRelease(travel(0.9), in: size, threshold: 1))
        #expect(anchor.shouldRelease(travel(1), in: size, threshold: 1))
    }

    @Test(arguments: [(CGFloat(300), CGFloat(165), 0.55), (360.0, 136.8, 0.38)])
    func decimalThresholdIncludesExactInwardDistance(width: CGFloat, distance: CGFloat, threshold: Double) {
        let size = CGSize(width: width, height: 200)
        let anchor = PeelAnchor.left
        #expect(!anchor.shouldRelease(CGSize(width: distance - 0.001, height: 0), in: size, threshold: threshold))
        #expect(anchor.shouldRelease(CGSize(width: distance, height: 0), in: size, threshold: threshold))
    }

    @Test func edgeIgnoresSidewaysMovement() {
        let drag = CGSize(width: 800, height: -30)
        let anchor = PeelAnchor.bottom
        #expect(anchor.pull(in: size, translation: drag).displacement.width == 0)
        #expect(!anchor.shouldRelease(drag, in: size, threshold: 0.38))
    }

    @Test func cornerAndEdgeLiftScaleWithTheShortSide() {
        let corner = PeelAnchor.bottomRight
        let lift = corner.pull(in: size).displacement
        #expect(lift == CGSize(width: -38, height: -38))
        #expect(corner.pull(in: CGSize(width: 200, height: 300)).displacement == lift)
        #expect(PeelAnchor.left.pull(in: size).displacement == CGSize(width: 19, height: 0))
        let drag = CGSize(width: -20, height: 10)
        #expect(corner.pull(in: size, translation: drag).displacement == CGSize(width: -58, height: -38))
    }

    @Test(arguments: PeelAnchor.allCases)
    func restingLiftOnlyScalesTheInitialDisplacement(_ anchor: PeelAnchor) {
        let original = anchor.pull(in: size)
        let flat = anchor.pull(in: size, restingLift: 0)
        let half = anchor.pull(in: size, restingLift: 0.5)
        #expect(original.direction == original.displacement)
        #expect(original.direction != .zero)
        #expect(flat.direction == original.direction)
        #expect(flat.displacement == .zero)
        #expect(half.direction == original.direction)
        #expect(half.displacement.width == original.displacement.width / 2)
        #expect(half.displacement.height == original.displacement.height / 2)
    }

    @Test func flatCornerKeepsItsDirectionAsADragSettles() {
        let anchor = PeelAnchor.topLeft
        for distance in [CGFloat(24), 1, 0.04, 0.03, 0] {
            let drag = CGSize(width: distance, height: -20)
            let pull = anchor.pull(in: size, translation: drag, restingLift: 0)
            #expect(pull.displacement == CGSize(width: distance, height: 0))
            #expect(pull.direction == CGSize(width: 38 + distance, height: 38))
        }
    }

    @Test func restingLiftIsBoundedAndUsesTheOriginalLiftForNonfiniteValues() {
        let anchor = PeelAnchor.left
        #expect(anchor.pull(in: size, restingLift: -1).displacement == .zero)
        for amount in [Double.nan, .infinity, -.infinity, 2] {
            #expect(anchor.pull(in: size, restingLift: amount).displacement == anchor.pull(in: size).displacement)
        }
    }

    @Test func interruptedDragCannotResumeFromItsOldOrigin() {
        var drag = PeelDrag()
        let delta = CGSize(width: 50, height: 80)
        drag.update(delta)
        #expect(drag.translation == delta)
        drag.interrupt()
        drag.update(delta)
        #expect(drag.interrupted)
        #expect(drag.translation == .zero)
    }

    @MainActor
    @Test func restingPositionIsFiniteAndClamped() {
        for (input, expected) in [(Double.nan, 0.0), (.infinity, 0), (-1, 0), (0.25, 0.25), (2, 1)] {
            let card = PeelRevealView(position: .constant(input)) { Text("Code") }
            #expect(card.progress == expected)
        }
    }

    @Test func radiusRespectsTheSelectedStyle() {
        #expect(PeelStyle.curl().radius == 16)
        #expect(PeelStyle.curl(radius: 0).radius == 0)
        #expect(PeelStyle.curl(radius: 24).radius == 24)
        #expect(PeelStyle.fold.radius == 0)
        #expect(PeelStyle.curl(radius: .infinity).radius == 16)
        #expect(PeelStyle.curl(radius: -1).radius == 16)
    }

    @Test func invalidThresholdUsesTheDefaultOnValidSurfaces() {
        let drag = CGSize(width: 114, height: 0)
        let short = CGSize(width: 113, height: 0)
        for threshold in [0, -1, 1.01, Double.nan, .infinity] {
            #expect(!PeelAnchor.left.shouldRelease(short, in: size, threshold: threshold))
            #expect(PeelAnchor.left.shouldRelease(drag, in: size, threshold: threshold))
            #expect(!PeelAnchor.left.shouldRelease(.zero, in: size, threshold: threshold))
        }
        let flat = CGSize(width: 300, height: 0)
        let narrow = CGSize(width: 0, height: 200)
        #expect(!PeelAnchor.left.shouldRelease(drag, in: flat, threshold: 0.25))
        #expect(!PeelAnchor.top.shouldRelease(CGSize(width: 0, height: 100), in: narrow, threshold: 0.25))
    }
}
