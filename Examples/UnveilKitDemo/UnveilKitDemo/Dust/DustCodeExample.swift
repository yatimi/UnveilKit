//
//  DustCodeExample.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

extension DustSettings {
    func swiftExample(in environment: EnvironmentValues) -> String {
        var arguments = ["isRevealed: $revealed"]
        if !revealsOnTap { arguments.append("revealsOnTap: false") }
        let defaults = DustSettings()
        if let tint = color.swiftExpression(unless: defaults.color, in: environment) {
            arguments.append("color: \(tint)")
        }
        if let tint = background.swiftExpression(unless: defaults.background, in: environment) {
            arguments.append("background: \(tint)")
        }
        if let particleExpression { arguments.append("particles: \(particleExpression)") }
        if !animated { arguments.append("isAnimated: false") }
        arguments.append(#"revealLabel: Text("Reveal reward")"#)

        return SwiftExample.tapReveal("Dust", arguments: arguments)
    }

    private var particleExpression: String? {
        switch preset {
        case .standard: return nil
        case .subtle: return ".subtle"
        case .dense: return ".dense"
        case nil:
            var fields: [String] = []
            if particles.density != 1 { fields.append("density: \(particles.density)") }
            if particles.sizeScale != 1 { fields.append("sizeScale: \(particles.sizeScale)") }
            if particles.driftSpeed != 1 { fields.append("driftSpeed: \(particles.driftSpeed)") }
            if particles.sizeVariation != 1 { fields.append("sizeVariation: \(particles.sizeVariation)") }
            return """
            DustParticleConfiguration(
                \(fields.joined(separator: ",\n    "))
            )
            """
        }
    }
}
