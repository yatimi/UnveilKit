//
//  ScratchCodeExampleTests.swift
//  UnveilKitDemoTests
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import Testing
import UnveilKit
@testable import UnveilKitDemo

struct ScratchCodeExampleTests {
    @MainActor
    @Test func actionsUseTheOriginalBindingEvenWhenResettingACoveredCard() {
        var state = ScratchState()
        var writes: [Bool] = []
        let binding = Binding(get: { state }, set: {
            state = $0
            writes.append($0.isRevealed)
        })
        let preview = ScratchCard(card: binding, settings: ScratchSettings(), height: 220)
        #expect(preview.actions.canReset)
        preview.actions.reset()
        #expect(preview.actions.canReveal)
        preview.actions.reveal()
        #expect(!preview.actions.canReveal)
        #expect(preview.actions.canReset)
        preview.actions.reset()
        #expect(preview.actions.canReveal)
        #expect(writes == [false, true, false])
    }

    @Test func defaultExampleStartsCoveredAndCanResetPartialProgress() {
        let settings = ScratchSettings()
        let code = settings.swiftExample(in: EnvironmentValues())
        #expect(settings.completion == .automatic(threshold: 0.65))
        for token in ["@State private var card = ScratchState()", "state: $card", "onProgressChange: { progress = $0 }",
                      "completion: .automatic(threshold: 0.65)", "card.reveal()", "card.reset()",
                      "LinearGradient(",
                      ScratchSettings.Cover.start.expression, ScratchSettings.Cover.end.expression] {
            #expect(code.contains(token))
        }
        for token in ["brushRadius:", "hapticsEnabled:", "revealAnimation:", "FoilCover", "ScratchCoverView", "progress == 0"] {
            #expect(!code.contains(token))
        }
    }

    @Test func manualCompletionKeepsThresholdForLater() {
        var settings = ScratchSettings()
        settings.threshold = 0.05 * 14
        settings.automatic = false
        settings.brushRadius = 48
        settings.animated = false
        settings.haptics = true
        let code = settings.swiftExample(in: EnvironmentValues())
        #expect(settings.completion == .manual)
        #expect(!code.contains("completion:"))
        #expect(code.contains("brushRadius: 48"))
        #expect(code.contains("revealAnimation: nil"))
        #expect(code.contains("hapticsEnabled: true"))
        settings.automatic = true
        #expect(settings.completion == .automatic(threshold: 0.7))
        #expect(settings.swiftExample(in: EnvironmentValues()).contains("threshold: 0.7)"))
    }

    @Test func switchingFinishesPreservesAndIsolatesColorAndMotion() {
        let environment = EnvironmentValues()
        var settings = ScratchSettings()
        settings.cover.finish = .foil
        #expect(settings.swiftExample(in: environment).contains("FoilCover()"))
        settings.cover.reflection = true
        settings.cover.foilTint = Color(.displayP3, red: 1, green: 0.1, blue: 0)
        let foil = settings.swiftExample(in: environment)
        let tint = settings.cover.foilTint.resolve(in: environment)
        #expect(foil.contains("isAnimated: true"))
        #expect(foil.contains("red: \(tint.linearRed)"))
        #expect(foil.contains("blue: \(tint.linearBlue)"))
        settings.cover.finish = .solid
        let solid = settings.swiftExample(in: environment)
        #expect(solid.contains("Color.mint"))
        #expect(!solid.contains("isAnimated:"))
        #expect(!solid.contains("LinearGradient("))
        settings.cover.solidColor = .red
        #expect(settings.swiftExample(in: environment).contains(".sRGBLinear"))
        settings.cover.finish = .gradient
        #expect(settings.swiftExample(in: environment) == ScratchSettings().swiftExample(in: environment))
        settings.cover.finish = .foil
        #expect(settings.swiftExample(in: environment) == foil)
    }

    @Test(arguments: CoverFinish.allCases)
    func everyCoverExplainsTheGestureAndKeepsTheRewardSeparate(finish: CoverFinish) throws {
        var settings = ScratchSettings()
        settings.cover.finish = finish
        let code = settings.swiftExample(in: EnvironmentValues())
        let cover = try #require(code.range(of: "} cover: {"))
        let prompt = try #require(code.range(of: #"Label("Scratch here", systemImage: "hand.draw.fill")"#))
        #expect(cover.upperBound < prompt.lowerBound)
        #expect(code.contains(#"card.isRevealed ? "Revealed" : "Scratched area""#))
    }

    @Test func steppedRadiusMatchesTheExportAtDefaultAndCustomValues() {
        let environment = EnvironmentValues()
        var settings = ScratchSettings()
        settings.brushRadius = 24.0.nextDown
        #expect(settings.radiusInPoints == 24)
        #expect(!settings.swiftExample(in: environment).contains("brushRadius:"))
        settings.brushRadius = 36.0.nextUp
        #expect(settings.radiusInPoints == 36)
        #expect(settings.swiftExample(in: environment).contains("brushRadius: 36"))
    }

    @Test func gradientPreservesStopOrderAndFullThreshold() throws {
        var settings = ScratchSettings()
        settings.cover.startColor = Color(.sRGBLinear, red: 0.125, green: 0.5, blue: 0)
        settings.cover.endColor = Color(.sRGBLinear, red: 0.75, green: 1, blue: 0)
        settings.threshold = 1
        settings.brushRadius = 12
        let code = settings.swiftExample(in: EnvironmentValues())
        let start = try #require(code.range(of: "red: 0.125"))
        let end = try #require(code.range(of: "red: 0.75"))
        #expect(start.lowerBound < end.lowerBound)
        #expect(code.contains("threshold: 1.0)"))
        #expect(code.contains("brushRadius: 12"))
    }
}
