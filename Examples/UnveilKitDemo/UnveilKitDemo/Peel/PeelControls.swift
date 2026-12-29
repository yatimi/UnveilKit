//
//  PeelControls.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct PeelControls: View {
    @Binding var settings: PeelSettings
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        PlaygroundSection(title: "Appearance") {
            if dynamicTypeSize.isAccessibilitySize {
                Text("Bend").accessibilityHidden(true)
            }
            Picker("Bend", selection: $settings.curled) {
                Text("Fold").tag(false)
                Text("Curl").tag(true)
            }
            .demoPickerStyle(for: dynamicTypeSize)
            if settings.curled {
                PointSlider(title: "Curl radius", value: $settings.radius, range: 6...32)
            }
            Divider()
            PlaygroundMenu(title: "Palette", selection: $settings.palette, name: \.rawValue)
            PointSlider(title: "Corner radius", value: $settings.cornerRadius, range: 0...48)
        }

        PlaygroundSection(title: "Material") {
            PeelMaterialControls(settings: $settings)
        }

        PlaygroundSection(title: "Interaction") {
            PlaygroundMenu(title: "Pull from", selection: $settings.anchor, name: \.title)
            VStack(alignment: .leading, spacing: 4) {
                PercentageSlider(title: "Reveal threshold", value: $settings.threshold, range: 0.01...1, step: 0.01)
                Text("Release after pulling this far to open. A drag starts after 24 points.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Divider()
            Toggle("Animate opening and reset", isOn: $settings.animated)
            if reduceMotion {
                Text("Reduce Motion skips the animation.").font(.footnote).foregroundStyle(.secondary)
            }
            Divider()
            Toggle("Haptics", isOn: $settings.haptics)
        }
    }
}

private extension PeelAnchor {
    var title: String {
        switch self {
        case .automatic: "Nearest corner"
        case .topLeft: "Top left"
        case .topRight: "Top right"
        case .bottomLeft: "Bottom left"
        case .bottomRight: "Bottom right"
        case .left: "Left edge"
        case .right: "Right edge"
        case .top: "Top edge"
        case .bottom: "Bottom edge"
        @unknown default: "Other"
        }
    }
}
