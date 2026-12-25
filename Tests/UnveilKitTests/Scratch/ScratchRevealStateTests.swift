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
            current.apply(from: previous, to: surface, reveal: { Issue.record("Reset reopened the card") }) {
                reported.append($0)
            }
            previous = current
        }

        update()
        update() // Observe the progress change caused by resetting the surface.

        #expect(surface.progress == 0)
        #expect(reported == [0])
    }

    @Test func loweringThresholdAppliesToExistingProgress() {
        let previous = ScratchRevealState(isRevealed: false, progress: 0.6, completion: .automatic(threshold: 0.8))
        let current = ScratchRevealState(isRevealed: false, progress: 0.6, completion: .automatic(threshold: 0.5))
        var revealed = false
        current.apply(from: previous, to: ScratchSurface(), reveal: { revealed = true }) { _ in
            Issue.record("Changing the threshold repeated the progress callback")
        }
        #expect(revealed)
    }
}
