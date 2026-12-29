//
//  ScratchCodeExample.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

extension ScratchSettings {
    func swiftExample(in environment: EnvironmentValues) -> String {
        var arguments = ["state: $card"]
        let radius = radiusInPoints
        if radius != 24 { arguments.append("brushRadius: \(radius)") }
        if case let .automatic(threshold) = completion {
            arguments.append("completion: .automatic(threshold: \(threshold))")
        }
        if !animated { arguments.append("revealAnimation: nil") }
        if haptics { arguments.append("hapticsEnabled: true") }
        arguments.append(#"revealLabel: Text("Reveal reward")"#)
        arguments.append("onProgressChange: { progress = $0 }")

        let parameters = arguments.joined(separator: ",\n").indentFollowingLines(by: 16)
        let background = cover.expression(in: environment).indentFollowingLines(by: 16)
        return """
        import SwiftUI
        import UnveilKit

        struct ScratchExample: View {
            @State private var card = ScratchState()
            @State private var progress = 0.0

            var body: some View {
                VStack(spacing: 16) {
                    ScratchRevealView(
                        \(parameters)
                    ) {
                        Text("Free coffee")
                            .font(.largeTitle.bold())
                            .multilineTextAlignment(.center)
                            .foregroundStyle(.white)
                            .padding()
                            .frame(maxWidth: .infinity, minHeight: 180)
                            .background(.indigo.gradient)
                    } cover: {
                        \(background)
                            .overlay {
                                Label("Scratch here", systemImage: "hand.draw.fill")
                                    .font(.headline)
                                    .foregroundStyle(.white)
                                    .multilineTextAlignment(.center)
                                    .padding(.horizontal, 18)
                                    .padding(.vertical, 12)
                                    .background(.black.opacity(0.75), in: .rect(cornerRadius: 24))
                                    .padding()
                            }
                    }
                    .clipShape(.rect(cornerRadius: 28))

                    ProgressView(card.isRevealed ? "Revealed" : "Scratched area", value: progress)
                    Button("Reveal") { card.reveal() }
                        .disabled(card.isRevealed)
                    Button("Reset") { card.reset() }
                }
                .padding()
            }
        }
        """
    }
}

private extension ScratchSettings.Cover {
    func expression(in environment: EnvironmentValues) -> String {
        switch finish {
        case .solid:
            return solidColor.swiftExpression(unless: .mint, in: environment) ?? "Color.mint"
        case .gradient:
            let first = startColor.swiftExpression(unless: Self.start.color, in: environment) ?? Self.start.expression
            let last = endColor.swiftExpression(unless: Self.end.color, in: environment) ?? Self.end.expression
            let colors = [first, last].joined(separator: ",\n").indentFollowingLines(by: 8)
            return """
            LinearGradient(
                colors: [
                    \(colors)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            """
        case .foil:
            var fields: [String] = []
            if let tint = foilTint.swiftExpression(unless: .gray, in: environment) {
                fields.append("tint: \(tint)")
            }
            if reflection { fields.append("isAnimated: true") }
            guard !fields.isEmpty else { return "FoilCover()" }
            let parameters = fields.joined(separator: ",\n").indentFollowingLines(by: 4)
            return """
            FoilCover(
                \(parameters)
            )
            """
        }
    }
}
