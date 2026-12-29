//
//  FoilCover.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

/// A decorative metallic cover with an optional moving reflection.
/// Use it as the cover of a ``ScratchRevealView`` or as a standalone background.
/// Scratch, peel and ripple covers pause the reflection when revealed. Reduce Motion
/// and inactive scenes also use a static finish.
@MainActor
public struct FoilCover: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.isRevealCoverHidden) private var isHidden
    @State private var isVisible = false

    private let tint: Color
    private let isAnimated: Bool

    /// Creates a metallic finish that fills its proposed size.
    ///
    /// - Parameters:
    ///   - tint: Base color of the foil. Defaults to gray.
    ///   - isAnimated: Whether the highlight moves. Defaults to false. Reduce Motion pauses it.
    public init(tint: Color = .gray, isAnimated: Bool = false) {
        self.tint = tint
        self.isAnimated = isAnimated
    }

    public var body: some View {
        Group {
            if isAnimated && !isHidden && !reduceMotion && scenePhase == .active && isVisible {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { context in
                    let phase = context.date.timeIntervalSinceReferenceDate
                        .truncatingRemainder(dividingBy: 6) / 6
                    FoilSurface(tint: tint, highlight: 0.5 - 0.65 * cos(phase * 2 * .pi))
                }
            } else {
                FoilSurface(tint: tint, highlight: 0.35)
            }
        }
        .clipped()
        .accessibilityHidden(true)
        .onAppear { isVisible = true }
        .onDisappear { isVisible = false }
    }
}

extension EnvironmentValues {
    @Entry var isRevealCoverHidden = false
}

#Preview {
    FoilCover(tint: .orange)
        .frame(width: 320, height: 220)
        .clipShape(.rect(cornerRadius: 28))
        .padding()
}
