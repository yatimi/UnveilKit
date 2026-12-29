//
//  RippleSettings.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct RippleSettings: Equatable {
    static let gradientColors: [DemoRGB] = [
        .init(red: 0.08, green: 0.73, blue: 0.8),
        .init(red: 0.12, green: 0.27, blue: 0.66),
        .init(red: 0.26, green: 0.12, blue: 0.55)
    ]

    static let defaultDuration = 0.55
    static let sliderStep = 0.05

    var style = RippleStyle.wave
    var origin = Origin.touch
    var finish = CoverFinish.gradient
    var duration = Self.defaultDuration
    var revealsOnTap = true
    var haptics = false
    var x = 0.25
    var y = 0.75

    // Remove floating-point noise from stepped sliders before previewing or exporting.
    var seconds: Double { rounded(duration) }

    var revealAnimation: Animation? {
        seconds == 0 ? nil : .easeOut(duration: seconds)
    }

    private func rounded(_ value: Double) -> Double {
        (value * 100).rounded() / 100
    }

    var rippleOrigin: RippleOrigin {
        switch origin {
        case .touch: .touch
        case .center: .fixed(.center)
        case .topLeading: .fixed(.topLeading)
        case .bottomTrailing: .fixed(.bottomTrailing)
        case .custom: .fixed(UnitPoint(x: rounded(x), y: rounded(y)))
        }
    }

    func requiresReplay(comparedTo previous: Self) -> Bool {
        style != previous.style || finish != previous.finish || rippleOrigin != previous.rippleOrigin
            || seconds != previous.seconds || revealsOnTap != previous.revealsOnTap
    }

    enum Origin: String, CaseIterable {
        case touch = "Touch"
        case center = "Center"
        case topLeading = "Top leading"
        case bottomTrailing = "Bottom trailing"
        case custom = "Custom"
    }
}
