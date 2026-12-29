//
//  RippleRevealView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

/// A cover that opens in a circle from a tap or a fixed point.
///
/// Set the binding to true to open the cover or false to restore it immediately.
/// Changes to ``RippleStyle`` and ``RippleOrigin`` take effect on the next reveal.
///
/// The content determines the size and stays in the hierarchy. Only supply sensitive
/// content after granting access.
///
/// ```swift
/// RippleRevealView(isRevealed: $revealed, style: .wave, revealLabel: Text("Reveal reward")) {
///     Text("Free coffee").frame(maxWidth: .infinity, minHeight: 160)
/// } cover: {
///     Rectangle().fill(.indigo.gradient)
/// }
/// ```
@MainActor
public struct RippleRevealView<Content: View, Cover: View>: View {
    @Binding private var isRevealed: Bool
    @State private var phase: RipplePhase

    private let style: RippleStyle
    private let origin: RippleOrigin
    private let revealsOnTap: Bool
    private let revealAnimation: Animation?
    private let hapticsEnabled: Bool
    private let revealLabel: Text
    private let content: Content
    private let cover: Cover

    /// Creates a ripple that expands to the farthest corner of the cover.
    ///
    /// - Parameters:
    ///   - isRevealed: True when disclosure is requested. An initially open view skips the animation.
    ///   - style: The appearance of the expanding edge. Defaults to a sharp circle.
    ///   - origin: Start at the tap by default, or at the center when no tap is available.
    ///   - revealsOnTap: Set to false to open only through the binding. Provide an accessible control.
    ///   - revealAnimation: A finite, nonrepeating animation. Pass nil to open instantly.
    ///     Reduce Motion skips the animation. Leaving the active scene finishes it immediately.
    ///   - hapticsEnabled: Request success feedback on opening, including programmatic reveals.
    ///   - revealLabel: VoiceOver action label. Avoid including the hidden value.
    ///   - content: The view to reveal. Interaction waits for the animation to finish,
    ///     including any spring settling.
    ///   - cover: Decorative artwork. Use an opaque background to conceal the content.
    public init(
        isRevealed: Binding<Bool>,
        style: RippleStyle = .circle,
        origin: RippleOrigin = .touch,
        revealsOnTap: Bool = true,
        revealAnimation: Animation? = .easeOut(duration: 0.55),
        hapticsEnabled: Bool = false,
        revealLabel: Text = Text("Reveal content"),
        @ViewBuilder content: () -> Content,
        @ViewBuilder cover: () -> Cover
    ) {
        _isRevealed = isRevealed
        _phase = State(initialValue: RipplePhase(isRevealed: isRevealed.wrappedValue))
        self.style = style
        self.origin = origin
        self.revealsOnTap = revealsOnTap
        self.revealAnimation = revealAnimation
        self.hapticsEnabled = hapticsEnabled
        self.revealLabel = revealLabel
        self.content = content()
        self.cover = cover()
    }

    public var body: some View {
        content
            .revealInteraction(isRevealed: isRevealed && phase == .revealed)
            .overlay {
                RippleCoverLayer(
                    isRevealed: $isRevealed, phase: $phase, style: style, origin: origin,
                    revealsOnTap: revealsOnTap, animation: revealAnimation, revealLabel: revealLabel,
                    cover: cover
                )
            }
            .clipped()
            .sensoryFeedback(.success, trigger: isRevealed) { _, revealed in
                hapticsEnabled && revealed
            }
    }
}
