//
//  ScratchCard.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct ScratchCard: View {
    @Binding var card: ScratchState
    let settings: ScratchSettings
    let height: CGFloat
    @State private var progress = 0.0

    var body: some View {
        VStack(spacing: 12) {
            ScratchRevealView(
                state: $card,
                brushRadius: CGFloat(settings.radiusInPoints),
                completion: settings.completion,
                revealAnimation: settings.animated ? .easeOut(duration: 0.25) : nil,
                hapticsEnabled: settings.haptics,
                revealLabel: Text("Reveal reward"),
                onProgressChange: { progress = $0 }
            ) {
                Text("Free coffee")
                    .font(.largeTitle.bold())
                    .multilineTextAlignment(.center)
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity, minHeight: height)
                    .background(.indigo.gradient)
            } cover: {
                ScratchCoverView(cover: settings.cover)
            }
            .clipShape(.rect(cornerRadius: 28))
            .accessibilityElement(children: .contain)

            ScratchProgressView(progress: progress, isRevealed: card.isRevealed, completion: settings.completion)
            actions
        }
    }

    var actions: RevealActions {
        // Coverage is approximate. Even a zero reading can have marks to clear.
        RevealActions(
            canReveal: !card.isRevealed, canReset: true,
            reveal: { card.reveal() }, reset: { card.reset() }
        )
    }
}
