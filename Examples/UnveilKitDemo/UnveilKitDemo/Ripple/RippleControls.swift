//
//  RippleControls.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct RippleControls: View {
    @Binding var settings: RippleSettings
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        PlaygroundSection(title: "Appearance") {
            if dynamicTypeSize.isAccessibilitySize {
                Text("Style").accessibilityHidden(true)
            }
            Picker("Style", selection: $settings.style) {
                Text("Circle").tag(RippleStyle.circle)
                Text("Soft").tag(RippleStyle.soft)
                Text("Wave").tag(RippleStyle.wave)
            }
            .demoPickerStyle(for: dynamicTypeSize)
            Divider()
            PlaygroundMenu(title: "Cover", selection: $settings.finish, name: \.rawValue)
        }
        PlaygroundSection(title: "Interaction") {
            originControls
            Divider()
            let seconds = Text(settings.seconds, format: .number.precision(.fractionLength(2)))
            VStack(alignment: .leading, spacing: 4) {
                Text("Duration · \(seconds) s")
                    .monospacedDigit()
                    .accessibilityHidden(true)
                Slider(value: $settings.duration, in: 0...1.5, step: RippleSettings.sliderStep) { Text("Duration") }
                    .accessibilityValue(Text("\(seconds) seconds"))
                if reduceMotion {
                    Text("Reduce Motion skips the animation.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
            Divider()
            Toggle("Tap to reveal", isOn: $settings.revealsOnTap)
            Divider()
            Toggle("Haptics", isOn: $settings.haptics)
        }
    }

    private var originControls: some View {
        VStack(alignment: .leading, spacing: 8) {
            PlaygroundMenu(title: "Origin", selection: $settings.origin, name: \.rawValue)
            if settings.origin == .touch {
                Text(settings.revealsOnTap
                    ? "Tap the cover to choose the starting point. Reveal starts from the center."
                    : "With tapping off, Reveal starts from the center.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else if settings.origin == .custom {
                PercentageSlider(title: "Horizontal", value: $settings.x, step: RippleSettings.sliderStep)
                PercentageSlider(title: "Vertical", value: $settings.y, step: RippleSettings.sliderStep)
            }
        }
    }
}
