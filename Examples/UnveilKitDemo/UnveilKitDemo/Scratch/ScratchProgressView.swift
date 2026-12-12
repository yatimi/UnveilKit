//
//  ScratchProgressView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct ScratchProgressView: View {
    let progress: Double
    let isRevealed: Bool
    let threshold: Double?

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(isRevealed ? "Revealed" : "Revealing")
                Spacer()
                Text(progress, format: .percent.precision(.fractionLength(0))).monospacedDigit()
                    .accessibilityHidden(true)
            }
            .font(.headline)
            ProgressView(value: progress)
                .accessibilityLabel("Revealed area")
            Group {
                if let threshold {
                    Text("The card opens fully at \(threshold, format: .percent.precision(.fractionLength(0))).")
                } else {
                    Text("Automatic opening is off. Scratch freely or choose Reveal all.")
                }
            }
            .font(.footnote)
            .foregroundStyle(.secondary)
        }
    }
}
