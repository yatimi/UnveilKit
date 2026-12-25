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
    let threshold: Double
    let cornerRadius: CGFloat
    let animation: Animation?
    let revealLabel: Text
    let cover: Cover

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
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
            cover
                .environment(\.isRevealCoverHidden, open)
                .frame(width: proxy.size.width, height: proxy.size.height)
                .drawingGroup()
                .modifier(PeelEffect(
                    pull: origin.pull(in: proxy.size, translation: drag.translation),
                    progress: progress,
                    radius: style.radius, cornerRadius: cornerRadius
                ))
                .animation(reduceMotion ? nil : animation, value: open)
                .contentShape(.rect)
                .highPriorityGesture(peel(in: proxy.size))
                .allowsHitTesting(interactive)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(revealLabel)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { if interactive { reveal() } }
                .accessibilityHidden(open)
                .onChange(of: proxy.size) { interruptDrag() }
        }
        .onChange(of: dragging) {
            if !dragging && (!open || drag.interrupted) { cancelDrag() }
        }
        .onChange(of: progress) {
            if !open { interruptDrag() }
        }
        .onChange(of: scenePhase) { interruptDrag() }
        .onChange(of: isEnabled) { interruptDrag() }
        .onDisappear { drag = PeelDrag() }
    }

    private func peel(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 4)
            .updating($dragging) { _, active, _ in active = true }
            .onChanged { value in
                guard interactive, !drag.interrupted else { return }
                let corner = anchor.resolved(at: value.startLocation, in: size)
                if lastCorner != corner { lastCorner = corner }
                drag.update(value.translation)
            }
            .onEnded { value in
                guard interactive, !drag.interrupted else { return }
                let corner = anchor.resolved(at: value.startLocation, in: size)
                if corner.shouldRelease(value.translation, in: size, threshold: threshold) {
                    reveal()
                } else {
                    cancelDrag()
                }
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
        withAnimation(reduceMotion || animation == nil ? nil : .smooth(duration: 0.32)) {
            drag = PeelDrag()
        }
    }
}

private struct PeelEffect: ViewModifier, Animatable {
    var pull: CGSize
    var progress: Double
    var radius: Double
    let cornerRadius: CGFloat

    nonisolated var animatableData: AnimatablePair<CGSize.AnimatableData, AnimatablePair<Double, Double>> {
        get { .init(pull.animatableData, .init(progress, radius)) }
        set {
            pull.animatableData = newValue.first
            progress = newValue.second.first
            radius = newValue.second.second
        }
    }

    func body(content: Content) -> some View {
        if progress >= 1 {
            Color.clear
        } else {
            content.colorEffect(ShaderLibrary.bundle(.module).peelSticker(
                .boundingRect, .float2(pull), .float(progress), .float(radius),
                .float(cornerRadius)
            ))
        }
    }
}
