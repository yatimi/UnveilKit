//
//  PlaygroundView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct PlaygroundView<Preview: View, Controls: View>: View {
    let title: LocalizedStringKey
    var wideControlsHeight: CGFloat = 120
    let source: (EnvironmentValues) -> String
    let restore: () -> Void
    @ViewBuilder let preview: (CGFloat) -> Preview
    @ViewBuilder let controls: () -> Controls

    @State private var example: SwiftExample?
    @Environment(\.self) private var environment

    @ScaledMetric(relativeTo: .headline) private var accessibleHeight: CGFloat = 150

    var body: some View {
        GeometryReader { geometry in
            let size = geometry.size
            let wide = size.width >= 740
            let wideHeight = min(320, size.height * 0.52, size.height - wideControlsHeight)
            // Keep the entire preview scrollable when the actions would fall below the window.
            if environment.dynamicTypeSize.isAccessibilitySize || (wide ? wideHeight < 120 : size.height < 500) {
                ScrollView {
                    VStack(spacing: 20) {
                        previewPanel(max(220, accessibleHeight))
                        settingsPanel
                    }
                    .padding(20)
                    .frame(maxWidth: 560)
                    .frame(maxWidth: .infinity)
                }
            } else {
                let layout = wide ? AnyLayout(HStackLayout()) : AnyLayout(VStackLayout())
                layout {
                    previewPanel(wide ? wideHeight : min(240, size.height * 0.32))
                        .padding([.horizontal, .top], 20)
                    ScrollView {
                        settingsPanel.padding(20)
                    }
                }
                .frame(maxWidth: wide ? 1080 : 560)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            Button("Code") {
                example = SwiftExample(source: source(environment))
            }
        }
        .sheet(item: $example) { example in
            SwiftCodeView(example: example)
        }
    }

    private func previewPanel(_ height: CGFloat) -> some View {
        VStack(spacing: 12) { preview(height) }
    }

    private var settingsPanel: some View {
        VStack(alignment: .leading, spacing: 20) {
            controls()
            Button(action: restore) {
                Label("Restore Defaults", systemImage: "arrow.counterclockwise")
                    .frame(maxWidth: .infinity, minHeight: 44)
                    .contentShape(.rect)
            }
        }
    }
}
