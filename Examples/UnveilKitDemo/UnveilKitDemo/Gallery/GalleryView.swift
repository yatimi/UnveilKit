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
                    playground("Scratch", "Brush, cover and opening threshold", "hand.draw.fill", .indigo) {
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
                    playground("Dust", "Particle density, color and motion", "aqi.medium", .purple) {
                        DustExampleView()
                    }
                    ExampleLink("Hidden message", "Tap the text", "envelope.fill", .blue) {
                        MessageExampleView()
                    }
                }
                Section("Peel") {
                    playground("Peel", "Sticker material, curl and position", "square.on.square", .teal) {
                        PeelExampleView()
                    }
                }
                Section("Ripple") {
                    playground("Ripple", "Wave style, origin and duration", "water.waves", .blue) {
                        RippleExampleView()
                    }
                }
            }
            .navigationTitle("UnveilKit")
        }
    }

    private func playground<Destination: View>(
        _ title: LocalizedStringKey,
        _ subtitle: LocalizedStringKey,
        _ symbol: String,
        _ tint: Color,
        @ViewBuilder destination: @escaping () -> Destination
    ) -> some View {
        NavigationLink {
            destination()
        } label: {
            ExampleLabel(title: title, subtitle: subtitle, symbol: symbol, tint: tint)
        }
    }
}

#Preview { GalleryView() }
