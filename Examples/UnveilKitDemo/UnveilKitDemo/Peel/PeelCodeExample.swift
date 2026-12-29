//
//  PeelCodeExample.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

extension PeelSettings {
    func swiftExample(in environment: EnvironmentValues) -> String {
        normalized.makeExample(in: environment)
    }

    private func makeExample(in environment: EnvironmentValues) -> String {
        var arguments = ["position: $position"]
        if !curled {
            arguments.append("style: .fold")
        } else if radius != 16 {
            arguments.append("style: .curl(radius: \(Int(radius)))")
        }
        if anchor != .automatic {
            arguments.append("anchor: .\(anchor.swiftName)")
        }
        if threshold != 0.38 {
            arguments.append("revealThreshold: \(threshold)")
        }
        if cornerRadius != 24 {
            arguments.append("cornerRadius: \(Int(cornerRadius))")
        }
        if !animated { arguments.append("revealAnimation: nil") }
        if haptics { arguments.append("hapticsEnabled: true") }
        arguments.append(#"revealLabel: Text("Reveal discount code")"#)

        var sticker = """
        PeelRevealView(
            \(arguments.joined(separator: ",\n    "))
        ) {
            Text("UNVEIL20")
                .font(.title.monospaced())
                .frame(maxWidth: .infinity, minHeight: 180)
        }
        """
        if palette != .sunrise {
            let colors = palette.colors
            sticker += " cover: {\n" + """
                PeelCover(
                    startColor: \(colors.start.expression),
                    endColor: \(colors.end.expression)
                )
            }
            """
        }
        if let materialExpression = materialExpression(in: environment) {
            sticker += "\n.peelMaterial(\(materialExpression))"
        }
        if restingLift != 1 {
            sticker += "\n.peelRestingLift(\(restingLift))"
        }

        return """
        import SwiftUI
        import UnveilKit

        struct PeelExample: View {
            @State private var position = 0.0

            var body: some View {
                VStack(spacing: 16) {
                    \(sticker.indentFollowingLines(by: 12))

                    Slider(value: $position, in: 0...1) {
                        Text("Peel position")
                    }

                    Button("Reveal") { position = 1 }
                        .disabled(position == 1)
                    Button("Reset") { position = 0 }
                        .disabled(position == 0)
                }
                .padding()
            }
        }
        """
    }

    private func materialExpression(in environment: EnvironmentValues) -> String? {
        let tint = material.backTint.swiftExpression(unless: .white, in: environment)
        if tint == nil, material.shadowIntensity == 1 {
            if material.highlightIntensity == 1 { return nil }
            if material.highlightIntensity == 0 { return ".matte" }
        }

        var fields: [String] = []
        if let tint {
            fields.append("backTint: \(tint.indentFollowingLines(by: 8))")
        }
        if material.shadowIntensity != 1 {
            fields.append("shadowIntensity: \(material.shadowIntensity)")
        }
        if material.highlightIntensity != 1 {
            fields.append("highlightIntensity: \(material.highlightIntensity)")
        }
        return """

            PeelMaterial(
                \(fields.joined(separator: ",\n        "))
            )

        """
    }
}

private extension PeelAnchor {
    var swiftName: String {
        switch self {
        case .automatic: "automatic"
        case .topLeft: "topLeft"
        case .topRight: "topRight"
        case .bottomLeft: "bottomLeft"
        case .bottomRight: "bottomRight"
        case .top: "top"
        case .bottom: "bottom"
        case .left: "left"
        case .right: "right"
        @unknown default: "automatic"
        }
    }
}
