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
    let particles: DustParticleConfiguration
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
                    particleField.mask { SpoilerTextMask(text: spoilerText) }
                } else {
                    DustBacking(tint: background, reduceTransparency: reduceTransparency)
                        .opacity(isRevealed ? 0 : 1)
                        .animation(isRevealed && !reduceMotion ? revealAnimation : nil, value: isRevealed)
                    particleField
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

    private var particleField: some View {
        DustEmitterView(
            color: color,
            particles: particles,
            isRevealed: isRevealed,
            isActive: isVisible && scenePhase == .active && !reduceMotion,
            isAnimated: isAnimated,
            dissolves: revealAnimation != nil,
            isText: spoilerText != nil
        )
    }
}

// Press feedback must not expose the content before the button activates.
private struct CoverButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
    }
}
