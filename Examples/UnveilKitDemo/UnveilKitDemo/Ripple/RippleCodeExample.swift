//
//  RippleCodeExample.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

extension RippleSettings {
    var swiftExample: String {
        var arguments = ["isRevealed: $revealed"]
        switch style {
        case .circle: break
        case .soft: arguments.append("style: .soft")
        case .wave: arguments.append("style: .wave")
        @unknown default: break
        }
        if let originExpression {
            arguments.append("origin: \(originExpression)")
        }
        if !revealsOnTap {
            arguments.append("revealsOnTap: false")
        }
        if seconds == 0 {
            arguments.append("revealAnimation: nil")
        } else if seconds != Self.defaultDuration {
            arguments.append("revealAnimation: .easeOut(duration: \(seconds))")
        }
        if haptics {
            arguments.append("hapticsEnabled: true")
        }
        arguments.append(#"revealLabel: Text("Reveal reward")"#)

        return SwiftExample.tapReveal("Ripple", arguments: arguments, cover: coverExpression)
    }

    private var originExpression: String? {
        switch rippleOrigin {
        case .touch: nil
        case .fixed(.center): ".fixed(.center)"
        case .fixed(.topLeading): ".fixed(.topLeading)"
        case .fixed(.bottomTrailing): ".fixed(.bottomTrailing)"
        case .fixed(let point): ".fixed(UnitPoint(x: \(point.x), y: \(point.y)))"
        @unknown default: nil
        }
    }

    private var coverExpression: String {
        switch finish {
        case .solid: return "Color.indigo"
        case .foil: return "FoilCover(tint: .cyan)"
        case .gradient:
            let colors = Self.gradientColors.map(\.expression)
            return """
            LinearGradient(
                colors: [
                    \(colors.joined(separator: ",\n        "))
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            """
        }
    }
}
