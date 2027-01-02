//
//  RevealInteractionTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 01.01.2027.
//

import SwiftUI
import Testing
@testable import UnveilKit

@MainActor
struct RevealInteractionTests {
    enum Effect: Equatable {
        case scratch, scratchState, peel, position, dust(tap: Bool), ripple(RippleStyle)

        static let all: [Self] = [
            .scratch, .scratchState, .peel, .position, .dust(tap: true), .dust(tap: false),
            .ripple(.circle), .ripple(.soft), .ripple(.wave)
        ]
    }

    @Test(arguments: Effect.all)
    func contentWaitsForTheOpeningAnimation(_ effect: Effect) async throws {
        let card = Card(effect)
        defer { card.window.isHidden = true }
        let button = try #require(card.marker.button)
        #expect(!button.isEnabled)
        #expect(!card.hits(button))

        let start = ContinuousClock.now
        card.render(open: true, animation: .linear(duration: 0.35))
        if !card.marker.reduceMotion {
            #expect(!button.isEnabled)
            #expect(!card.hits(button))
        }

        if effect == .scratchState {
            #expect(card.marker.progress == [0, 1])
        }
        try await card.waitUntilEnabled(button)
        if !card.marker.reduceMotion {
            // Check the animation itself, with some tolerance for display refresh timing.
            let enabled = try #require(card.marker.firstEnabled)
            #expect(enabled - start >= .milliseconds(250))
        }
        #expect(card.hits(button))
        card.render(open: false)
        #expect(!button.isEnabled)
        #expect(!card.hits(button))
        #expect(card.marker.button === button)
        if effect == .scratchState {
            #expect(card.marker.progress == [0, 1, 0])
        }
    }

    @Test(arguments: [Effect.scratchState, .position, .dust(tap: true), .ripple(.wave)])
    func interruptedCompletionCannotUnlockTheNextReveal(_ effect: Effect) async throws {
        let card = Card(effect)
        defer { card.window.isHidden = true }
        let button = try #require(card.marker.button)
        guard !card.marker.reduceMotion else { return }
        card.render(open: true, animation: .linear(duration: 0.1))
        card.render(open: false)
        let start = ContinuousClock.now
        card.render(open: true, animation: .spring(duration: 0.25, bounce: 0.2).delay(0.25))
        try await card.waitUntilEnabled(button)
        let enabled = try #require(card.marker.firstEnabled)
        #expect(enabled - start >= .milliseconds(350))
    }

    @Test(arguments: [false, true])
    func replacingThePeelAnchorCannotLeaveContentLocked(duringOpening: Bool) async throws {
        let card = Card(.position)
        defer { card.window.isHidden = true }
        let button = try #require(card.marker.button)
        let animation = Animation.linear(duration: 5)
        if duringOpening {
            card.render(open: true, animation: animation)
            #expect(button.isEnabled == card.marker.reduceMotion)
        }
        card.model.anchor = .top
        card.render(open: true, animation: animation)
        try await card.waitUntilEnabled(button)
        #expect(card.hits(button))
    }

    @Test(arguments: [Effect.position, .scratch, .dust(tap: true)])
    func disabledTransactionCompletesWithoutMotion(_ effect: Effect) async throws {
        let card = Card(effect)
        defer { card.window.isHidden = true }
        let button = try #require(card.marker.button)
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            card.render(open: true, animation: .linear(duration: 5))
        }
        try await card.waitUntilEnabled(button)
        #expect(card.hits(button))
    }

    @Test func leavingTheActiveSceneRestoresTheStickerDuringReset() throws {
        let card = Card(.position, open: true)
        defer { card.window.isHidden = true }
        let button = try #require(card.marker.button)
        let delayed = Animation.linear(duration: 1).delay(5)
        #expect(card.marker.coverAppearances == 0)
        card.render(open: false, animation: delayed)
        #expect(!button.isEnabled)
        #expect(!card.hits(button))
        if !card.marker.reduceMotion {
            #expect(card.marker.coverAppearances == 0)
        }
        card.render(open: false, animation: delayed, scene: .inactive)
        #expect(card.marker.coverAppearances == 1)
        card.render(open: false, animation: delayed)
        #expect(card.marker.coverAppearances == 1)
        #expect(!card.hits(button))
    }

    @Test func scratchResetAndRevealInOneUpdateCannotLeaveContentLocked() async throws {
        let card = Card(.scratchState)
        defer { card.window.isHidden = true }
        let button = try #require(card.marker.button)
        card.model.state.reset()
        card.render(open: true, animation: .linear(duration: 0.1))
        try await card.waitUntilEnabled(button)
        #expect(card.hits(button))
        #expect(card.marker.progress == [0, 1])
    }

    @Test(arguments: Effect.all)
    func resetAndInactivityInterruptOpening(_ effect: Effect) throws {
        let card = Card(effect, open: true)
        defer { card.window.isHidden = true }
        let button = try #require(card.marker.button)
        #expect(button.isEnabled)
        #expect(card.hits(button))
        for _ in 0..<2 {
            card.render(open: false, animation: .linear(duration: 5))
            #expect(!button.isEnabled)
            #expect(!card.hits(button))
            card.render(open: true, animation: .linear(duration: 5))
            #expect(button.isEnabled == card.marker.reduceMotion)
        }
        card.render(open: true, animation: .linear(duration: 5), scene: .inactive)
        #expect(button.isEnabled)
        card.render(open: true, disabled: true)
        #expect(!button.isEnabled)
        card.render(open: false)
        card.render(open: true, animation: .linear(duration: 5), scene: .background)
        #expect(button.isEnabled)
        card.render(open: false)
        withAnimation(.linear(duration: 5)) {
            card.render(open: true)
        }
        #expect(button.isEnabled)
        #expect(card.hits(button))
        #expect(card.marker.button === button)
    }

    @MainActor
    private final class Card {
        let window = UIWindow()
        let marker = Marker()
        let model = Model()
        let host: UIHostingController<Example>

        init(_ effect: Effect, open: Bool = false) {
            if open { model.state.reveal() }
            host = UIHostingController(rootView: Example(effect: effect, marker: marker, model: model))
            window.frame = CGRect(x: 0, y: 0, width: 240, height: 150)
            window.rootViewController = host
            window.isHidden = false
            host.view.layoutIfNeeded()
        }

        func render(open: Bool, animation: Animation? = nil, scene: ScenePhase = .active, disabled: Bool = false) {
            model.animation = animation
            model.scene = scene
            model.disabled = disabled
            if model.open != open { model.open = open }
            host.view.setNeedsLayout()
            host.view.layoutIfNeeded()
        }

        func waitUntilEnabled(_ button: UIButton) async throws {
            let deadline = ContinuousClock.now + .seconds(3)
            while !button.isEnabled && ContinuousClock.now < deadline {
                try await Task.sleep(for: .milliseconds(16))
            }
            try #require(button.isEnabled)
        }

        func hits(_ button: UIButton) -> Bool {
            let center = CGPoint(x: button.bounds.midX, y: button.bounds.midY)
            let hit = window.hitTest(button.convert(center, to: window), with: nil)
            return hit?.isDescendant(of: button) == true
        }
    }

    @MainActor @Observable
    fileprivate final class Model {
        var state = ScratchState()
        var open: Bool {
            get { state.isRevealed }
            set {
                if newValue { state.reveal() } else { state.reset() }
            }
        }
        var position: Double {
            get { open ? 1 : 0.5 }
            set { open = newValue == 1 }
        }

        var anchor: PeelAnchor = .automatic
        var animation: Animation? = .linear(duration: 5)
        var scene: ScenePhase = .active
        var disabled = false
    }

    private struct Example: View {
        let effect: Effect
        let marker: Marker
        @Bindable var model: Model

        var body: some View {
            card.environment(\.scenePhase, model.scene).disabled(model.disabled)
        }

        @ViewBuilder private var card: some View {
            let content = Probe(marker: marker).frame(width: 180, height: 80)
            let binding = $model.open
            let animation = model.animation
            switch effect {
            case .scratch:
                ScratchRevealView(isRevealed: binding, revealAnimation: animation) { content } cover: { Color.black }
            case .scratchState:
                ScratchRevealView(
                    state: $model.state, revealAnimation: animation,
                    onProgressChange: { marker.progress.append($0) }
                ) { content } cover: { Color.black }
            case .peel:
                PeelRevealView(isRevealed: binding, revealAnimation: animation) { content } cover: {
                    // A decorative animation must not keep the button locked after the sticker leaves.
                    Color.indigo.opacity(model.open ? 0.6 : 1)
                        .animation(.linear(duration: 5), value: model.open)
                }
            case .position:
                PeelRevealView(position: $model.position, anchor: model.anchor, revealAnimation: animation) {
                    content
                } cover: {
                    Color.indigo.onAppear { marker.coverAppearances += 1 }
                }
            case .dust(let tap):
                DustRevealView(isRevealed: binding, revealsOnTap: tap, revealAnimation: animation) { content }
            case .ripple(let style):
                RippleRevealView(isRevealed: binding, style: style, revealAnimation: animation) {
                    content
                } cover: {
                    Color.black
                }
            }
        }
    }

    private final class Marker {
        weak var button: UIButton?
        var reduceMotion = false
        var progress: [Double] = []
        var coverAppearances = 0
        var firstEnabled: ContinuousClock.Instant?
    }

    private struct Probe: UIViewRepresentable {
        let marker: Marker

        func makeUIView(context: Context) -> UIButton {
            let button = UIButton(type: .system)
            marker.button = button
            return button
        }

        func updateUIView(_ button: UIButton, context: Context) {
            marker.reduceMotion = context.environment.accessibilityReduceMotion
            button.isEnabled = context.environment.isEnabled
            if button.isEnabled, marker.firstEnabled == nil { marker.firstEnabled = .now }
        }
    }
}
