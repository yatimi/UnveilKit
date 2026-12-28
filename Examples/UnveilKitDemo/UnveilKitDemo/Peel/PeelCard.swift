//
//  PeelCard.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI
import UnveilKit

struct PeelCard: View {
    let anchor: PeelAnchor
    let style: PeelStyle
    let material: PeelMaterial
    let restingLift: Double
    let colors: (Color, Color)
    let controlLayout: AnyLayout

    @State private var position = 0.0

    var body: some View {
        VStack(spacing: 14) {
            PeelRevealView(
                position: $position, style: style, anchor: anchor,
                revealLabel: Text("Reveal discount code")
            ) {
                VStack(spacing: 10) {
                    Text("20% OFF")
                        .font(.caption.bold())
                        .tracking(2)
                        .foregroundStyle(.mint)
                    Text(verbatim: "UNVEIL20")
                        .font(.system(.largeTitle, design: .monospaced, weight: .bold))
                        .minimumScaleFactor(0.55)
                        .lineLimit(1)
                        .foregroundStyle(.white)
                }
                .padding(24)
                .frame(maxWidth: .infinity, minHeight: 210)
                .background(Color(red: 0.065, green: 0.075, blue: 0.16))
            } cover: {
                PeelCover(startColor: colors.0, endColor: colors.1)
                    .overlay {
                        Label("Hold and peel", systemImage: "hand.draw.fill")
                            .font(.headline)
                            .foregroundStyle(.black)
                            .padding(20)
                    }
            }
            .peelMaterial(material)
            .peelRestingLift(restingLift)

            controlLayout {
                Slider(value: $position, in: 0...1) { Text("Peel position") }
                Button(
                    position == 1 ? "Reset" : "Reveal",
                    systemImage: position == 1 ? "arrow.counterclockwise" : "play.fill"
                ) {
                    position = position == 1 ? 0 : 1
                }
                .buttonStyle(.bordered)
            }
        }
    }
}
