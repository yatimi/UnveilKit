//
//  RippleEffect.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

/// Only progress interpolates. A resize reprojects the same origin into the new bounds.
struct RippleEffect: ViewModifier, Animatable {
    private let style: RippleStyle
    private let geometry: RippleGeometry?
    nonisolated var animatableData: CGFloat

    init(phase: RipplePhase, style: RippleStyle, size: CGSize, displayScale: CGFloat) {
        let origin: UnitPoint
        if case .opening(_, let activeStyle, let start) = phase {
            self.style = activeStyle
            origin = start
        } else {
            self.style = style
            origin = .center
        }
        geometry = RippleGeometry(size: size, origin: origin, displayScale: displayScale)
        animatableData = phase == .covered ? 0 : 1
    }

    func body(content: Content) -> some View {
        if let geometry {
            // Keep the cover mounted through the first frame and any spring overshoot.
            artwork(content, geometry: geometry)
                .opacity(animatableData >= 1 ? 0 : 1)
        }
    }

    @ViewBuilder
    private func artwork(_ content: Content, geometry: RippleGeometry) -> some View {
        switch style {
        case .circle, .soft:
            content.mask {
                mask(geometry: geometry)
                    .environment(\.layoutDirection, .leftToRight)
            }
        case .wave:
            let amplitude = geometry.bandWidth * 0.22
            content.layerEffect(
                ShaderLibrary.bundle(.module).rippleReveal(
                    .boundingRect, .float2(geometry.center), .float(geometry.radius),
                    .float(animatableData), .float(geometry.bandWidth), .float(amplitude),
                    .float(geometry.pixelLength)
                ),
                maxSampleOffset: CGSize(width: amplitude, height: amplitude),
                isEnabled: animatableData > 0 && animatableData < 1
            )
        }
    }

    @ViewBuilder
    private func mask(geometry: RippleGeometry) -> some View {
        if animatableData <= 0 {
            Rectangle()
        } else if style == .circle {
            let radius = geometry.radius * animatableData
            Path { path in
                path.addRect(CGRect(origin: .zero, size: geometry.size))
                path.addEllipse(in: CGRect(
                    x: geometry.center.x - radius, y: geometry.center.y - radius,
                    width: 2 * radius, height: 2 * radius
                ))
            }
            .fill(style: FillStyle(eoFill: true))
        } else {
            let width = geometry.bandWidth
            let outer = (geometry.radius + width) * animatableData
            RadialGradient(
                colors: [.clear, .white], center: geometry.origin,
                startRadius: max(0, outer - width), endRadius: outer
            )
        }
    }
}
