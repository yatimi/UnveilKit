//
//  ScratchSettings.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct ScratchSettings {
    struct Cover: Equatable {
        static let start = DemoRGB(red: 0.89, green: 0.92, blue: 0.96)
        static let end = DemoRGB(red: 0.65, green: 0.72, blue: 0.83)

        var finish = CoverFinish.gradient
        var startColor = Self.start.color
        var endColor = Self.end.color
        var solidColor = Color.mint
        var foilTint = Color.gray
        var reflection = false
    }

    var cover = Cover()
    var brushRadius = 24.0
    var automatic = true
    var threshold = 0.65
    var animated = true
    var haptics = false

    var radiusInPoints: Int { Int(brushRadius.rounded()) }

    var completion: ScratchRevealCompletion {
        automatic ? .automatic(threshold: (threshold * 100).rounded() / 100) : .manual
    }
}
