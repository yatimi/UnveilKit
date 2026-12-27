//
//  DustRevealViewTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 27.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

@MainActor
struct DustRevealViewTests {
    @Test(arguments: [false, true])
    func cardsAndSpoilersApplyPresetsToTheirOwnBaseSize(isText: Bool) throws {
        @ViewBuilder func content(_ particles: DustParticleConfiguration) -> some View {
            if isText {
                Text("Hidden message")
                    .dustSpoiler(isRevealed: .constant(false), particles: particles, isAnimated: false)
            } else {
                DustRevealView(isRevealed: .constant(false), particles: particles, isAnimated: false) {
                    Color.indigo
                }
            }
        }

        let host = UIHostingController(rootView: content(.standard))
        let window = UIWindow()
        window.frame = CGRect(x: 0, y: 0, width: 300, height: 100)
        window.rootViewController = host
        window.isHidden = false
        defer { window.isHidden = true }
        host.view.layoutIfNeeded()
        let original = try #require(emitter(in: host.view))
        #expect(original.emitterCells?.first?.scale == (isText ? 0.25 : 0.175))

        host.rootView = content(.init(sizeScale: 2, driftSpeed: 0, sizeVariation: 0))
        host.view.layoutIfNeeded()
        let updated = try #require(emitter(in: host.view))
        let cell = try #require(updated.emitterCells?.first)
        #expect(updated.speed == 0)
        #expect(cell.scale == (isText ? 0.5 : 0.35))
        #expect(cell.velocityRange == 0)
        #expect(cell.scaleRange == 0)
    }

    private func emitter(in view: UIView) -> CAEmitterLayer? {
        if let host = view as? DustEmitterHost {
            return host.particles.first
        }
        for child in view.subviews {
            if let layer = emitter(in: child) { return layer }
        }
        return nil
    }
}
