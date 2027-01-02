//
//  PeelCoverLayer.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI

struct PeelCoverLayer<Cover: View>: View {
    let progress: Double
    let reveal: () -> Void
    let style: PeelStyle
    let anchor: PeelAnchor
    let material: PeelMaterial
    let restingLift: Double
    let threshold: Double
    let cornerRadius: CGFloat
    let transition: RevealAnimation
    let revealLabel: Text
    let cover: Cover

    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.isEnabled) private var isEnabled
    @State private var drag = PeelDrag()
    @State private var lastCorner = PeelAnchor.bottomRight
    @GestureState private var dragging = false

    private var open: Bool { progress == 1 }
    private var interactive: Bool { isEnabled && scenePhase == .active && !open }

    var body: some View {
        GeometryReader { proxy in
            let origin = anchor == .automatic ? lastCorner : anchor
            let pull = origin.pull(in: proxy.size, translation: drag.translation, restingLift: restingLift)
            cover
                .environment(\.isRevealCoverHidden, open)
                .environment(\.peelHighlightIntensity, material.resolvedHighlight)
                .frame(width: proxy.size.width, height: proxy.size.height)
                .drawingGroup()
                .modifier(PeelEffect(
                    direction: pull.direction, displacement: pull.displacement,
                    progress: progress, radius: style.radius, cornerRadius: cornerRadius,
                    material: material
                ))
                .contentShape(.rect)
                .revealDrag(isDragging: $dragging) { value in
                    updateDrag(value, in: proxy.size)
                } onEnded: { value in
                    finishDrag(value, in: proxy.size)
                }
                .allowsHitTesting(interactive)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(revealLabel)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { if interactive { reveal() } }
                .accessibilityHidden(open)
                .onChange(of: proxy.size) { interruptDrag() }
        }
        // A new anchor replaces the artwork. Keep the gesture state and completion observer outside it.
        .id(anchor)
        .animation(nil, value: anchor)
        .modifier(transition)
        .onChange(of: dragging) {
            if !dragging && (!open || drag.interrupted) { cancelDrag() }
        }
        .onChange(of: progress) {
            if !open { interruptDrag() }
        }
        .onChange(of: anchor) {
            lastCorner = .bottomRight
            interruptDrag()
        }
        .onChange(of: scenePhase) { interruptDrag() }
        .onChange(of: isEnabled) { interruptDrag() }
        .onDisappear { drag = PeelDrag() }
    }

    private func updateDrag(_ value: DragGesture.Value, in size: CGSize) {
        guard interactive, !drag.interrupted else { return }
        let corner = anchor.resolved(at: value.startLocation, in: size)
        if lastCorner != corner { lastCorner = corner }
        drag.update(value.translation)
    }

    private func finishDrag(_ value: DragGesture.Value, in size: CGSize) {
        guard interactive, !drag.interrupted else { return }
        let corner = anchor.resolved(at: value.startLocation, in: size)
        if corner.shouldRelease(value.translation, in: size, threshold: threshold) {
            reveal()
        } else {
            cancelDrag()
        }
    }

    private func interruptDrag() {
        if dragging {
            drag.interrupt()
        } else {
            drag = PeelDrag()
        }
    }

    private func cancelDrag() {
        guard drag.interrupted || drag.translation != .zero else { return }
        withAnimation(transition.animation == nil ? nil : .smooth(duration: 0.32)) {
            drag = PeelDrag()
        }
    }
}

private struct PeelEffect: ViewModifier, Animatable {
    var direction: CGSize
    var displacement: CGSize
    var progress: Double
    var radius: Double
    let cornerRadius: CGFloat
    let material: PeelMaterial

    typealias PullData = AnimatablePair<CGSize.AnimatableData, CGSize.AnimatableData>

    nonisolated var animatableData: AnimatablePair<PullData, AnimatablePair<Double, Double>> {
        get { .init(.init(direction.animatableData, displacement.animatableData), .init(progress, radius)) }
        set {
            direction.animatableData = newValue.first.first
            displacement.animatableData = newValue.first.second
            progress = newValue.second.first
            radius = newValue.second.second
        }
    }

    func body(content: Content) -> some View {
        if progress >= 1 {
            Color.clear
        } else {
            content.colorEffect(ShaderLibrary.bundle(.module).peelSticker(
                .boundingRect, .float2(direction), .float2(displacement),
                .float(progress), .float(radius), .float(cornerRadius),
                .color(material.backTint), .float(material.resolvedShadow), .float(material.resolvedHighlight)
            ), isEnabled: progress != 0 || displacement != .zero)
        }
    }
}
