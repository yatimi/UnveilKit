//
//  ScratchDemoView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI
import UnveilKit

struct ScratchDemoView: View {
    @State private var card = ScratchState()
    @State private var progress = 0.0
    @State private var brushRadius = 24.0
    @State private var automaticReveal = true
    @State private var threshold = 0.65
    @State private var animatedReveal = true
    @State private var hapticsEnabled = false

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            ScratchRevealView(
                state: $card,
                brushRadius: brushRadius,
                completion: automaticReveal ? .automatic(threshold: threshold) : .manual,
                revealAnimation: animatedReveal ? .easeOut(duration: 0.25) : nil,
                hapticsEnabled: hapticsEnabled,
                onProgressChange: { progress = $0 }
            ) {
                ScratchRewardView()
            } cover: {
                ScratchCoverView()
            }
            .clipShape(.rect(cornerRadius: 28))
            .accessibilityElement(children: .contain)
            ScratchProgressView(
                progress: progress,
                isRevealed: card.isRevealed,
                threshold: automaticReveal ? threshold : nil
            )
            ScratchControlsView(brushRadius: $brushRadius, card: $card)
            ScratchSettingsView(
                automaticReveal: $automaticReveal,
                threshold: $threshold,
                animatedReveal: $animatedReveal,
                hapticsEnabled: $hapticsEnabled
            )
        }
    }
}
