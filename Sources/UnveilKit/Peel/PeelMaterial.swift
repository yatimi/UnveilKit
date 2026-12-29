//
//  PeelMaterial.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

/// The tint and lighting of a peeling sticker.
///
/// Intensities multiply the original lighting. Rendering clamps finite values
/// to 0...2 and uses 1 for nonfinite values.
public struct PeelMaterial: Equatable, Sendable {
    /// The original reflective finish.
    public static let glossy = Self()

    /// A finish with diffuse shading and no reflected highlights.
    public static let matte = Self(highlightIntensity: 0)

    /// The tint of the opaque back. Lower opacity weakens the tint. White leaves the paper unchanged.
    public var backTint: Color

    /// The strength of cast and contact shadows. Zero removes the shadows.
    public var shadowIntensity: Double

    /// The strength of reflections on the bend and the built-in ``PeelCover``.
    public var highlightIntensity: Double

    /// Creates a material with the glossy defaults for any omitted settings.
    ///
    /// - Parameters:
    ///   - backTint: Color blended into the paper. Opacity controls tint strength.
    ///   - shadowIntensity: Shadow multiplier. Use zero to remove shadows.
    ///   - highlightIntensity: Reflection multiplier. Use zero for a matte finish.
    public init(
        backTint: Color = .white,
        shadowIntensity: Double = 1,
        highlightIntensity: Double = 1
    ) {
        self.backTint = backTint
        self.shadowIntensity = shadowIntensity
        self.highlightIntensity = highlightIntensity
    }

    var resolvedShadow: Double { intensity(shadowIntensity) }
    var resolvedHighlight: Double { intensity(highlightIntensity) }

    private func intensity(_ value: Double) -> Double {
        value.isFinite ? min(2, max(0, value)) : 1
    }
}
