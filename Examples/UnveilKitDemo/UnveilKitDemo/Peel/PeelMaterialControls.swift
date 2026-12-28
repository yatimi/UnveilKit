//
//  PeelMaterialControls.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct PeelMaterialControls: View {
    @Binding var material: PeelMaterial
    @Binding var restingLift: Double
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("Finish", selection: $material.isGlossy) {
                Text("Glossy").tag(true)
                Text("Matte").tag(false)
            }
            .demoPickerStyle(for: dynamicTypeSize)

            ColorPicker("Back tint", selection: $material.backTint)
            Grid(alignment: .leading, verticalSpacing: 12) {
                slider("Shadows", value: $material.shadowIntensity, maximum: 2)
                slider("Highlights", value: $material.highlightIntensity, maximum: 2)
                slider("Resting lift", value: $restingLift, maximum: 1)
            }
        }
    }

    @ViewBuilder
    private func slider(_ label: LocalizedStringKey, value: Binding<Double>, maximum: Double) -> some View {
        let percentage = Text(value.wrappedValue, format: .percent.precision(.fractionLength(0)))
        let control = Slider(value: value, in: 0...maximum, step: 0.05) { Text(label) }
            .accessibilityValue(percentage)
        let readout = percentage.monospacedDigit().foregroundStyle(.secondary).accessibilityHidden(true)
        if dynamicTypeSize.isAccessibilitySize {
            VStack(alignment: .leading) {
                Text(label).accessibilityHidden(true)
                control
                readout
            }
        } else {
            GridRow {
                Text(label).accessibilityHidden(true)
                control
                // Reserve the widest percentage so dragging never changes the track length.
                Text(maximum, format: .percent)
                    .monospacedDigit()
                    .hidden()
                    .overlay(alignment: .trailing) { readout }
            }
        }
    }
}

private extension PeelMaterial {
    // Keep the finish in sync with the slider while preserving tint and shadows.
    var isGlossy: Bool {
        get { highlightIntensity > 0 }
        set { highlightIntensity = newValue ? Self.glossy.highlightIntensity : Self.matte.highlightIntensity }
    }
}
