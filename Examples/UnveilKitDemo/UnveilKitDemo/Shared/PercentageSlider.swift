//
//  PercentageSlider.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct PercentageSlider: View {
    let title: LocalizedStringKey
    @Binding var value: Double
    var range: ClosedRange<Double> = 0...1
    let step: Double

    var body: some View {
        let percent = Text(value, format: .percent.precision(.fractionLength(0)))
        VStack(alignment: .leading, spacing: 4) {
            Text("\(Text(title)) · \(percent)")
                .monospacedDigit()
                .accessibilityHidden(true)
            Slider(value: $value, in: range, step: step) { Text(title) }
                .accessibilityValue(percent)
        }
    }
}
