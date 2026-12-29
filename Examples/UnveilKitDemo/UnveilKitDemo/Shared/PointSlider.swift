//
//  PointSlider.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct PointSlider: View {
    let title: LocalizedStringKey
    @Binding var value: Double
    let range: ClosedRange<Double>

    var body: some View {
        let points = Int(value.rounded())
        VStack(alignment: .leading, spacing: 4) {
            Text("\(Text(title)) · \(points) pt")
                .monospacedDigit()
                .accessibilityHidden(true)
            Slider(value: $value, in: range, step: 1) { Text(title) }
                .accessibilityValue(Text("\(points) points"))
        }
    }
}
