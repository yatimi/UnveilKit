//
//  DustCoverLayer.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

struct DustCoverLayer: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.scenePhase) private var scenePhase
    @State private var isVisible = false
    @Binding var isRevealed: Bool

    let revealsOnTap: Bool
    let color: Color
    let background: Color
    let isAnimated: Bool
    let revealAnimation: Animation?
    let revealLabel: Text
    var spoilerText: Text?

    var body: some View {
        Button {
            guard revealsOnTap, !isRevealed, scenePhase == .active else { return }
            isRevealed = true
        } label: {
            ZStack {
                if let spoilerText {
                    particles.mask { SpoilerTextMask(text: spoilerText) }
                } else {
                    backing
                        .opacity(isRevealed ? 0 : 1)
                        .animation(isRevealed && !reduceMotion ? revealAnimation : nil, value: isRevealed)
                    particles
                }
            }
            .contentShape(.rect)
        }
        .buttonStyle(CoverButtonStyle())
        .disabled(!revealsOnTap || scenePhase != .active)
        .allowsHitTesting(!isRevealed && revealsOnTap)
        .accessibilityLabel(revealLabel)
        .accessibilityHidden(isRevealed || !revealsOnTap)
        .onAppear { isVisible = true }
        .onDisappear { isVisible = false }
    }

    private var particles: some View {
        DustEmitterView(
            color: color,
            isRevealed: isRevealed,
            isActive: isVisible && scenePhase == .active && !reduceMotion,
            isAnimated: isAnimated,
            dissolves: revealAnimation != nil,
            isText: spoilerText != nil
        )
    }

    @ViewBuilder
    private var backing: some View {
        if reduceTransparency {
            background
        } else {
            Rectangle()
                .fill(.regularMaterial)
                .overlay { background.opacity(0.25) }
        }
    }
}

// Press feedback must not expose the content before the button activates.
private struct CoverButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
