//
//  DustParticleConfigurationTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 27.12.2026.
//

import CoreGraphics
import Testing
@testable import UnveilKit

struct DustParticleConfigurationTests {
    @Test func standardPreservesTheCardAndTextDefaults() {
        #expect(DustParticleConfiguration() == .standard)
        let size = CGSize(width: 200, height: 28)
        let card = DustParticleParameters(.standard, isText: false)
        let text = DustParticleParameters(.standard, isText: true)
        #expect(card.birthRate(for: size) == 160)
        #expect(text.birthRate(for: size) == 1400)
        #expect(card.scale == 0.175)
        #expect(text.scale == 0.25)
        for field in [card, text] {
            #expect(field.scaleRange == 0.075)
            #expect(field.velocityRange == 3.5)
        }
    }

    @Test func presetsRemainDistinctAtTheEmissionLimit() {
        let standard = DustParticleParameters(.standard, isText: false)
        let subtle = DustParticleParameters(.subtle, isText: false)
        let dense = DustParticleParameters(.dense, isText: false)
        let size = CGSize(width: 350, height: 260)
        #expect(subtle.birthRate(for: size) == 1690)
        #expect(standard.birthRate(for: size) == 2400)
        #expect(dense.birthRate(for: size) == 2400)
        #expect(subtle.velocityRange < standard.velocityRange)
        #expect(subtle.scale < standard.scale)
        #expect(dense.scale > standard.scale)
    }

    @Test func customizingACopyPreservesThePresetAndRelativeVariation() {
        var copy = DustParticleConfiguration.dense
        copy.sizeScale = 2
        copy.driftSpeed = 0
        copy.sizeVariation = 0.5
        let parameters = DustParticleParameters(copy, isText: true)
        #expect(parameters.scale == 0.5)
        #expect(parameters.scaleRange == 0.075)
        #expect(parameters.velocityRange == 0)
        #expect(DustParticleConfiguration.dense == .init(density: 1.5, sizeScale: 1.2))
    }

    @Test(arguments: [Double.nan, .infinity, -.infinity])
    func nonfiniteMultipliersUseTheirDefaults(_ invalid: Double) {
        var particles = DustParticleConfiguration(density: invalid, sizeScale: invalid, driftSpeed: invalid)
        particles.sizeVariation = invalid
        #expect(DustParticleParameters(particles, isText: false) == DustParticleParameters(.standard, isText: false))
    }

    @Test(arguments: [false, true])
    func finiteMultipliersAreClampedBeforeRendering(isText: Bool) {
        let low = DustParticleConfiguration(density: -1, sizeScale: 0, driftSpeed: -1, sizeVariation: -1)
        let high = DustParticleConfiguration(
            density: .greatestFiniteMagnitude, sizeScale: .greatestFiniteMagnitude,
            driftSpeed: .greatestFiniteMagnitude, sizeVariation: .greatestFiniteMagnitude
        )
        let minimum = DustParticleParameters(low, isText: isText)
        let maximum = DustParticleParameters(high, isText: isText)
        let size = CGSize(width: 40, height: 35)
        #expect(minimum.birthRate(for: size) == (isText ? 87.5 : 10))
        #expect(maximum.birthRate(for: size) == (isText ? 700 : 80))
        #expect(minimum.velocityRange == 0)
        #expect(maximum.velocityRange == 10.5)
        #expect(minimum.scale == (isText ? 0.125 : 0.0875))
        #expect(maximum.scale == (isText ? 0.5 : 0.35))
        #expect(minimum.scaleRange == 0)
        #expect(maximum.scaleRange == 0.3)
        #expect(maximum.scale - maximum.scaleRange > 0)
    }

    @Test func invalidDimensionsNeverReachTheEmitter() {
        let field = DustParticleParameters(.dense, isText: false)
        for value in [CGFloat.zero, -1, .infinity, -.infinity, .nan] {
            #expect(field.birthRate(for: CGSize(width: value, height: 10)) == 0)
            #expect(field.birthRate(for: CGSize(width: 10, height: value)) == 0)
        }
    }
}
