//
//  ScratchCoverLayer.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 10.12.2026.
//

import SwiftUI

@MainActor
struct ScratchCoverLayer<Cover: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.displayScale) private var displayScale
    @GestureState private var isDragging = false
    @Binding var isRevealed: Bool

    let surface: ScratchSurface
    let brushRadius: CGFloat
    let revealAnimation: Animation?
    let revealLabel: Text
    let cover: Cover
    let revealsOnTap: Bool

    var body: some View {
        GeometryReader { geometry in
            cover
                .frame(width: geometry.size.width, height: geometry.size.height)
                .mask { ScratchMaskView(image: surface.image) }
                .opacity(isRevealed ? 0 : 1)
                .animation(
                    isRevealed && !reduceMotion ? revealAnimation : nil,
                    value: isRevealed
                )
                .contentShape(.rect)
                .allowsHitTesting(!isRevealed)
                .gesture(scratchGesture)
                .simultaneousGesture(revealsOnTap ? TapGesture().onEnded { reveal() } : nil)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(revealLabel)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { reveal() }
                .accessibilityHidden(isRevealed)
                .onChange(of: geometry.size, initial: true) {
                    surface.configure(size: geometry.size, displayScale: displayScale)
                }
                .onChange(of: displayScale) {
                    surface.configure(size: geometry.size, displayScale: displayScale)
                }
        }
        .onChange(of: isDragging) {
            if !isDragging { surface.endStroke() }
        }
        .onChange(of: isEnabled) {
            if !isEnabled { surface.endStroke() }
        }
        .onChange(of: scenePhase) {
            if scenePhase != .active { surface.endStroke() }
        }
        .onDisappear { surface.endStroke() }
    }

    private func reveal() {
        guard isEnabled, scenePhase == .active, !isRevealed else { return }
        isRevealed = true
    }

    private var scratchGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($isDragging) { _, isDragging, _ in isDragging = true }
            .onChanged { value in
                guard isEnabled, scenePhase == .active, !isRevealed else { return }
                surface.update(from: value.startLocation, to: value.location, radius: brushRadius)
            }
            .onEnded { _ in surface.endStroke() }
    }
}
