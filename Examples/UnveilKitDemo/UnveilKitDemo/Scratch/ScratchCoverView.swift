//
//  ScratchCoverView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI
import UnveilKit

struct ScratchCoverView: View {
    let cover: ScratchSettings.Cover

    var body: some View {
        background.overlay {
            Label("Scratch here", systemImage: "hand.draw.fill")
                .font(.headline)
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 18)
                .padding(.vertical, 12)
                .background(.black.opacity(0.75), in: .rect(cornerRadius: 24))
                .padding()
        }
    }

    @ViewBuilder
    private var background: some View {
        switch cover.finish {
        case .solid:
            cover.solidColor
        case .gradient:
            LinearGradient(
                colors: [cover.startColor, cover.endColor],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        case .foil:
            FoilCover(tint: cover.foilTint, isAnimated: cover.reflection)
        }
    }
}
