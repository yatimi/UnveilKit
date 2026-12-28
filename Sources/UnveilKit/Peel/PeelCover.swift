//
//  PeelCover.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI

/// A two-color finish that fills its proposed size.
///
/// Use this as the cover of a ``PeelRevealView``. Add a label with
/// `overlay` to keep the lettering attached to the sticker.
@MainActor
public struct PeelCover: View {
    @Environment(\.peelHighlightIntensity) private var highlightIntensity
    private let startColor: Color
    private let endColor: Color

    /// Creates a two-color finish. The sticker's ``PeelMaterial`` controls the reflected light.
    ///
    /// - Parameters:
    ///   - startColor: The opaque tint near the top left. Defaults to rose.
    ///   - endColor: The opaque tint near the bottom right. Defaults to peach.
    public init(
        startColor: Color = Color(red: 1, green: 0.50, blue: 0.76),
        endColor: Color = Color(red: 1, green: 0.76, blue: 0.36)
    ) {
        self.startColor = startColor
        self.endColor = endColor
    }

    public var body: some View {
        Color.white.colorEffect(ShaderLibrary.bundle(.module).peelFinish(
            .boundingRect, .color(startColor), .color(endColor), .float(highlightIntensity)
        ))
    }
}

extension EnvironmentValues {
    @Entry var peelHighlightIntensity: Double = 1
}
