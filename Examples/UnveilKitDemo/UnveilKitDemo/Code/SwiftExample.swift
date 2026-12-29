//
//  SwiftExample.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 29.12.2026.
//

import Foundation

struct SwiftExample: Identifiable {
    let id = UUID()
    let source: String

    // Dust and Ripple both use a Boolean binding and a standalone reveal button.
    static func tapReveal(_ effect: String, arguments: [String], cover: String? = nil) -> String {
        let parameters = arguments.joined(separator: ",\n").indentFollowingLines(by: 4)
        var card = """
        \(effect)RevealView(
            \(parameters)
        ) {
            Text("Free coffee")
                .font(.title.bold())
                .frame(maxWidth: .infinity, minHeight: 180)
        }
        """
        if let cover {
            card += " cover: {\n    \(cover.indentFollowingLines(by: 4))\n}"
        }
        return """
        import SwiftUI
        import UnveilKit

        struct \(effect)Example: View {
            @State private var revealed = false

            var body: some View {
                VStack(spacing: 16) {
                    \(card.indentFollowingLines(by: 12))
                    .clipShape(.rect(cornerRadius: 28))

                    Button(revealed ? "Reset" : "Reveal") {
                        revealed.toggle()
                    }
                }
                .padding()
            }
        }
        """
    }
}
