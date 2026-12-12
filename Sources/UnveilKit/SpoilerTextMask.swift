//
//  SpoilerTextMask.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

/// A soft silhouette keeps the spacing between words without tracing legible glyphs.
struct SpoilerTextMask: View {
    @ScaledMetric private var softness: CGFloat = 3.5
    let text: Text

    var body: some View {
        text
            .minimumScaleFactor(0.9)
            .blur(radius: softness)
            // Zero-radius shadows boost mask alpha without filling the gaps between words.
            .shadow(color: .white, radius: 0)
            .shadow(color: .white, radius: 0)
            .accessibilityHidden(true)
    }
}
