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
                Section {
                    playground("Scratch", "Brush, cover and opening threshold", "hand.draw.fill", .indigo) {
                        ScratchDemoView()
                    }
                    playground("Dust", "Particle density, color and motion", "aqi.medium", .purple) {
                        DustExampleView()
                    }
                    playground("Peel", "Sticker material, curl and position", "square.on.square", .teal) {
                        PeelExampleView()
                    }
                    playground("Ripple", "Wave style, origin and duration", "water.waves", .blue) {
                        RippleExampleView()
                    }
                } header: {
                    Text("Playgrounds")
                } footer: {
                    Text("Customize an effect, then open Code to copy a SwiftUI example.")
                }

                Section("Examples") {
                    ExampleLink("Metallic foil", "Scratch a reflective surface", "sparkles", .orange) {
                        FoilExampleView()
                    }
                    ExampleLink("Story spoiler", "Tap or scratch to reveal text", "text.bubble.fill", .pink) {
                        SpoilerExampleView()
                    }
                    ExampleLink("Hidden artwork", "Scratch without automatic opening", "mountain.2.fill", .teal) {
                        ArtworkExampleView()
                    }
                    ExampleLink("Hidden message", "Reveal text through dust particles", "envelope.fill", .blue) {
                        MessageExampleView()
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
