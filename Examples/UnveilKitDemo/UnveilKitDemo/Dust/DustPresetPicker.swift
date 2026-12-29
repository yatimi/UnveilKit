//
//  DustPresetPicker.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 27.12.2026.
//

import SwiftUI

struct DustPresetPicker: View {
    @Binding var selection: DustSettings.Preset
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        Picker("Particle preset", selection: $selection) {
            ForEach(DustSettings.Preset.allCases, id: \.self) { preset in
                Text(preset.rawValue).tag(preset)
            }
        }
        .demoPickerStyle(for: dynamicTypeSize)
    }
}
