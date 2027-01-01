//
//  ScratchStateTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 26.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

@MainActor
struct ScratchStateTests {
    @Test func resetPreservesContentAndCoverStateAndReportsEachChangeOnce() {
        var state = ScratchState()
        var reported: [Double] = []
        var contentIDs: [UUID] = []
        var coverIDs: [UUID] = []
        func card(step: Int) -> some View {
            ScratchRevealView(
                state: .constant(state),
                revealAnimation: nil,
                onProgressChange: { reported.append($0) }
            ) {
                StatefulLayer(step: step) { contentIDs.append($0) }
            } cover: {
                StatefulLayer(step: step) { coverIDs.append($0) }
            }
        }

        let host = UIHostingController(rootView: card(step: 0))
        let window = UIWindow()
        window.frame = CGRect(x: 0, y: 0, width: 100, height: 100)
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        host.view.layoutIfNeeded()
        state.reset()
        host.rootView = card(step: 1)
        host.view.layoutIfNeeded()
        state.reveal()
        host.rootView = card(step: 2)
        host.view.layoutIfNeeded()
        state.reset()
        state.reveal()
        host.rootView = card(step: 3)
        host.view.layoutIfNeeded()
        #expect(reported == [0, 0, 1])
        state.reset()
        host.rootView = card(step: 4)
        host.view.layoutIfNeeded()

        #expect(reported == [0, 0, 1, 0])
        for identifiers in [contentIDs, coverIDs] {
            #expect(identifiers.count == 5)
            #expect(Set(identifiers).count == 1)
        }
    }

    @Test func revealAndResetAreIndependentForEachCopy() {
        var card = ScratchState()
        #expect(!card.isRevealed)
        card.reveal()
        let copy = card
        card.reset()
        #expect(!card.isRevealed)
        #expect(copy.isRevealed)
    }

    @Test func booleanBindingReflectsAcceptedAndDeclinedReveals() {
        var revealed = false
        let binding = Binding(get: { revealed }, set: { revealed = $0 })
        let card = Binding<ScratchState>(isRevealed: binding)
        card.wrappedValue.reveal()
        #expect(revealed)
        binding.wrappedValue = false
        #expect(!card.wrappedValue.isRevealed)

        let locked = Binding<ScratchState>(isRevealed: .constant(false))
        locked.wrappedValue.reveal()
        #expect(!locked.wrappedValue.isRevealed)
    }

    @Test func booleanRevealPreservesTheCallersTransaction() {
        var received: Transaction?
        let binding = Binding(get: { false }, set: { _, transaction in received = transaction })
        var transaction = Transaction(animation: .linear)
        transaction.disablesAnimations = true
        let card = Binding<ScratchState>(isRevealed: binding.transaction(transaction))
        card.wrappedValue.reveal()
        #expect(received?.disablesAnimations == true)
        #expect(received?.animation == .linear)
    }

    @Test func resetClearsSmallMarksEvenWhenCoverageStaysAtZero() throws {
        var state = ScratchState()
        let surface = ScratchSurface()
        surface.configure(size: CGSize(width: 384, height: 384), displayScale: 2)
        let point = CGPoint(x: 60, y: 60)
        for _ in 0..<2 {
            surface.update(from: point, to: point, radius: 1)
            surface.endStroke()
            let image = try #require(surface.image(for: state.resetGeneration))
            #expect(try image.alpha(x: 120, y: 120) == 0)
            #expect(surface.progress == 0)

            let previous = ScratchRevealState(state: state, surface: surface, completion: .manual)
            state.reset()
            // A new message must not render with the old mask before onChange runs.
            #expect(surface.image(for: state.resetGeneration) == nil)
            let current = ScratchRevealState(state: state, surface: surface, completion: .manual)
            #expect(current != previous)
            var reported: [Double] = []
            let binding = Binding(get: { state }, set: { _ in
                Issue.record("Reset requested a reveal")
            })
            current.apply(from: previous, to: surface, state: binding) { reported.append($0) }
            #expect(surface.image == nil)
            #expect(reported == [0])
        }
    }

    @Test(arguments: [false, true])
    func resetIgnoresTheRestOfTheDragAndAllocatesOnlyOnTheNextStroke(interrupted: Bool) {
        var allocations = 0
        weak var activeMask: ScratchMask?
        let surface = ScratchSurface { size, scale in
            allocations += 1
            let mask = ScratchMask(size: size, displayScale: scale)
            activeMask = mask
            return mask
        }
        surface.configure(size: CGSize(width: 100, height: 100), displayScale: 1)
        let point = CGPoint(x: 50, y: 50)
        surface.update(from: .zero, to: point, radius: 10)
        #expect(surface.progress > 0)
        #expect(activeMask != nil)
        if interrupted { surface.interruptStroke() }

        var state = ScratchState()
        let previous = ScratchRevealState(state: state, surface: surface, completion: .manual)
        state.reset()
        let current = ScratchRevealState(state: state, surface: surface, completion: .manual)
        current.apply(from: previous, to: surface, state: .constant(state)) { _ in }
        #expect(activeMask == nil)
        surface.update(from: .zero, to: point, radius: 10)
        surface.interruptStroke()
        surface.update(from: .zero, to: point, radius: 10)
        #expect(surface.image == nil)
        #expect(surface.progress == 0)
        #expect(allocations == 1)

        surface.endStroke()
        surface.update(from: point, to: point, radius: 10)
        #expect(surface.progress > 0)
        #expect(allocations == 2)
    }
}

private struct StatefulLayer: View {
    @State private var identifier = UUID()
    let step: Int
    let record: (UUID) -> Void

    var body: some View {
        Color.green.onChange(of: step, initial: true) { record(identifier) }
    }
}
