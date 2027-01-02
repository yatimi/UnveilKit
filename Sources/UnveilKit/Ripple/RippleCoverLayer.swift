//
//  RippleCoverLayer.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct RippleCoverLayer<Cover: View>: View {
    @Binding var isRevealed: Bool
    @Binding var phase: RipplePhase

    let style: RippleStyle
    let origin: RippleOrigin
    let revealsOnTap: Bool
    let animation: Animation?
    let revealLabel: Text
    let cover: Cover

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.layoutDirection) private var layoutDirection
    @Environment(\.displayScale) private var displayScale
    @State private var tap: UnitPoint?

    private var interactive: Bool {
        revealsOnTap && isEnabled && scenePhase == .active && !isRevealed && phase == .covered
    }

    var body: some View {
        GeometryReader { proxy in
            if phase != .revealed {
                cover
                    .environment(\.isRevealCoverHidden, isRevealed)
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .modifier(RippleEffect(
                        phase: phase, style: style, size: proxy.size, displayScale: displayScale
                    ))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
                    .transition(.identity)

                if revealsOnTap {
                    revealTarget(size: proxy.size)
                }
            }
        }
        .onChange(of: Request(isRevealed: isRevealed, tap: tap)) { previous, request in
            // Consume the tap even when a read-only or validating binding rejected it.
            tap = nil
            guard request.isRevealed != previous.isRevealed else { return }
            update(at: request.tap)
        }
        .onChange(of: scenePhase) { if scenePhase != .active { settle() } }
        .onChange(of: reduceMotion) { if reduceMotion { settle() } }
        .onDisappear { settle() }
        .onAppear { settle() }
    }

    private func revealTarget(size: CGSize) -> some View {
        Color.clear
            .contentShape(.rect)
            .gesture(SpatialTapGesture().onEnded { value in
                requestReveal(at: RippleGeometry.tap(at: value.location, in: size))
            })
            .allowsHitTesting(interactive)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(revealLabel)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { requestReveal(at: nil) }
            .accessibilityHidden(isRevealed || phase != .covered)
            .disabled(!interactive)
    }

    private func requestReveal(at point: UnitPoint?) {
        guard interactive else { return }
        tap = point
        isRevealed = true
    }

    private func update(at point: UnitPoint?) {
        guard isRevealed, !reduceMotion, scenePhase == .active, let animation else {
            settle()
            return
        }
        let id = UUID()
        let start = origin.resolve(tap: point, layoutDirection: layoutDirection)
        withAnimation(animation, completionCriteria: .removed) {
            phase = .opening(id: id, style: style, origin: start)
        } completion: {
            phase.finish(id)
        }
    }

    private func settle() {
        let target = RipplePhase(isRevealed: isRevealed)
        guard phase != target || tap != nil else { return }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            tap = nil
            phase = target
        }
    }

    private struct Request: Equatable {
        let isRevealed: Bool
        let tap: UnitPoint?
    }
}
