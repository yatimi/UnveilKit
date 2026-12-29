//
//  DemoRGB.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct DemoRGB {
    let red: Double
    let green: Double
    let blue: Double

    var color: Color { Color(red: red, green: green, blue: blue) }
    var expression: String { "Color(red: \(red), green: \(green), blue: \(blue))" }
}

extension Color {
    // Preserve extended gamut and opacity in the same space as Color.Resolved.
    func swiftExpression(unless defaultColor: Color, in environment: EnvironmentValues) -> String? {
        let color = resolve(in: environment)
        let reference = defaultColor.resolve(in: environment)
        // UIKit white can resolve to 1.0000002 after conversion to linear sRGB.
        let tolerance = 2 * Float.ulpOfOne
        if color.opacity == reference.opacity,
           abs(color.linearRed - reference.linearRed) <= tolerance,
           abs(color.linearGreen - reference.linearGreen) <= tolerance,
           abs(color.linearBlue - reference.linearBlue) <= tolerance {
            return nil
        }
        return """
        Color(
            .sRGBLinear,
            red: \(color.linearRed), green: \(color.linearGreen),
            blue: \(color.linearBlue), opacity: \(color.opacity)
        )
        """
    }
}
