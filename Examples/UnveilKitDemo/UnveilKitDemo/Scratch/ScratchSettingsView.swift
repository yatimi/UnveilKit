//
//  ScratchSettingsView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 10.12.2026.
//

import SwiftUI

struct ScratchSettingsView: View {
    @Binding var automaticReveal: Bool
    @Binding var threshold: Double
    @Binding var animatedReveal: Bool
    @Binding var hapticsEnabled: Bool

    var body: some View {
        DisclosureGroup("Reveal settings") {
            VStack(alignment: .leading, spacing: 16) {
                Toggle("Automatic opening", isOn: $automaticReveal)
                if automaticReveal {
                    HStack {
                        Text("Open at")
                        Spacer()
                        Text(threshold, format: .percent.precision(.fractionLength(0)))
                            .monospacedDigit()
                    }
                    Slider(value: $threshold, in: 0.1...1, step: 0.05) {
                        Text("Opening threshold")
                    }
                    .accessibilityValue(Text(threshold, format: .percent.precision(.fractionLength(0))))
                }
                Toggle("Animate opening", isOn: $animatedReveal)
                Toggle("Haptic feedback", isOn: $hapticsEnabled)
                Text("Animation respects Reduce Motion. Haptics require a supported device.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            .padding(.top, 12)
        }
    }
}
