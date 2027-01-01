//
//  ScratchRevealStateTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 25.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

@MainActor
struct ScratchRevealStateTests {
    @Test(arguments: [false, true], [false, true])
    func layoutChangeInvalidatesPendingReveal(changeScale: Bool, markAlreadyReported: Bool) throws {
        let card = ScratchCardProbe()
        card.scratch(radius: 60)
        let progress = card.surface.progress
        try #require(progress > 0.5)
        if markAlreadyReported { card.update(.manual) }

        // The cover can reconfigure after body evaluation but before the parent's onChange.
        let rule = ScratchRevealCompletion.automatic(threshold: 0.5)
        let pending = card.snapshot(rule)
        card.surface.configure(
            size: CGSize(width: changeScale ? 100 : 140, height: 100),
            displayScale: changeScale ? 2 : 1
        )
        card.apply(pending)
        card.update(rule)
        #expect(card.requests == 0)
        #expect(card.reported == (markAlreadyReported ? [0, progress, 0] : [0]))
    }

    @Test func identicalFirstMarkAfterScaleChangeCanCrossAgain() {
        let card = ScratchCardProbe()
        let rule = ScratchRevealCompletion.automatic(threshold: 0.5)
        card.scratch(radius: 60)
        let pending = card.snapshot(rule)
        card.surface.configure(size: CGSize(width: 100, height: 100), displayScale: 2)
        card.apply(pending)
        #expect(card.requests == 0)

        // The next sample arrives before SwiftUI observes zero.
        card.scratch(radius: 60)
        card.update(rule)
        #expect(card.requests == 1)
        #expect(card.reported == [0, card.surface.progress])
    }

    @Test func moreInputPreservesTheCrossingAndReportsOnlyLatestProgress() throws {
        let card = ScratchCardProbe()
        let rule = ScratchRevealCompletion.automatic(threshold: 0.5)
        card.scratch(radius: 60)
        let progress = card.surface.progress
        try #require(progress > 0.5)
        let pending = card.snapshot(rule)
        card.scratch(radius: 70)
        try #require(card.surface.progress > progress)
        card.apply(pending)
        #expect(card.requests == 1)
        #expect(card.reported == [0])
        card.update(rule)
        #expect(card.requests == 1)
        #expect(card.reported == [0, card.surface.progress])
    }

    @Test(arguments: [false, true])
    func fullCoverageReportsOneExactlyOnce(automatic: Bool) throws {
        let card = ScratchCardProbe(.accept)
        card.scratch(radius: 110)
        try #require(card.surface.progress == 1)
        card.update(automatic ? .automatic(threshold: 1) : .manual)
        #expect(card.state.isRevealed == automatic)
        #expect(card.reported == (automatic ? [0] : [0, 1]))

        if !automatic { card.state.reveal() }
        card.update(.manual)
        #expect(card.requests == (automatic ? 1 : 0))
        #expect(card.reported == [0, 1])
        #expect(card.surface.image == nil)
    }

    @Test(arguments: [false, true])
    func resetBeforeDeliveryDiscardsPendingProgressAndReveal(automatic: Bool) {
        let card = ScratchCardProbe(.accept)
        card.scratch(radius: 60)
        let rule: ScratchRevealCompletion = automatic ? .automatic(threshold: 0.5) : .manual
        let pending = card.snapshot(rule)
        // A child view's onChange can update the binding before the card's onChange.
        card.state.reset()
        card.apply(pending)
        #expect(card.requests == 0)
        #expect(card.reported == [0])
        card.update(rule)
        #expect(card.state.isRevealed == false)
        #expect(card.surface.image == nil)
        #expect(card.reported == [0, 0])
    }

    @Test func resetInsideRevealBindingDiscardsTheCrossingProgress() {
        let card = ScratchCardProbe(.reset)
        let rule = ScratchRevealCompletion.automatic(threshold: 0.5)
        card.scratch(radius: 60)
        card.update(rule)
        #expect(card.requests == 1)
        #expect(card.reported == [0])
        card.update(rule)
        #expect(card.reported == [0, 0])
        #expect(card.surface.image == nil)
    }

    @Test func programmaticRevealBeforeDeliverySkipsThePendingBindingWrite() {
        let card = ScratchCardProbe(.accept)
        let rule = ScratchRevealCompletion.automatic(threshold: 0.5)
        card.scratch(radius: 60)
        let pending = card.snapshot(rule)
        card.state.reveal()
        card.apply(pending)
        card.update(rule)
        #expect(card.requests == 0)
        #expect(card.reported == [0, 1])
        #expect(card.surface.image == nil)
    }

    @Test func completionChangesRetryOnlyOnCrossingWithoutRepeatingProgress() throws {
        let card = ScratchCardProbe()
        card.scratch(radius: 60)
        let progress = card.surface.progress
        try #require(progress > 0.5 && progress < 0.8)
        card.update(.manual)
        card.update(.automatic(threshold: 0.5))
        card.update(.automatic(threshold: 0.4))
        card.update(.automatic(threshold: 0.8))
        card.update(.automatic(threshold: 0.5))
        card.update(.manual)
        #expect(card.requests == 2)
        #expect(card.reported == [0, progress])
    }

    @Test(arguments: [false, true], [false, true])
    func resetTakesPriorityOverNewThresholdAndReportsZeroOnce(partiallyScratched: Bool, revealed: Bool) {
        let card = ScratchCardProbe(.accept)
        if partiallyScratched {
            card.scratch(radius: 60)
            #expect(card.surface.progress > 0.5)
            card.update(.manual)
        }
        if revealed {
            card.state.reveal()
            card.update(.manual)
        }

        let before = card.reported
        card.state.reset()
        let rule = ScratchRevealCompletion.automatic(threshold: 0.5)
        card.update(rule)
        #expect(card.surface.progress == 0)
        #expect(card.reported == before + [0])
        card.update(rule)
        #expect(card.reported == before + [0])
        #expect(card.requests == 0)
    }

    @Test func identicalFirstMarkAfterResetCanCrossTheThresholdAgain() {
        let card = ScratchCardProbe(.accept)
        let rule = ScratchRevealCompletion.automatic(threshold: 0.5)
        card.scratch(radius: 60)
        card.update(.manual)
        card.state.reset()
        card.update(rule)
        #expect(card.requests == 0)

        // The next stroke can arrive before SwiftUI observes the cleared bitmap.
        card.scratch(radius: 60)
        card.update(rule)
        #expect(card.requests == 1)
        #expect(card.state.isRevealed)
    }

    @Test func automaticRevealReleasesTheMaskWhenTheBindingConfirms() {
        let card = ScratchCardProbe(.accept)
        card.scratch(radius: 60)
        let progress = card.surface.progress
        card.update(.manual)
        card.update(.automatic(threshold: 0.5))
        #expect(card.state.isRevealed)
        #expect(card.reported == [0, progress])
        #expect(card.surface.image != nil)

        card.update(.manual)
        #expect(card.requests == 1)
        #expect(card.reported == [0, progress, 1])
        #expect(card.surface.image == nil)
    }

    @Test func declinedRevealKeepsReportingProgressUntilTheNextCrossing() {
        let card = ScratchCardProbe()
        let rule = ScratchRevealCompletion.automatic(threshold: 0.5)
        var expected: [Double] = [0]
        for radius: CGFloat in [20, 52, 65, 80] {
            card.scratch(radius: radius)
            expected.append(card.surface.progress)
            card.update(rule)
        }
        #expect(card.requests == 1)
        #expect(card.reported == expected)

        card.state.reset()
        card.update(rule)
        card.scratch(radius: 55)
        card.update(rule)
        #expect(card.requests == 2)
        #expect(card.reported == expected + [0, card.surface.progress])
    }
}

/// Separates body evaluation from onChange delivery so tests can interleave layout and input.
@MainActor
private final class ScratchCardProbe {
    enum Response { case accept, decline, reset }

    let surface = ScratchSurface()
    var state = ScratchState()
    private(set) var requests = 0
    private(set) var reported: [Double] = []
    private let response: Response
    private var previous: ScratchRevealState?

    init(_ response: Response = .decline) {
        self.response = response
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        update(.manual)
    }

    func scratch(radius: CGFloat) {
        surface.update(from: .zero, to: CGPoint(x: 100, y: 0), radius: radius)
        surface.endStroke()
    }

    func snapshot(_ completion: ScratchRevealCompletion) -> ScratchRevealState {
        ScratchRevealState(state: state, surface: surface, completion: completion)
    }

    func update(_ completion: ScratchRevealCompletion) {
        apply(snapshot(completion))
    }

    func apply(_ current: ScratchRevealState) {
        guard current != previous else { return }
        let binding = Binding(get: { self.state }, set: { value in
            #expect(value.isRevealed)
            self.requests += 1
            switch self.response {
            case .accept: self.state = value
            case .decline: break
            case .reset: self.state.reset()
            }
        })
        current.apply(from: previous ?? current, to: surface, state: binding) { reported.append($0) }
        previous = current
    }
}
