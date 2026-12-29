//
//  DustCodeExampleTests.swift
//  UnveilKitDemoTests
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import Testing
import UnveilKit
@testable import UnveilKitDemo

struct DustCodeExampleTests {
    @Test func standardUsesDefaultOverloadAndAccessibleActions() {
        let code = DustSettings().swiftExample(in: EnvironmentValues())
        #expect(code.contains("@State private var revealed = false"))
        #expect(code.contains("isRevealed: $revealed"))
        #expect(code.contains(#"revealLabel: Text("Reveal reward")"#))
        #expect(code.contains("revealed.toggle()"))
        for token in ["color:", "background:", "particles:", "isAnimated:", "revealsOnTap:"] {
            #expect(!code.contains(token))
        }
    }

    @Test func customSurvivesPresetComparisonsWithoutChangingOtherSettings() {
        var settings = DustSettings()
        settings.animated = false
        settings.color = .orange
        settings.background = .purple
        settings.revealsOnTap = false
        settings.preset = .subtle
        settings.particles.sizeVariation = 0.05 * 3
        let custom = settings.particles
        #expect(settings.preset == nil)
        #expect(custom.sizeVariation == 0.15)
        for preset in DustSettings.Preset.allCases {
            settings.preset = preset
            #expect(settings.particles == preset.particles)
            let code = settings.swiftExample(in: EnvironmentValues())
            #expect(!code.contains("DustParticleConfiguration("))
            if preset == .standard {
                #expect(!code.contains("particles:"))
            } else {
                #expect(code.contains("particles: .\(preset.rawValue.lowercased())"))
            }
        }
        settings.preset = nil
        #expect(settings.particles == custom)
        #expect(settings.color == .orange)
        #expect(settings.background == .purple)
        #expect(!settings.animated && !settings.revealsOnTap)
    }

    @Test func manualStepsRecognizePresetsAndRememberLatestCustomValues() {
        var settings = DustSettings()
        settings.particles.density = 0.25 + 8 * 0.05
        settings.particles.sizeScale = 0.5 + 7 * 0.05
        settings.particles.driftSpeed = 14 * 0.05
        #expect(settings.preset == .subtle)
        settings.particles = .standard
        settings.particles.density = 1.5
        settings.particles.sizeScale = 0.5 + 14 * 0.05
        #expect(settings.preset == .dense)
        settings.particles.sizeScale = 1
        let code = settings.swiftExample(in: EnvironmentValues())
        #expect(code.contains("density: 1.5"))
        #expect(!code.contains("sizeScale:"))
        #expect(!code.contains("sizeVariation:"))
        #expect(!code.contains("driftSpeed:"))
        settings.preset = .standard
        settings.preset = nil
        #expect(settings.particles == DustParticleConfiguration(density: 1.5))
    }

    @Test func switchingAwayFromCustomExportsOnlyTheActivePreset() {
        var settings = DustSettings()
        settings.particles.driftSpeed = 3
        let customCode = settings.swiftExample(in: EnvironmentValues())
        #expect(customCode.contains("driftSpeed: 3.0"))
        settings.preset = .standard
        let defaults = DustSettings()
        #expect(!defaults.hasCustom)
        #expect(settings.swiftExample(in: EnvironmentValues()) == defaults.swiftExample(in: EnvironmentValues()))
        settings.preset = nil
        #expect(settings.swiftExample(in: EnvironmentValues()) == customCode)
    }

    @Test func passingThroughCustomValuesDoesNotOverwriteTheSavedPreset() {
        var settings = DustSettings()
        settings.particles.driftSpeed = 2.5
        let saved = settings.particles
        settings.preset = .standard
        #expect(settings.hasCustom)
        settings.particles.density = 1.1
        settings.particles.density = 1.05
        settings.particles.density = 1
        #expect(settings.preset == .standard)
        settings.preset = nil
        #expect(settings.particles == saved)
    }

    @Test func reselectingCustomKeepsTheCurrentEdits() {
        var settings = DustSettings()
        settings.particles.sizeScale = 1.75
        settings.preset = .dense
        settings.particles.density = 0.25
        let latest = settings.particles
        settings.preset = nil
        #expect(settings.particles == latest)
        settings.preset = .standard
        settings.preset = nil
        #expect(settings.particles == latest)
    }

    @Test func equivalentDefaultColorsAreOmittedButTransparencyIsPreserved() {
        var settings = DustSettings()
        let environment = EnvironmentValues()
        settings.color = Color(uiColor: UIColor(white: 1, alpha: 1))
        settings.background = Color(red: 0.14, green: 0.14, blue: 0.14)
        #expect(settings.swiftExample(in: environment) == DustSettings().swiftExample(in: environment))
        settings.color = Color(.sRGBLinear, red: 1, green: 0.99999, blue: 1)
        #expect(settings.swiftExample(in: environment).contains("green: 0.99999"))
        settings.color = .white.opacity(0.5)
        let code = settings.swiftExample(in: environment)
        #expect(code.contains("color: Color("))
        #expect(code.contains("opacity: 0.5"))
    }

    @Test func extremeValuesAndColorsArePreserved() {
        var settings = DustSettings()
        settings.color = Color(.displayP3, red: 1, green: 0.1, blue: 0, opacity: 0.45)
        settings.background = Color(.sRGBLinear, red: 0.125, green: 0.25, blue: 0.5, opacity: 0.75)
        settings.animated = false
        settings.revealsOnTap = false
        settings.particles = .init(density: 0.25, sizeScale: 2, driftSpeed: 0, sizeVariation: 0)
        let environment = EnvironmentValues()
        let tint = settings.color.resolve(in: environment)
        let code = settings.swiftExample(in: environment)
        for token in ["density: 0.25", "sizeScale: 2.0", "driftSpeed: 0.0", "sizeVariation: 0.0",
                      "isAnimated: false", "revealsOnTap: false", "color: Color(", "background: Color(",
                      "red: \(tint.linearRed)", "blue: \(tint.linearBlue), opacity: \(tint.opacity)",
                      "blue: 0.5, opacity: 0.75"] {
            #expect(code.contains(token))
        }
    }
}
