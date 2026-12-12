//
//  DustRevealView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

/// Reveals content with a dissolving cover through a field of drifting particles.
/// Tap to open; set the binding to false to cover the content again immediately.
/// Existing particles dissolve as the blurred cover fades. This visual effect
/// keeps content in the hierarchy and is not a security boundary.
@MainActor
public struct DustRevealView<Content: View>: View {
    @Binding private var isRevealed: Bool
    private let revealsOnTap: Bool
    private let color: Color
    private let background: Color
    private let isAnimated: Bool
    private let revealAnimation: Animation?
    private let revealLabel: Text
    private let content: Content

    /// `background` tints the blurred material and becomes the solid cover when
    /// Reduce Transparency is enabled. Blurred colors and silhouettes remain visible.
    /// Set `revealsOnTap` to false for binding-only disclosure. The host owns authorization.
    /// `isAnimated` controls drift while covered. Pass nil for `revealAnimation` for an instant reveal.
    /// Particle dissolution takes up to one second; `revealAnimation` controls the backing fade.
    /// Reduce Motion disables both. Inactive scenes pause covered particles and finish any dissolution.
    public init(
        isRevealed: Binding<Bool>,
        revealsOnTap: Bool = true,
        color: Color = .white,
        background: Color = Color(white: 0.14),
        isAnimated: Bool = true,
        revealAnimation: Animation? = .easeOut(duration: 0.6),
        revealLabel: Text = Text("Reveal content"),
        @ViewBuilder content: () -> Content
    ) {
        self._isRevealed = isRevealed
        self.revealsOnTap = revealsOnTap
        self.color = color
        self.background = background
        self.isAnimated = isAnimated
        self.revealAnimation = revealAnimation
        self.revealLabel = revealLabel
        self.content = content()
    }

    public var body: some View {
        content
            .disabled(!isRevealed)
            .accessibilityHidden(!isRevealed)
            .allowsHitTesting(isRevealed)
            .overlay {
                DustCoverLayer(
                    isRevealed: $isRevealed, revealsOnTap: revealsOnTap, color: color, background: background,
                    isAnimated: isAnimated, revealAnimation: revealAnimation,
                    revealLabel: revealLabel
                )
            }
            .clipped()
    }
}
