//
//  PeelSettings.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct PeelSettings: Equatable {
    var curled = true
    var anchor = PeelAnchor.automatic
    var palette = Palette.sunrise
    var radius = 16.0
    var cornerRadius = 24.0
    var material = PeelMaterial.glossy
    var restingLift = 1.0
    var threshold = 0.38
    var animated = true
    var haptics = false

    private(set) var lastGlossyIntensity = 1.0

    var highlights: Double {
        get { material.highlightIntensity }
        set {
            if newValue == 0, material.highlightIntensity > 0 {
                lastGlossyIntensity = material.highlightIntensity
            }
            material.highlightIntensity = newValue
        }
    }

    var isGlossy: Bool {
        get { highlights > 0 }
        set {
            guard newValue != isGlossy else { return }
            highlights = newValue ? lastGlossyIntensity : 0
        }
    }

    // Compare and render the same stepped values that appear in exported Swift.
    var normalized: Self {
        func hundredths(_ value: Double) -> Double { (value * 100).rounded() / 100 }
        var result = self
        result.radius = radius.rounded()
        result.cornerRadius = cornerRadius.rounded()
        result.threshold = hundredths(threshold)
        result.restingLift = hundredths(restingLift)
        result.material.shadowIntensity = hundredths(material.shadowIntensity)
        result.material.highlightIntensity = hundredths(material.highlightIntensity)
        return result
    }

    var style: PeelStyle { curled ? .curl(radius: radius) : .fold }

    func changesSticker(comparedTo previous: Self) -> Bool {
        style != previous.style || anchor != previous.anchor || palette != previous.palette
            || cornerRadius != previous.cornerRadius || material != previous.material
            || restingLift != previous.restingLift
    }

    enum Palette: String, CaseIterable {
        case aurora = "Aurora"
        case sunrise = "Sunrise"
        case lilac = "Lilac"

        var colors: (start: DemoRGB, end: DemoRGB) {
            switch self {
            case .aurora: (.init(red: 0.39, green: 0.96, blue: 0.83), .init(red: 0.48, green: 0.58, blue: 1))
            case .sunrise: (.init(red: 1, green: 0.50, blue: 0.76), .init(red: 1, green: 0.76, blue: 0.36))
            case .lilac: (.init(red: 0.64, green: 0.50, blue: 1), .init(red: 1, green: 0.78, blue: 0.95))
            }
        }
    }
}
