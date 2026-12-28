//
//  PeelMaterialTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

struct PeelMaterialTests {
    @Test func matteOnlyRemovesReflections() {
        #expect(PeelMaterial.glossy == .init(backTint: .white, shadowIntensity: 1, highlightIntensity: 1))
        var copy = PeelMaterial.glossy
        copy.highlightIntensity = 0
        #expect(copy == .matte)
        #expect(PeelMaterial.glossy == PeelMaterial())
    }

    @Test func intensityLimitsApplyAfterEditingAPreset() {
        var material = PeelMaterial.matte
        material.shadowIntensity = -1
        material.highlightIntensity = .greatestFiniteMagnitude
        #expect(material.resolvedShadow == 0)
        #expect(material.resolvedHighlight == 2)
        material.shadowIntensity = 1.75
        material.highlightIntensity = 0.4
        #expect(material.resolvedShadow == 1.75)
        #expect(material.resolvedHighlight == 0.4)
    }

    @Test(arguments: [Double.nan, .infinity, -.infinity])
    func nonfiniteIntensitiesUseTheOriginalLighting(_ invalid: Double) {
        let material = PeelMaterial(shadowIntensity: invalid, highlightIntensity: invalid)
        #expect(material.resolvedShadow == 1)
        #expect(material.resolvedHighlight == 1)
    }
}
