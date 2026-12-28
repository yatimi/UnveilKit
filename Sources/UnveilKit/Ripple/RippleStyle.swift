//
//  RippleStyle.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 28.12.2026.
//

/// The appearance of the expanding edge of a ``RippleRevealView``.
public enum RippleStyle: Equatable, Sendable {
    /// A clean circular cutout.
    case circle

    /// A circular cutout with a feathered edge.
    case soft

    /// A moving highlight that refracts the cover near the edge.
    /// Use SwiftUI artwork for the cover. UIKit-backed views may not render in the shader.
    case wave
}
