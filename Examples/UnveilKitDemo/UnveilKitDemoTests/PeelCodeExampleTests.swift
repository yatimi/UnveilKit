//
//  PeelCodeExampleTests.swift
//  UnveilKitDemoTests
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import Testing
import UnveilKit
@testable import UnveilKitDemo

struct PeelCodeExampleTests {
    @Test func initialExampleUsesLibraryDefaultsAndStartsClosed() {
        let code = PeelSettings().swiftExample(in: EnvironmentValues())
        #expect(code.contains("@State private var position = 0.0"))
        #expect(code.contains("position: $position"))
        #expect(code.contains("Slider(value: $position"))
        #expect(code.contains(#"Button("Reveal") { position = 1 }"#))
        #expect(code.contains(".disabled(position == 1)"))
        #expect(code.contains(#"Button("Reset") { position = 0 }"#))
        #expect(code.contains(".disabled(position == 0)"))
        for token in ["style:", "anchor:", "cornerRadius:", "revealThreshold:", "PeelCover(",
                      ".peelMaterial(", ".peelRestingLift(", "revealAnimation:", "hapticsEnabled:"] {
            #expect(!code.contains(token))
        }
    }

    @Test func foldIgnoresCurlRadiusAndKeepsInteractionSettings() {
        let settings = PeelSettings(
            curled: false, anchor: .bottomRight, palette: .aurora, radius: 32, cornerRadius: 0,
            material: .matte, restingLift: 0, threshold: 0.01, animated: false, haptics: true
        )
        let code = settings.swiftExample(in: EnvironmentValues())
        #expect(settings.style == .fold)
        #expect(code.contains("style: .fold"))
        #expect(!code.contains(".curl"))
        #expect(code.contains("anchor: .bottomRight"))
        #expect(code.contains("cornerRadius: 0"))
        #expect(code.contains("revealThreshold: 0.01"))
        #expect(code.contains("revealAnimation: nil"))
        #expect(code.contains("hapticsEnabled: true"))
        #expect(code.contains("startColor: Color(red: 0.39, green: 0.96, blue: 0.83)"))
        #expect(code.contains(".peelMaterial(.matte)"))
        #expect(code.contains(".peelRestingLift(0.0)"))
    }

    @Test func tintAndShadowsSurviveAFlatFinish() {
        var settings = PeelSettings(material: .matte)
        settings.material.shadowIntensity = 0.05 * 14
        settings.material.backTint = Color(.sRGBLinear, red: 0.125, green: 0.25, blue: 0.5, opacity: 0.75)
        let code = settings.swiftExample(in: EnvironmentValues())
        #expect(!code.contains(".matte"))
        #expect(code.contains(".sRGBLinear"))
        #expect(code.contains("red: 0.125, green: 0.25"))
        #expect(code.contains("blue: 0.5, opacity: 0.75"))
        #expect(code.contains("shadowIntensity: 0.7"))
        #expect(code.contains("highlightIntensity: 0.0"))
    }

    @Test func customCurlAndMaterialIncludeOnlyOverrides() {
        let settings = PeelSettings(
            anchor: .left, palette: .lilac, radius: 6, cornerRadius: 48,
            material: .init(highlightIntensity: 2), restingLift: 0.05 * 3, threshold: 1
        )
        let code = settings.swiftExample(in: EnvironmentValues())
        #expect(settings.style == .curl(radius: 6))
        #expect(code.contains("style: .curl(radius: 6)"))
        #expect(code.contains("anchor: .left"))
        #expect(code.contains("cornerRadius: 48"))
        #expect(code.contains("revealThreshold: 1.0"))
        #expect(code.contains("highlightIntensity: 2.0"))
        #expect(!code.contains("shadowIntensity:"))
        #expect(!code.contains("backTint:"))
        #expect(code.contains(".peelRestingLift(0.15)"))
        #expect(code.contains("endColor: Color(red: 1.0, green: 0.78, blue: 0.95)"))
    }

    @Test func equivalentWhiteTintKeepsShorthandForBothFinishes() {
        let environment = EnvironmentValues()
        for finish in [PeelMaterial.glossy, .matte] {
            var settings = PeelSettings(material: finish)
            let original = settings.swiftExample(in: environment)
            settings.material.backTint = Color(uiColor: UIColor(white: 1, alpha: 1))
            #expect(settings.swiftExample(in: environment) == original)
        }
    }

    @Test func wideGamutTintUsesExtendedLinearComponents() {
        let environment = EnvironmentValues()
        let tint = Color(.displayP3, red: 1, green: 0.1, blue: 0, opacity: 0.45)
        let settings = PeelSettings(material: .init(backTint: tint))
        let resolved = tint.resolve(in: environment)
        let code = settings.swiftExample(in: environment)
        #expect(resolved.linearRed > 1)
        #expect(resolved.linearBlue < 0)
        #expect(code.contains(".sRGBLinear"))
        #expect(code.contains("red: \(resolved.linearRed), green: \(resolved.linearGreen)"))
        #expect(code.contains("blue: \(resolved.linearBlue), opacity: \(resolved.opacity)"))
    }

    @Test func switchingBendPreservesTheSelectedRadius() {
        var settings = PeelSettings(radius: 32)
        let original = settings.swiftExample(in: EnvironmentValues())
        settings.curled = false
        #expect(settings.style == .fold)
        #expect(!settings.swiftExample(in: EnvironmentValues()).contains("radius: 32"))
        settings.curled = true
        #expect(settings.style == .curl(radius: 32))
        #expect(settings.swiftExample(in: EnvironmentValues()) == original)
    }

    @Test func matteRoundTripKeepsCustomLightingAndTint() {
        var settings = PeelSettings(material: .init(backTint: .mint, shadowIntensity: 0.6, highlightIntensity: 1.4))
        let original = settings.material
        settings.isGlossy = true
        #expect(settings.material == original)
        settings.isGlossy = false
        #expect(settings.highlights == 0)
        #expect(settings.material.backTint == .mint)
        #expect(settings.material.shadowIntensity == 0.6)
        settings.isGlossy = true
        #expect(settings.material == original)
        settings.highlights = 0.25
        settings.highlights = 0
        #expect(!settings.isGlossy)
        settings.isGlossy = true
        #expect(settings.highlights == 0.25)
    }

    @Test func steppedValuesAgreeAtDefaultBoundaries() {
        let settings = PeelSettings(
            radius: 16.0.nextDown, cornerRadius: 24.0.nextDown,
            material: .init(shadowIntensity: 1.0.nextDown, highlightIntensity: 1.0.nextUp),
            restingLift: 1.0.nextDown, threshold: 0.38.nextUp
        )
        let normalized = settings.normalized
        #expect(normalized.material == .glossy)
        #expect(normalized.threshold == 0.38)
        #expect(normalized.style == .curl())
        #expect(settings.swiftExample(in: EnvironmentValues()) == PeelSettings().swiftExample(in: EnvironmentValues()))
    }

    @MainActor
    @Test(arguments: [0.0, 0.002, 0.35, 0.998, 1.0])
    func actionsReadAndWriteTheCardPosition(initial: Double) {
        var position = initial
        let card = PeelCard(
            settings: PeelSettings(), height: 200,
            position: Binding(get: { position }, set: { position = $0 })
        )
        #expect(card.actions.canReveal == (initial < 1))
        #expect(card.actions.canReset == (initial > 0))
        if card.actions.canReset {
            card.actions.reset()
            #expect(position == 0)
            #expect(!card.actions.canReset)
        }
        card.actions.reveal()
        #expect(position == 1)
        #expect(!card.actions.canReveal)
        card.actions.reset()
        #expect(position == 0)
    }
}
