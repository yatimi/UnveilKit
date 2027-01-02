//
//  ScratchRevealView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

/// A rectangular scratch surface with caller-provided content and cover.
///
/// Tap to clear a brush-sized spot. A drag starts after 24 points of movement
/// and includes the path from touch-down. In a scroll view, hold briefly
/// before scratching along the scroll direction.
///
/// Setting `isRevealed` to true starts the reveal. Interaction with the
/// content begins when the cover finishes fading. Reset is immediate.
/// Use ``ScratchState/reset()`` to clear partial scratches while still covered.
/// Layout size or display-scale changes also reset partial progress.
///
/// Coverage is approximate and rectangular, even when you clip the view.
/// The progress callback reports the initial value and subsequent changes.
/// Automatic completion can jump straight to 1 without reporting the threshold.
///
/// The content stays in the hierarchy. Supply sensitive values only after authorization.
@MainActor
public struct ScratchRevealView<Content: View, Cover: View>: View {
    @Binding private var state: ScratchState
    @State private var surface = ScratchSurface()

    private let revealLabel: Text
    private let completion: ScratchRevealCompletion
    private let revealAnimation: Animation?
    private let hapticsEnabled: Bool
    private let brushRadius: CGFloat
    private let onProgressChange: (Double) -> Void
    private let content: Content
    private let cover: Cover
    var isTextSpoiler = false

    /// Creates a scratchable cover over a view.
    ///
    /// - Parameters:
    ///   - isRevealed: Set to true to reveal everything or false to cover it again.
    ///   - brushRadius: Radius in points, fixed per gesture. Invalid values use 24.
    ///   - completion: When to open automatically. Defaults to manual disclosure.
    ///   - revealAnimation: A finite, nonrepeating fade. Pass nil for an instant reveal.
    ///   - hapticsEnabled: Request success feedback on opening, including programmatic reveals.
    ///   - revealLabel: VoiceOver action label for opening without scratching.
    ///   - onProgressChange: Approximate coverage from 0 to 1, delivered on the main actor.
    ///   - content: The hidden view. Its layout determines the card size.
    ///   - cover: The layer to scratch away. Use opaque artwork to conceal the content.
    public init(
        isRevealed: Binding<Bool>,
        brushRadius: CGFloat = 24,
        completion: ScratchRevealCompletion = .manual,
        revealAnimation: Animation? = .easeOut(duration: 0.25),
        hapticsEnabled: Bool = false,
        revealLabel: Text = Text("Reveal content"),
        onProgressChange: @escaping (Double) -> Void = { _ in },
        @ViewBuilder content: () -> Content,
        @ViewBuilder cover: () -> Cover
    ) {
        self.init(
            state: Binding(isRevealed: isRevealed),
            brushRadius: brushRadius, completion: completion, revealAnimation: revealAnimation,
            hapticsEnabled: hapticsEnabled, revealLabel: revealLabel, onProgressChange: onProgressChange,
            content: content, cover: cover
        )
    }

    /// Creates a scratchable cover that can be reset at any point.
    ///
    /// - Parameters:
    ///   - state: Controls disclosure and reset. Automatic and accessible reveals update this binding.
    ///   - brushRadius: Radius in points, fixed per gesture. Invalid values use 24.
    ///   - completion: When to open automatically. Defaults to manual disclosure.
    ///   - revealAnimation: A finite, nonrepeating fade. Pass nil for an instant reveal.
    ///   - hapticsEnabled: Request success feedback on opening, including programmatic reveals.
    ///   - revealLabel: VoiceOver action label for opening without scratching.
    ///   - onProgressChange: Approximate coverage from 0 to 1. Reset reports 0 even if already at 0.
    ///   - content: The hidden view. Its layout determines the card size.
    ///   - cover: The layer to scratch away. Use opaque artwork to conceal the content.
    public init(
        state: Binding<ScratchState>,
        brushRadius: CGFloat = 24,
        completion: ScratchRevealCompletion = .manual,
        revealAnimation: Animation? = .easeOut(duration: 0.25),
        hapticsEnabled: Bool = false,
        revealLabel: Text = Text("Reveal content"),
        onProgressChange: @escaping (Double) -> Void = { _ in },
        @ViewBuilder content: () -> Content,
        @ViewBuilder cover: () -> Cover
    ) {
        self._state = state
        self.revealLabel = revealLabel
        self.completion = completion
        self.revealAnimation = revealAnimation
        self.hapticsEnabled = hapticsEnabled
        self.brushRadius = ScratchSegment(from: .zero, to: .zero, radius: brushRadius) != nil
            ? brushRadius : 24
        self.onProgressChange = onProgressChange
        self.content = content()
        self.cover = cover()
    }

    @ViewBuilder
    private func maskedContent(_ transition: RevealAnimation) -> some View {
        if isTextSpoiler {
            // Reveal glyphs only under erased grain, leaving the surrounding background untouched.
            content.mask {
                Color.white
                    .overlay {
                        ScratchMaskView(surface: surface, state: state)
                            // The cover mask owns the completion. This inverse mask follows its fade.
                            .modifier(transition.withoutCompletion)
                            .blendMode(.destinationOut)
                    }
                    .compositingGroup()
            }
        } else {
            content
        }
    }

    private var revealState: ScratchRevealState {
        ScratchRevealState(state: state, surface: surface, completion: completion)
    }

    public var body: some View {
        RevealTransition(isRevealed: state.isRevealed, animation: revealAnimation) { transition in
            maskedContent(transition)
                .revealInteraction(enabled: transition.isInteractive)
                .overlay {
                    ScratchCoverLayer(
                        state: $state,
                        surface: surface,
                        brushRadius: brushRadius,
                        transition: transition,
                        revealLabel: revealLabel,
                        cover: cover,
                        revealsOnTap: isTextSpoiler
                    )
                }
        }
        .clipped()
        .sensoryFeedback(.success, trigger: state.isRevealed) { wasRevealed, revealed in
            hapticsEnabled && !wasRevealed && revealed
        }
        .onChange(of: revealState, initial: true) { previous, current in
            current.apply(
                from: previous,
                to: surface,
                state: $state,
                onProgressChange: onProgressChange
            )
        }
    }
}
