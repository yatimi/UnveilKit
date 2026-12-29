//
//  PlaygroundSection.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct PlaygroundSection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title).font(.headline).accessibilityAddTraits(.isHeader)
            VStack(alignment: .leading, spacing: 12, content: content)
                .padding()
                .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 18))
        }
    }
}
