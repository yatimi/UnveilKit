//
//  GalleryView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct GalleryView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Scratch") {
                    ExampleLink("Scratch card", "Brush size and progress", "hand.draw.fill", .indigo) {
                        ScratchDemoView()
                    }
                    ExampleLink("Metallic foil", "Tint and reflection", "sparkles", .orange) {
                        FoilExampleView()
                    }
                    ExampleLink("Story spoiler", "Tap or scratch", "text.bubble.fill", .pink) {
                        SpoilerExampleView()
                    }
                    ExampleLink("Hidden artwork", "Manual reveal", "mountain.2.fill", .teal) {
                        ArtworkExampleView()
                    }
                }
                Section("Dust") {
                    ExampleLink("Dust particles", "Tap to reveal", "aqi.medium", .purple) {
                        DustExampleView()
                    }
                    ExampleLink("Hidden message", "Tap the text", "envelope.fill", .blue) {
                        MessageExampleView()
                    }
                }
                Section("Peel") {
                    ExampleLink("Peel sticker", "Fold, curl and adjust the finish", "square.on.square", .mint) {
                        PeelExampleView()
                    }
                }
                Section("Ripple") {
                    ExampleLink("Ripple reveal", "Tap to reveal a landscape", "water.waves", .blue) {
                        RippleExampleView()
                    }
                }
            }
            .navigationTitle("UnveilKit")
        }
    }
}

#Preview { GalleryView() }
