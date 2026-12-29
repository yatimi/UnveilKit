//
//  ScratchControlsView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct ScratchControlsView: View {
    @Binding var settings: ScratchSettings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        PlaygroundSection(title: "Brush") {
            PointSlider(title: "Radius", value: $settings.brushRadius, range: 12...48)
            Text("Tap for one mark or hold and drag to scratch. A new radius applies to your next stroke.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }

        PlaygroundSection(title: "Cover") {
            PlaygroundMenu(title: "Finish", selection: $settings.cover.finish, name: \.rawValue)
            switch settings.cover.finish {
            case .solid:
                ColorPicker("Color", selection: $settings.cover.solidColor, supportsOpacity: false)
            case .gradient:
                ColorPicker("Start color", selection: $settings.cover.startColor, supportsOpacity: false)
                ColorPicker("End color", selection: $settings.cover.endColor, supportsOpacity: false)
            case .foil:
                ColorPicker("Tint", selection: $settings.cover.foilTint, supportsOpacity: false)
                Toggle("Animate reflection", isOn: $settings.cover.reflection)
                if reduceMotion && settings.cover.reflection {
                    Text("Reduce Motion pauses the reflection.")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
            }
        }

        PlaygroundSection(title: "Interaction") {
            Toggle("Automatic opening", isOn: $settings.automatic)
            if settings.automatic {
                PercentageSlider(title: "Open at", value: $settings.threshold, range: 0.1...1, step: 0.05)
                Text("The card opens as soon as progress reaches the threshold, even if you just lowered it.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else {
                Text("Even at 100%, choose Reveal to interact with the content.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Divider()
            Toggle("Animate opening", isOn: $settings.animated)
            if reduceMotion && settings.animated {
                Text("Reduce Motion skips the animation.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Divider()
            Toggle("Haptics", isOn: $settings.haptics)
        }
    }
}
