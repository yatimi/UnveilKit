//
//  PeelMaterialControls.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct PeelMaterialControls: View {
    @Binding var settings: PeelSettings
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            if dynamicTypeSize.isAccessibilitySize {
                Text("Finish").accessibilityHidden(true)
            }
            Picker("Finish", selection: $settings.isGlossy) {
                Text("Glossy").tag(true)
                Text("Matte").tag(false)
            }
            .demoPickerStyle(for: dynamicTypeSize)

            ColorPicker("Back tint", selection: $settings.material.backTint)
            PercentageSlider(title: "Shadows", value: $settings.material.shadowIntensity, range: 0...2, step: 0.05)
            PercentageSlider(title: "Highlights", value: $settings.highlights, range: 0...2, step: 0.05)
            PercentageSlider(title: "Resting lift", value: $settings.restingLift, step: 0.05)
            Text("Resting lift sets the initial bend when peel position is 0%.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
    }
}
