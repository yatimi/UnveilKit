//
//  PeelRevealView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI

/// A sticker that peels away to reveal a SwiftUI view.
///
/// Drag inward, use the accessibility action, or set the binding to `true`.
/// Set it to `false` to replace the sticker. Drag recognition starts after
/// 24 points of movement, even for a smaller release threshold. In a scroll
/// view, hold briefly before peeling along the scroll direction.
///
/// The content becomes interactive once the sticker finishes opening.
/// Moving the position below 1 disables interaction immediately.
///
/// A lifted corner can expose part of the view at rest. Keep sensitive
/// content out of the hierarchy until authorized.
///
/// ```swift
/// PeelRevealView(isRevealed: $revealed, revealLabel: Text("Reveal code")) {
///     Text("UNVEIL20").frame(maxWidth: .infinity, minHeight: 160)
/// }
/// ```
@MainActor
public struct PeelRevealView<Content: View, Cover: View>: View {
    @Binding private var position: Double
    private let style: PeelStyle
    private let anchor: PeelAnchor
    private var material: PeelMaterial = .glossy
    private var restingLift: Double = 1
    private let threshold: Double
    private let cornerRadius: CGFloat
    private let animation: Animation?
    private let hapticsEnabled: Bool
    private let revealLabel: Text
    private let content: Content
    private let cover: Cover

    /// Creates a sticker controlled by a Boolean binding.
    ///
    /// - Parameters:
    ///   - isRevealed: Set to true to open the sticker or false to cover the view again.
    ///   - style: A rounded curl by default. Choose `.fold` for a sharp crease.
    ///   - anchor: Where to start peeling. Defaults to the nearest corner at touch-down.
    ///   - revealThreshold: Inward drag as a fraction of the card span along the pull.
    ///     Release at or beyond this fraction to open. Values outside (0, 1] use 0.38.
    ///   - cornerRadius: Corner radius of the card and its folded back in points.
    ///     Use zero for square corners. Invalid values use 24.
    ///   - revealAnimation: A finite, nonrepeating animation for opening and resetting.
    ///     Pass `nil` for instant changes. Reduce Motion disables automatic animations.
    ///   - hapticsEnabled: Request success feedback on opening. Defaults to false.
    ///   - revealLabel: VoiceOver action label while covered. Avoid including the hidden value.
    ///   - content: The view underneath. Its layout determines the card size.
    ///   - cover: Decorative SwiftUI artwork. Defaults to ``PeelCover``. Use an opaque
    ///     background to conceal the content. UIKit-backed views may not render in the shader.
    public init(
        isRevealed: Binding<Bool>,
        style: PeelStyle = .curl(),
        anchor: PeelAnchor = .automatic,
        revealThreshold: Double = 0.38,
        cornerRadius: CGFloat = 24,
        revealAnimation: Animation? = .easeInOut(duration: 0.52),
        hapticsEnabled: Bool = false,
        revealLabel: Text = Text("Reveal content"),
        @ViewBuilder content: () -> Content,
        @ViewBuilder cover: () -> Cover = { PeelCover() }
    ) {
        self.init(
            position: Binding(
                get: { isRevealed.wrappedValue ? 1 : 0 },
                set: { isRevealed.wrappedValue = $0 == 1 }
            ),
            style: style, anchor: anchor, revealThreshold: revealThreshold,
            cornerRadius: cornerRadius, revealAnimation: revealAnimation,
            hapticsEnabled: hapticsEnabled, revealLabel: revealLabel,
            content: content, cover: cover
        )
    }

    /// Creates a sticker that can also be positioned by a slider.
    ///
    /// - Parameters:
    ///   - position: Resting position from 0 (covered) to 1 (open). A short drag
    ///     returns here. A completed drag writes 1. The binding stays at rest during a drag.
    ///     The release threshold depends on the drag distance alone, regardless of the starting position.
    ///     Values are clamped for display. Nonfinite values display the closed sticker.
    ///   - style: A rounded curl by default. Choose `.fold` for a sharp crease.
    ///   - anchor: Where to start peeling. Defaults to the nearest corner at touch-down.
    ///   - revealThreshold: Inward drag as a fraction of the card span along the pull.
    ///     Release at or beyond this fraction to open. Values outside (0, 1] use 0.38.
    ///   - cornerRadius: Corner radius of the card and its folded back in points.
    ///     Use zero for square corners. Invalid values use 24.
    ///   - revealAnimation: A finite, nonrepeating animation for opening and resetting.
    ///     Pass `nil` for instant changes. Reduce Motion disables automatic animations.
    ///   - hapticsEnabled: Request success feedback on opening. Defaults to false.
    ///   - revealLabel: VoiceOver action label while covered. Avoid including the hidden value.
    ///   - content: The view underneath. Its layout determines the card size.
    ///   - cover: Decorative SwiftUI artwork. Defaults to ``PeelCover``. Use an opaque
    ///     background to conceal the content. UIKit-backed views may not render in the shader.
    public init(
        position: Binding<Double>,
        style: PeelStyle = .curl(),
        anchor: PeelAnchor = .automatic,
        revealThreshold: Double = 0.38,
        cornerRadius: CGFloat = 24,
        revealAnimation: Animation? = .easeInOut(duration: 0.52),
        hapticsEnabled: Bool = false,
        revealLabel: Text = Text("Reveal content"),
        @ViewBuilder content: () -> Content,
        @ViewBuilder cover: () -> Cover = { PeelCover() }
    ) {
        _position = position
        self.style = style
        self.anchor = anchor
        threshold = revealThreshold
        self.cornerRadius = cornerRadius.isFinite && cornerRadius >= 0
            ? min(cornerRadius, CGFloat(Float.greatestFiniteMagnitude)) : 24
        animation = revealAnimation
        self.hapticsEnabled = hapticsEnabled
        self.revealLabel = revealLabel
        self.content = content()
        self.cover = cover()
    }

    /// Sets the sticker's back tint, shadows and highlights.
    ///
    /// The default is ``PeelMaterial/glossy``. A custom cover keeps its own
    /// artwork. Only ``PeelCover`` adjusts its front reflections to the material.
    ///
    /// - Parameter material: The lighting and back tint for the sticker.
    /// - Returns: A sticker with the selected finish.
    public func peelMaterial(_ material: PeelMaterial) -> Self {
        var copy = self
        copy.material = material
        return copy
    }

    /// Sets how far the selected corner or edge lifts when the sticker is closed.
    ///
    /// Use 0 for a flat sticker or 1 for the original lift. Finite values are
    /// clamped to 0...1 and nonfinite values use 1. This leaves the drag
    /// threshold and the position binding unchanged.
    ///
    /// - Parameter amount: The fraction of the original lift to keep.
    /// - Returns: A sticker with the adjusted resting lift.
    public func peelRestingLift(_ amount: Double) -> Self {
        var copy = self
        copy.restingLift = amount
        return copy
    }

    var progress: Double {
        let value = position
        return value.isFinite ? min(1, max(0, value)) : 0
    }

    public var body: some View {
        let displayedProgress = progress
        let open = displayedProgress == 1
        RevealTransition(isRevealed: open, animation: animation, animatesReset: true) { transition in
            content
                .revealInteraction(enabled: transition.isInteractive)
                .overlay {
                    PeelCoverLayer(
                        progress: displayedProgress, reveal: { position = 1 },
                        style: style, anchor: anchor, material: material,
                        restingLift: restingLift, threshold: threshold,
                        cornerRadius: cornerRadius, transition: transition, revealLabel: revealLabel,
                        cover: cover
                    )
                }
        }
        .clipShape(.rect(cornerRadius: cornerRadius, style: .circular))
        .sensoryFeedback(.success, trigger: open) { _, revealed in
            hapticsEnabled && revealed
        }
    }
}
