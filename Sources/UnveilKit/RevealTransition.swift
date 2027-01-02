//
//  RevealTransition.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 01.01.2027.
//

import SwiftUI

/// Keep interaction in sync with the cover without animating the caller's content.
struct RevealTransition<Content: View>: View {
    private let isRevealed: Bool
    private let animation: Animation?
    private let animatesReset: Bool
    private let content: (RevealAnimation) -> Content

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @State private var current: Run
    @State private var finished: Run
    @State private var interruption: UInt = 0

    init(
        isRevealed: Bool,
        animation: Animation?,
        animatesReset: Bool = false,
        @ViewBuilder content: @escaping (RevealAnimation) -> Content
    ) {
        self.isRevealed = isRevealed
        self.animation = animation
        self.animatesReset = animatesReset
        self.content = content
        let initial = Run(isRevealed: isRevealed, revision: 0)
        _current = State(initialValue: initial)
        _finished = State(initialValue: initial)
    }

    var body: some View {
        let animate = scenePhase == .active && !reduceMotion && (isRevealed || animatesReset)
        let run = current.targeting(isRevealed)
        let effect = RevealAnimation(
            isRevealed: isRevealed, isInteractive: isRevealed && run == finished,
            animation: animate ? animation : nil, interruption: interruption
        ) { [current = $current, finished = $finished] in
            // An immediate completion must not depend on the order of delivery relative to onChange.
            guard current.wrappedValue.targeting(run.isRevealed) == run,
                  finished.wrappedValue != run else { return }
            finished.wrappedValue = run
        }
        content(effect)
            .onChange(of: isRevealed) {
                current = run
                if effect.animation == nil { finished = run }
            }
            .onChange(of: scenePhase) { if scenePhase != .active { settle(run) } }
            .onChange(of: reduceMotion) { if reduceMotion { settle(run) } }
            .onDisappear { settle(run) }
            .onAppear { settle(run) }
    }

    private func settle(_ run: Run) {
        guard finished != run else { return }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            interruption &+= 1
            current = run
            finished = run
        }
    }

    // Both opening and resetting can animate. A late completion belongs to just one run.
    private struct Run: Equatable {
        let isRevealed: Bool
        let revision: UInt

        func targeting(_ open: Bool) -> Self {
            open == isRevealed ? self : Run(isRevealed: open, revision: revision &+ 1)
        }
    }
}

struct RevealAnimation: ViewModifier {
    fileprivate let isRevealed: Bool
    let isInteractive: Bool
    let animation: Animation?
    fileprivate let interruption: UInt
    fileprivate var finish: (() -> Void)?

    var withoutCompletion: Self {
        var copy = self
        copy.finish = nil
        return copy
    }

    func body(content: Content) -> some View {
        // Replace only the animated layer when an interruption must skip the remaining frames.
        content
            .id(interruption)
            .transaction(value: isRevealed) { transaction in
                transaction.animation = transaction.disablesAnimations ? nil : animation
                if animation != nil, let finish {
                    transaction.addAnimationCompletion(criteria: .removed, finish)
                }
            }
    }
}
