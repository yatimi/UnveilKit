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
    @State private var settings = ScratchSettings()

    var body: some View {
        PlaygroundView(
            title: "Scratch",
            wideControlsHeight: 180,
            source: settings.swiftExample(in:),
            restore: {
                settings = ScratchSettings()
                card.reset()
            }
        ) { height in
            ScratchCard(card: $card, settings: settings, height: height)
        } controls: {
            ScratchControlsView(settings: $settings)
        }
        .onChange(of: settings.cover) {
            if card.isRevealed { card.reset() }
        }
    }
}

#Preview { NavigationStack { ScratchDemoView() } }
