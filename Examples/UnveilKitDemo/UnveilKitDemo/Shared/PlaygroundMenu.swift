//
//  PlaygroundMenu.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct PlaygroundMenu<Choice: CaseIterable & Hashable>: View {
    let title: LocalizedStringKey
    @Binding var selection: Choice
    let name: KeyPath<Choice, String>
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        let value = selection[keyPath: name]
        let layout = dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
        return layout {
            Text(title).accessibilityHidden(true)
            if !dynamicTypeSize.isAccessibilitySize { Spacer() }
            Menu {
                Picker(title, selection: $selection) {
                    ForEach(Array(Choice.allCases), id: \.self) { choice in
                        Text(choice[keyPath: name]).tag(choice)
                    }
                }
            } label: {
                HStack {
                    Text(value)
                    Image(systemName: "chevron.up.chevron.down").font(.caption)
                }
                .fixedSize(horizontal: false, vertical: true)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(.rect)
            }
            .accessibilityLabel(Text(title))
            .accessibilityValue(Text(value))
        }
    }
}
