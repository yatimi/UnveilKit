//
//  DustRevealView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

/// A blurred cover that dissolves into drifting particles.
///
/// Tap to reveal the content. Set the binding to `false` to restore the cover immediately.
/// Changing the particle tint replaces the entire field while the view is covered.
/// Use ``DustParticleConfiguration`` to adjust the field. Reduce Motion freezes
/// the particles and skips the reveal animation.
///
/// The content becomes interactive when the backing finishes fading.
/// Particles dissolve independently for up to one second.
///
/// Colors and silhouettes can show through the blur. Supply sensitive content
/// only after authorization.
@MainActor
public struct DustRevealView<Content: View>: View {
    @Binding private var isRevealed: Bool
    private let revealsOnTap: Bool
    private let color: Color
    private let background: Color
    private let particles: DustParticleConfiguration
    private let isAnimated: Bool
    private let revealAnimation: Animation?
    private let revealLabel: Text
    private let content: Content

    /// Creates a particle cover. Blurred colors and silhouettes may remain visible.
    ///
    /// - Parameters:
    ///   - isRevealed: Set to true to reveal the view or false to restore the cover immediately.
    ///   - revealsOnTap: Set to false to open only through the binding. Provide an accessible control.
    ///   - color: Particle tint. Defaults to white.
    ///   - background: Tint for the blur. With Reduce Transparency, the tint overlays an opaque dark base.
    ///   - isAnimated: Whether particles drift while covered. Defaults to true.
    ///   - revealAnimation: A finite, nonrepeating fade. Pass nil to skip the fade and particle dissolution.
    ///   - revealLabel: VoiceOver action label when tap to reveal is enabled.
    ///   - content: The view behind the cover. Its layout determines the card size.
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
        self.init(
            isRevealed: isRevealed, revealsOnTap: revealsOnTap, color: color, background: background,
            particles: .standard, isAnimated: isAnimated, revealAnimation: revealAnimation,
            revealLabel: revealLabel, content: content
        )
    }

    /// Creates a cover with custom dust particles.
    ///
    /// - Parameters:
    ///   - isRevealed: Set to true to reveal the view or false to restore the cover immediately.
    ///   - revealsOnTap: Set to false to open only through the binding. Provide an accessible control.
    ///   - color: Particle tint. Defaults to white.
    ///   - background: Tint for the blur. With Reduce Transparency, the tint overlays an opaque dark base.
    ///   - particles: A preset or custom settings for the particle field.
    ///   - isAnimated: Whether the particle field animates while covered. Reduce Motion freezes it.
    ///   - revealAnimation: A finite, nonrepeating fade. Pass nil to skip the fade and particle dissolution.
    ///   - revealLabel: VoiceOver action label when tap to reveal is enabled.
    ///   - content: The view behind the cover. Its layout determines the card size.
    public init(
        isRevealed: Binding<Bool>,
        revealsOnTap: Bool = true,
        color: Color = .white,
        background: Color = Color(white: 0.14),
        particles: DustParticleConfiguration,
        isAnimated: Bool = true,
        revealAnimation: Animation? = .easeOut(duration: 0.6),
        revealLabel: Text = Text("Reveal content"),
        @ViewBuilder content: () -> Content
    ) {
        self._isRevealed = isRevealed
        self.revealsOnTap = revealsOnTap
        self.color = color
        self.background = background
        self.particles = particles
        self.isAnimated = isAnimated
        self.revealAnimation = revealAnimation
        self.revealLabel = revealLabel
        self.content = content()
    }

    public var body: some View {
        RevealTransition(isRevealed: isRevealed, animation: revealAnimation) { transition in
            content
                .revealInteraction(enabled: transition.isInteractive)
                .overlay {
                    DustCoverLayer(
                        isRevealed: $isRevealed, revealsOnTap: revealsOnTap, color: color, background: background,
                        particles: particles, isAnimated: isAnimated, transition: transition,
                        revealLabel: revealLabel
                    )
                }
        }
        .clipped()
    }
}
