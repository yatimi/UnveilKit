//
//  RippleCodeExampleTests.swift
//  UnveilKitDemoTests
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKitDemo

struct RippleCodeExampleTests {
    @Test func initialExampleUsesDemoStyleAndLibraryDefaults() {
        let code = RippleSettings().swiftExample
        #expect(code.contains("import SwiftUI\nimport UnveilKit"))
        #expect(code.contains("style: .wave"))
        #expect(code.contains("LinearGradient("))
        #expect(!code.contains("origin:"))
        #expect(!code.contains("revealAnimation:"))
        #expect(!code.contains("RippleArtwork"))
        #expect(!code.contains("LandscapeArtworkView"))
    }

    @Test func customOriginAndDurationUseSwiftLiterals() {
        let settings = RippleSettings(
            style: .soft, origin: .custom, finish: .foil, duration: 0.05 * 14,
            revealsOnTap: false, haptics: true, x: 0.05 * 3, y: 1
        )
        let code = settings.swiftExample
        #expect(code.contains("style: .soft"))
        #expect(code.contains("origin: .fixed(UnitPoint(x: 0.15, y: 1.0))"))
        #expect(code.contains("revealAnimation: .easeOut(duration: 0.7)"))
        #expect(code.contains("revealsOnTap: false"))
        #expect(code.contains("Button("))
        #expect(code.contains("revealed.toggle()"))
        #expect(code.contains("hapticsEnabled: true"))
        #expect(code.contains("FoilCover(tint: .cyan)"))
    }

    @Test func instantCircleOmitsInactiveOptions() {
        let code = RippleSettings(style: .circle, finish: .solid, duration: 0).swiftExample
        #expect(!code.contains("style:"))
        #expect(!code.contains("UnitPoint"))
        #expect(code.contains("revealAnimation: nil"))
        #expect(code.contains("Color.indigo"))
    }

    @Test(arguments: [
        (RippleSettings.Origin.center, "center"),
        (.topLeading, "topLeading"),
        (.bottomTrailing, "bottomTrailing")
    ])
    func namedOriginsIgnoreCustomCoordinates(origin: RippleSettings.Origin, name: String) {
        let code = RippleSettings(origin: origin).swiftExample
        #expect(code.contains("origin: .fixed(.\(name))"))
        #expect(!code.contains("UnitPoint"))
    }

    @Test func previewAndExportUseTheSameSteppedValues() {
        let settings = RippleSettings(origin: .custom, duration: 0.55.nextDown, x: 0.05 * 3, y: 0.05 * 19)
        #expect(settings.seconds == 0.55)
        #expect(settings.rippleOrigin == .fixed(UnitPoint(x: 0.15, y: 0.95)))
        #expect(settings.swiftExample.contains("origin: .fixed(UnitPoint(x: 0.15, y: 0.95))"))
        #expect(!settings.swiftExample.contains("revealAnimation:"))
    }

    @Test func disablingTapPreservesTheOriginAndExternalControl() {
        var settings = RippleSettings(origin: .custom, x: 0, y: 1)
        let original = settings.swiftExample
        settings.revealsOnTap = false
        #expect(settings.rippleOrigin == .fixed(.bottomLeading))
        #expect(settings.swiftExample.contains("origin: .fixed(UnitPoint(x: 0.0, y: 1.0))"))
        #expect(settings.swiftExample.contains("revealsOnTap: false"))
        #expect(settings.swiftExample.contains("revealed.toggle()"))
        settings.revealsOnTap = true
        #expect(settings.swiftExample == original)
    }

    @Test func customCenterUsesTheNamedPoint() {
        let settings = RippleSettings(origin: .custom, duration: 1.5, x: 0.5, y: 0.5)
        #expect(settings.swiftExample.contains("origin: .fixed(.center)"))
        #expect(settings.swiftExample.contains("revealAnimation: .easeOut(duration: 1.5)"))
    }
}
