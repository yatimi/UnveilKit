//
//  ScratchMaskView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct ScratchMaskView: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private let image: CGImage?
    private let state: ScratchState
    private let animation: Animation?

    init(surface: ScratchSurface, state: ScratchState, animation: Animation?) {
        image = state.isRevealed ? nil : surface.image(for: state.resetGeneration)
        self.state = state
        self.animation = animation
    }

    var body: some View {
        // Keep only the outgoing snapshot for the duration of the fade.
        Color.clear
            .overlay {
                if !state.isRevealed {
                    maskContent.transition(.opacity)
                }
            }
            .animation(state.isRevealed && !reduceMotion ? animation : nil, value: state.isRevealed)
            // Cancel an outgoing fade on reset without replacing the caller's content or cover.
            .id(state.resetGeneration)
            .animation(nil, value: state.resetGeneration)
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
