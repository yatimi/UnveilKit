//
//  ScratchCoverLayer.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 10.12.2026.
//

import SwiftUI

@MainActor
struct ScratchCoverLayer<Cover: View>: View {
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
                .environment(\.isRevealCoverHidden, isRevealed)
                .frame(width: geometry.size.width, height: geometry.size.height)
                .mask {
                    ScratchMaskView(
                        image: surface.image,
                        isRevealed: isRevealed,
                        animation: revealAnimation
                    )
                }
                .contentShape(.rect)
                .allowsHitTesting(!isRevealed)
                .revealDrag(isDragging: $isDragging, onChanged: scratch) { _ in
                    surface.endStroke()
                }
                .gesture(SpatialTapGesture().onEnded { tap(at: $0.location) })
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(revealLabel)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { if interactive { isRevealed = true } }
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
            if !isEnabled { surface.interruptStroke() }
        }
        .onChange(of: scenePhase) {
            if scenePhase != .active { surface.interruptStroke() }
        }
        .onDisappear { surface.endStroke() }
    }

    private var interactive: Bool { isEnabled && scenePhase == .active && !isRevealed }

    private func tap(at point: CGPoint) {
        guard interactive else { return }
        if revealsOnTap {
            isRevealed = true
        } else {
            surface.update(from: point, to: point, radius: brushRadius)
            surface.endStroke()
        }
    }

    private func scratch(_ value: DragGesture.Value) {
        guard interactive else { return }
        surface.update(from: value.startLocation, to: value.location, radius: brushRadius)
    }
}
