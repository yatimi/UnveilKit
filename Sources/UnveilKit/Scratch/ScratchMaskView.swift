//
//  ScratchMaskView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct ScratchMaskView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    let image: CGImage?
    let isRevealed: Bool
    let animation: Animation?

    var body: some View {
        // Keep only the outgoing snapshot for the duration of the fade.
        Color.clear
            .overlay {
                if !isRevealed {
                    maskContent.transition(.opacity)
                }
            }
            .animation(isRevealed && !reduceMotion ? animation : nil, value: isRevealed)
    }

    @ViewBuilder
    private var maskContent: some View {
        if let image {
            Image(decorative: image, scale: 1).resizable()
        } else {
            // An untouched surface needs no bitmap.
            Color.white
        }
    }
}
