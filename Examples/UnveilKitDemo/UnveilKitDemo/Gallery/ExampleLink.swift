//
//  ExampleLink.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct ExampleLink<Example: View>: View {
    private let title: LocalizedStringKey
    private let subtitle: LocalizedStringKey
    private let symbol: String
    private let tint: Color
    private let example: () -> Example

    init(
        _ title: LocalizedStringKey,
        _ subtitle: LocalizedStringKey,
        _ symbol: String,
        _ tint: Color,
        @ViewBuilder example: @escaping () -> Example
    ) {
        self.title = title
        self.subtitle = subtitle
        self.symbol = symbol
        self.tint = tint
        self.example = example
    }

    var body: some View {
        NavigationLink {
            ScrollView {
                example()
                    .frame(maxWidth: 520, alignment: .leading)
                    .padding(20)
                    .frame(maxWidth: .infinity)
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
        } label: {
            HStack(spacing: 14) {
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(tint.gradient, in: .rect(cornerRadius: 12))
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 3) {
                    Text(title).font(.headline)
                    Text(subtitle).font(.subheadline).foregroundStyle(.secondary)
                }
            }
            .padding(.vertical, 6)
        }
    }
}
