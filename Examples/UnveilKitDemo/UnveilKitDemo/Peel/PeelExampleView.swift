//
//  PeelExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI

struct PeelExampleView: View {
    @State private var settings = PeelSettings()
    @State private var position = 0.0

    var body: some View {
        PlaygroundView(
            title: "Peel",
            wideControlsHeight: 180,
            source: settings.swiftExample(in:),
            restore: {
                settings = PeelSettings()
                position = 0
            }
        ) { height in
            PeelCard(settings: settings.normalized, height: height, position: $position)
        } controls: {
            PeelControls(settings: $settings)
        }
        .onChange(of: settings) { previous, current in
            if position == 1 && current.changesSticker(comparedTo: previous) { position = 0 }
        }
    }
}

#Preview { NavigationStack { PeelExampleView() } }
