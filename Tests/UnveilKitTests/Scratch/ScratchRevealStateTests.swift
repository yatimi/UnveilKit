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
    @Test(arguments: [false, true], [false, true])
    func resetTakesPriorityOverNewThresholdAndReportsZeroOnce(partiallyScratched: Bool, revealed: Bool) {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        if partiallyScratched {
            surface.update(from: CGPoint(x: 0, y: 50), to: CGPoint(x: 100, y: 50), radius: 30)
            #expect(surface.progress > 0.5)
        }

        var reported: [Double] = []
        var state = ScratchState(isRevealed: revealed)
        var previous = ScratchRevealState(state: state, surface: surface, completion: .manual)
        state.reset()
        func update() {
            let current = ScratchRevealState(
                state: state,
                surface: surface,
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
        #expect(surface.progress == 0)
        #expect(reported == [0])
        update()
        #expect(reported == [0])
    }

    @Test func identicalFirstMarkAfterResetCanCrossTheThresholdAgain() {
        var state = ScratchState()
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        func mark() {
            let point = CGPoint(x: 50, y: 50)
            surface.update(from: point, to: point, radius: 25)
            surface.endStroke()
        }
        func snapshot() -> ScratchRevealState {
            ScratchRevealState(state: state, surface: surface, completion: .automatic(threshold: 0.1))
        }
        mark()
        let before = snapshot()
        state.reset()
        let reset = snapshot()
        reset.apply(from: before, to: surface, requestReveal: {
            Issue.record("Reset reopened the card")
            return false
        }) { _ in }

        // The next tap can arrive before SwiftUI observes the cleared bitmap.
        mark()
        let next = snapshot()
        #expect(next != reset)
        next.apply(from: reset, to: surface, requestReveal: {
            state.reveal()
            return state.isRevealed
        }) { _ in }
        #expect(state.isRevealed)
    }

    @Test func automaticRevealReleasesTheMaskWhenTheBindingConfirms() {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        surface.update(from: CGPoint(x: 0, y: 50), to: CGPoint(x: 100, y: 50), radius: 30)
        var state = ScratchState()
        let previous = ScratchRevealState(state: state, surface: surface, completion: .manual)
        let current = ScratchRevealState(
            state: state, surface: surface, completion: .automatic(threshold: 0.5)
        )
        var reported: [Double] = []
        current.apply(from: previous, to: surface, requestReveal: {
            state.reveal()
            return state.isRevealed
        }) { reported.append($0) }
        #expect(state.isRevealed)
        #expect(reported.isEmpty)
        #expect(surface.image != nil)

        let revealed = ScratchRevealState(state: state, surface: surface, completion: .manual)
        revealed.apply(from: current, to: surface, requestReveal: {
            Issue.record("The card was already open")
            return false
        }) { reported.append($0) }
        #expect(reported == [1])
        #expect(surface.image == nil)
    }

    @Test func declinedRevealKeepsReportingProgressUntilTheNextCrossing() {
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        var state = ScratchState()
        var previous = ScratchRevealState(state: state, surface: surface, completion: .manual)
        var requests = 0
        var reported: [Double] = []
        var expected: [Double] = []
        for radius: CGFloat in [20, 52, 65, 80, 0, 55] {
            if radius == 0 {
                state.reset()
                expected.append(0)
            } else {
                surface.update(from: .zero, to: CGPoint(x: 100, y: 0), radius: radius)
                surface.endStroke()
                expected.append(surface.progress)
            }
            let current = ScratchRevealState(
                state: state, surface: surface, completion: .automatic(threshold: 0.5)
            )
            current.apply(from: previous, to: surface, requestReveal: {
                requests += 1
                return false
            }) { reported.append($0) }
            previous = current
        }
        #expect(requests == 2)
        #expect(reported == expected)
    }
}
