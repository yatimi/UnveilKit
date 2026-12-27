//
//  DustPresetPicker.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 27.12.2026.
//

import SwiftUI
import UnveilKit

struct DustPresetPicker: View {
    enum Preset: String, CaseIterable {
        case subtle = "Subtle"
        case standard = "Standard"
        case dense = "Dense"

        var particles: DustParticleConfiguration {
            switch self {
            case .subtle: .subtle
            case .standard: .standard
            case .dense: .dense
            }
        }
    }

    @Binding var selection: Preset
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize {
            picker.pickerStyle(.menu)
        } else {
            picker.pickerStyle(.segmented)
        }
    }

    private var picker: some View {
        Picker("Particle preset", selection: $selection) {
            ForEach(Preset.allCases, id: \.self) { preset in
                Text(preset.rawValue).tag(preset)
            }
        }
    }
}
