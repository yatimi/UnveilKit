//
//  DustControls.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct DustControls: View {
    @Binding var settings: DustSettings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        PlaygroundSection(title: "Particles") {
            LabeledContent("Preset") {
                Picker("Preset", selection: $settings.preset) {
                    ForEach(DustSettings.Preset.allCases, id: \.self) { preset in
                        Text(preset.rawValue).tag(Optional(preset))
                    }
                    if settings.hasCustom {
                        Text("Custom").tag(DustSettings.Preset?.none)
                    }
                }
                .labelsHidden()
                .pickerStyle(.menu)
            }
            Divider()
            PercentageSlider(title: "Density", value: $settings.particles.density, range: 0.25...2, step: 0.05)
            Text("Large covers can reach the limit of 2,400 particles per second before 200%.")
                .font(.footnote)
                .foregroundStyle(.secondary)
            PercentageSlider(title: "Size", value: $settings.particles.sizeScale, range: 0.5...2, step: 0.05)
            PercentageSlider(title: "Size variation", value: $settings.particles.sizeVariation, range: 0...2, step: 0.05)
            PercentageSlider(title: "Drift speed", value: $settings.particles.driftSpeed, range: 0...3, step: 0.05)
            Group {
                if settings.hasCustom {
                    Text("Choose Custom to return to your settings after trying a preset.")
                } else {
                    Text("Move a slider to create a custom preset.")
                }
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }

        PlaygroundSection(title: "Colors") {
            ColorPicker("Particles", selection: $settings.color)
            ColorPicker("Background tint", selection: $settings.background)
        }

        PlaygroundSection(title: "Interaction") {
            Toggle("Tap to reveal", isOn: $settings.revealsOnTap)
            Divider()
            Toggle("Animate particles", isOn: $settings.animated)
            if reduceMotion {
                Text("Reduce Motion freezes the particles.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            } else if settings.animated && settings.particles.driftSpeed == 0 {
                Text("At zero drift, particles still appear and fade.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        }
    }
}
