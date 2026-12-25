//
//  ScratchRevealStateTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 25.12.2026.
//

import CoreGraphics
import Testing
@testable import UnveilKit

@MainActor
struct ScratchRevealStateTests {
    @Test(arguments: [false, true])
    func resetTakesPriorityOverNewThresholdAndReportsZeroOnce(partiallyScratched: Bool) {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        if partiallyScratched {
            surface.update(from: CGPoint(x: 0, y: 50), to: CGPoint(x: 100, y: 50), radius: 30)
            #expect(surface.progress > 0.5)
        }

        var reported: [Double] = []
        var previous = ScratchRevealState.revealed
        func update() {
            let current = ScratchRevealState(
                isRevealed: false,
                progress: surface.progress,
                completion: .automatic(threshold: 0.5)
            )
            guard current != previous else { return }
            current.apply(from: previous, to: surface, requestReveal: {
                Issue.record("Reset reopened the card")
                return false
            }) {
                reported.append($0)
            }
            previous = current
        }

        update()
        update() // Observe the progress change caused by resetting the surface.

        #expect(surface.progress == 0)
        #expect(reported == [0])
    }

    @Test func automaticRevealReleasesTheMaskWhenTheBindingConfirms() {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        surface.update(from: CGPoint(x: 0, y: 50), to: CGPoint(x: 100, y: 50), radius: 30)
        let previous = ScratchRevealState(isRevealed: false, progress: surface.progress, completion: .manual)
        let current = ScratchRevealState(
            isRevealed: false, progress: surface.progress, completion: .automatic(threshold: 0.5)
        )
        var revealed = false
        var reported: [Double] = []
        current.apply(from: previous, to: surface, requestReveal: {
            revealed = true
            return revealed
        }) { reported.append($0) }
        #expect(revealed)
        #expect(reported.isEmpty)
        #expect(surface.image != nil)

        ScratchRevealState.revealed.apply(from: current, to: surface, requestReveal: {
            Issue.record("The card was already open")
            return false
        }) { reported.append($0) }
        #expect(reported == [1])
        #expect(surface.image == nil)
    }

    @Test func declinedRevealKeepsReportingProgressUntilTheNextCrossing() {
        let surface = ScratchSurface()
        var previous = ScratchRevealState.covered(progress: 0, shouldReveal: false)
        var requests = 0
        var reported: [Double] = []
        for progress in [0.2, 0.5, 0.65, 0.8, 0, 0.55] {
            let current = ScratchRevealState(
                isRevealed: false, progress: progress, completion: .automatic(threshold: 0.5)
            )
            current.apply(from: previous, to: surface, requestReveal: {
                requests += 1
                return false
            }) { reported.append($0) }
            previous = current
        }
        #expect(requests == 2)
        #expect(reported == [0.2, 0.5, 0.65, 0.8, 0, 0.55])
    }
}
