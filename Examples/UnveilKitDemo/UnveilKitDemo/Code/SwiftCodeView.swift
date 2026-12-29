//
//  SwiftCodeView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UIKit

struct SwiftCodeView: View {
    let example: SwiftExample
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @Environment(\.dismiss) private var dismiss
    @State private var lastCopy: Date?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Use the same version of UnveilKit as this demo. Replace the sample content with your own.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    ScrollView(.horizontal) {
                        Text(verbatim: example.source)
                            .font(.system(.footnote, design: .monospaced))
                            .textSelection(.enabled)
                            .fixedSize()
                            .padding()
                    }
                    .environment(\.layoutDirection, .leftToRight)
                    .background(Color(.secondarySystemGroupedBackground), in: .rect(cornerRadius: 16))
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Swift Code")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { dismiss() }
                }
            }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                copyButton
                    .padding()
                    .background(.bar)
            }
        }
    }

    private var copyButton: some View {
        Button {
            example.copy(to: .general)
            lastCopy = .now
            AccessibilityNotification.Announcement("Code copied").post()
        } label: {
            Group {
                if dynamicTypeSize.isAccessibilitySize {
                    Text(lastCopy == nil ? "Copy" : "Copied")
                } else {
                    Label(lastCopy == nil ? "Copy Code" : "Copied", systemImage: lastCopy == nil ? "doc.on.doc" : "checkmark")
                }
            }
            .frame(maxWidth: .infinity, minHeight: 32)
        }
        .accessibilityLabel(lastCopy == nil ? "Copy Code" : "Copied")
        .buttonStyle(.borderedProminent)
        .controlSize(.large)
        .task(id: lastCopy) {
            guard lastCopy != nil else { return }
            try? await Task.sleep(for: .seconds(2))
            if !Task.isCancelled { lastCopy = nil }
        }
    }
}

extension SwiftExample {
    @MainActor
    func copy(to pasteboard: UIPasteboard) {
        pasteboard.string = source
    }
}
