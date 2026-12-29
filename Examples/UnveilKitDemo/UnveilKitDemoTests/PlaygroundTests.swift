//
//  PlaygroundTests.swift
//  UnveilKitDemoTests
//
//  Created by Artem Zabihailo on 29.12.2026.
//

import SwiftUI
import Testing
import UIKit
@testable import UnveilKitDemo

struct PlaygroundTests {
    @MainActor
    @Test func copyUsesTheDisplayedSnapshotAcrossEffectsAndRepeatedCopies() {
        let board = UIPasteboard.withUniqueName()
        defer { UIPasteboard.remove(withName: board.name) }
        let environment = EnvironmentValues()
        var dust = DustSettings()
        dust.particles.density = 0.75
        let examples = [
            ScratchSettings().swiftExample(in: environment),
            dust.swiftExample(in: environment),
            PeelSettings().swiftExample(in: environment),
            RippleSettings().swiftExample
        ]
        for source in examples {
            let example = SwiftExample(source: source)
            example.copy(to: board)
            #expect(board.string == source)
            board.string = "Other content"
            example.copy(to: board)
            #expect(board.string == source)
        }
    }

    @MainActor
    @Test func sharedActionsFollowExternalChangesToTheBinding() {
        var value = false
        let binding = Binding(get: { value }, set: { value = $0 })
        let covered = RevealActions(isRevealed: binding)
        #expect(covered.canReveal && !covered.canReset)
        covered.reveal()
        #expect(value)
        let opened = RevealActions(isRevealed: binding)
        #expect(!opened.canReveal && opened.canReset)
        opened.reset()
        #expect(!value)
    }

    @Test func tapExamplesUseTheirOwnInitializersAndCoverBuilders() {
        let dust = DustSettings().swiftExample(in: EnvironmentValues())
        let ripple = RippleSettings(finish: .solid).swiftExample
        #expect(dust.contains("struct DustExample: View"))
        #expect(dust.contains("DustRevealView("))
        #expect(!dust.contains("} cover: {"))
        #expect(ripple.contains("struct RippleExample: View"))
        #expect(ripple.contains("RippleRevealView("))
        #expect(ripple.contains("} cover: {\n                Color.indigo\n            }"))
        for code in [dust, ripple] {
            #expect(code.contains("isRevealed: $revealed"))
            #expect(code.contains("revealed.toggle()"))
        }
    }

    @Test func rippleReplaysVisibleChangesOnly() {
        let original = RippleSettings()
        var settings = original
        settings.haptics.toggle()
        settings.x = 0.75
        #expect(!settings.requiresReplay(comparedTo: original))
        settings.origin = .custom
        #expect(settings.requiresReplay(comparedTo: original))
        settings = original
        settings.finish = .foil
        #expect(settings.requiresReplay(comparedTo: original))
        settings = original
        settings.duration = 0
        #expect(settings.requiresReplay(comparedTo: original))
    }

    @Test func peelKeepsInteractionSettingsSeparateFromStickerEdits() {
        let original = PeelSettings()
        var settings = original
        settings.threshold = 0.8
        settings.haptics.toggle()
        settings.animated.toggle()
        #expect(!settings.changesSticker(comparedTo: original))
        settings.palette = .aurora
        #expect(settings.changesSticker(comparedTo: original))
        settings = original
        settings.material.shadowIntensity = 0
        #expect(settings.changesSticker(comparedTo: original))
        settings = original
        settings.curled = false
        #expect(settings.changesSticker(comparedTo: original))
    }
}
