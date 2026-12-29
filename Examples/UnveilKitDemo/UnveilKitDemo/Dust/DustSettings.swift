//
//  DustSettings.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct DustSettings: Equatable {
    enum Preset: String, CaseIterable {
        case subtle = "Subtle"
        case standard = "Standard"
        case dense = "Dense"

        var particles: DustParticleConfiguration {
            switch self {
            case .subtle: .subtle
            case .standard: .standard
            case .dense: .dense
            }
        }
    }

    var color = Color.white
    var background = Color(white: 0.14)
    var animated = true
    var revealsOnTap = true

    private var savedCustom: DustParticleConfiguration?

    var hasCustom: Bool { savedCustom != nil || preset == nil }

    var particles = DustParticleConfiguration.standard {
        didSet {
            // Slider steps can land just above or below a preset value.
            func rounded(_ value: Double) -> Double { (value * 100).rounded() / 100 }
            particles = DustParticleConfiguration(
                density: rounded(particles.density),
                sizeScale: rounded(particles.sizeScale),
                driftSpeed: rounded(particles.driftSpeed),
                sizeVariation: rounded(particles.sizeVariation)
            )
        }
    }

    var preset: Preset? {
        get { Preset.allCases.first { $0.particles == particles } }
        set {
            guard newValue != preset else { return }
            // Save only when switching away, never during intermediate slider steps.
            if let newValue {
                if preset == nil { savedCustom = particles }
                particles = newValue.particles
            } else if let savedCustom {
                particles = savedCustom
            }
        }
    }
}
