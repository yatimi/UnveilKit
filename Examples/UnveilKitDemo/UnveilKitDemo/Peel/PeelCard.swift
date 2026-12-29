//
//  PeelCard.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI
import UnveilKit

struct PeelCard: View {
    let settings: PeelSettings
    let height: CGFloat
    @Binding var position: Double

    var body: some View {
        let colors = settings.palette.colors
        PeelRevealView(
            position: $position, style: settings.style, anchor: settings.anchor,
            revealThreshold: settings.threshold, cornerRadius: settings.cornerRadius,
            revealAnimation: settings.animated ? .easeInOut(duration: 0.52) : nil,
            hapticsEnabled: settings.haptics, revealLabel: Text("Reveal discount code")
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
            .padding(16)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(Color(red: 0.065, green: 0.075, blue: 0.16))
        } cover: {
            PeelCover(startColor: colors.start.color, endColor: colors.end.color)
                .overlay {
                    Label("Hold and peel", systemImage: "hand.draw.fill")
                        .font(.headline)
                        .foregroundStyle(.black)
                        .multilineTextAlignment(.center)
                        .padding(16)
                }
        }
        .peelMaterial(settings.material)
        .peelRestingLift(settings.restingLift)

        VStack(alignment: .leading, spacing: 2) {
            let percent = positionLabel
            Text("Peel position · \(percent)")
                .font(.subheadline)
                .monospacedDigit()
                .accessibilityHidden(true)
            Slider(value: $position, in: 0...1) { Text("Peel position") }
                .accessibilityValue(percent)
        }
        actions
    }

    var actions: RevealActions {
        RevealActions(
            canReveal: position < 1, canReset: position > 0,
            reveal: { position = 1 }, reset: { position = 0 }
        )
    }

    // A continuous slider can be almost open while the cover still blocks interaction.
    private var positionLabel: Text {
        let format = FloatingPointFormatStyle<Double>.Percent().precision(.fractionLength(0))
        if position > 0 && position < 0.01 { return Text("<\(Text(0.01, format: format))") }
        if position < 1 && position > 0.99 { return Text(">\(Text(0.99, format: format))") }
        return Text(position, format: format)
    }
}
