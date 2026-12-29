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
            ExampleLabel(title: title, subtitle: subtitle, symbol: symbol, tint: tint)
        }
    }
}

struct ExampleLabel: View {
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    let title: LocalizedStringKey
    let subtitle: LocalizedStringKey
    let symbol: String
    let tint: Color

    var body: some View {
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 10))
            : AnyLayout(HStackLayout(spacing: 14))
        layout {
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
        .fixedSize(horizontal: false, vertical: true)
        .padding(.vertical, 6)
    }
}
