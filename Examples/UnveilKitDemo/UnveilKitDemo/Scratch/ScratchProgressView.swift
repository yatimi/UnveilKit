//
//  ScratchProgressView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI
import UnveilKit

struct ScratchProgressView: View {
    let progress: Double
    let isRevealed: Bool
    let completion: ScratchRevealCompletion

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            ViewThatFits(in: .horizontal) {
                HStack {
                    status
                    Spacer()
                    amount
                }
                VStack(alignment: .leading) {
                    status
                    amount
                }
            }
            .font(.subheadline.weight(.medium))
            ProgressView(value: progress)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(isRevealed ? "Revealed" : "Scratched area")
        .accessibilityValue(accessibleValue)
    }

    private var accessibleValue: Text {
        if isRevealed { return Text("100%") }
        let value = progress > 0 && progress < 0.01 ? Text("Less than 1%") : percentage
        return Text("\(value). \(status)")
    }

    private var percentage: Text {
        Text(progress, format: .percent.precision(.fractionLength(0)).rounded(rule: .down))
    }

    private var amount: some View {
        Group {
            if progress > 0 && progress < 0.01 {
                Text("<1%")
            } else {
                percentage
            }
        }
        .monospacedDigit()
    }

    private var status: Text {
        if isRevealed { return Text("Revealed") }
        if case let .automatic(threshold) = completion {
            return Text("Opens at \(threshold, format: .percent.precision(.fractionLength(0)))")
        }
        return progress == 1 ? Text("Choose Reveal to finish") : Text("Manual reveal")
    }
}
