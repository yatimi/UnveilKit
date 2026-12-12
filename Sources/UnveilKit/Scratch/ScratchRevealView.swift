//
//  ScratchRevealView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

/// A rectangular scratch surface with caller-provided content and cover.
/// Setting `isRevealed` to true removes the cover; setting it back resets it.
/// Change the view's identity to reset a partially scratched surface.
/// Layout size or display-scale changes also reset partial progress.
/// Coverage is approximate and rectangular, even when the caller clips the view.
/// This is a visual effect, not a security boundary: content stays in the hierarchy.
@MainActor
public struct ScratchRevealView<Content: View, Cover: View>: View {
    @Binding private var isRevealed: Bool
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
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    /// Radius is in points, fixed per gesture. Invalid radii fall back to 24 points.
    /// Progress callbacks run on the main actor. Completion defaults to manual.
    /// Pass nil for `revealAnimation` to reveal immediately. Reduce Motion always
    /// disables the opening animation; resetting the cover is immediate.
    /// `revealLabel` names the covered surface for assistive technologies, even
    /// when the cover contains only a color or decorative image.
    /// Haptics are opt-in and requested only when the binding changes to true,
    /// including programmatic and accessibility reveals, on supported devices.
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
        self._isRevealed = isRevealed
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
    private var maskedContent: some View {
        if isTextSpoiler {
            // Reveal glyphs only under erased grain, leaving the surrounding background untouched.
            content.mask {
                Color.white
                    .overlay {
                        ScratchMaskView(image: surface.image)
                            .opacity(isRevealed ? 0 : 1)
                            .animation(isRevealed && !reduceMotion ? revealAnimation : nil, value: isRevealed)
                            .blendMode(.destinationOut)
                    }
                    .compositingGroup()
            }
        } else {
            content
        }
    }

    public var body: some View {
        maskedContent
            .disabled(!isRevealed)
            .accessibilityHidden(!isRevealed)
            .allowsHitTesting(isRevealed)
            .overlay {
                ScratchCoverLayer(
                    isRevealed: $isRevealed,
                    surface: surface,
                    brushRadius: brushRadius,
                    revealAnimation: revealAnimation,
                    revealLabel: revealLabel,
                    cover: cover,
                    revealsOnTap: isTextSpoiler
                )
            }
            .clipped()
            .onChange(of: surface.progress) {
                guard !isRevealed else { return }
                if completion.shouldReveal(progress: surface.progress) {
                    isRevealed = true
                } else {
                    onProgressChange(surface.progress)
                }
            }
            .onChange(of: completion) {
                if !isRevealed && completion.shouldReveal(progress: surface.progress) {
                    isRevealed = true
                }
            }
            .sensoryFeedback(.success, trigger: isRevealed) { wasRevealed, revealed in
                hapticsEnabled && !wasRevealed && revealed
            }
            .onChange(of: isRevealed, initial: true) { wasRevealed, isRevealed in
                if isRevealed {
                    surface.endStroke()
                    onProgressChange(1)
                } else if wasRevealed {
                    // A nonzero progress change already delivers the reset callback.
                    let needsCallback = surface.progress == 0
                    surface.reset()
                    if needsCallback { onProgressChange(0) }
                } else {
                    onProgressChange(surface.progress)
                }
            }
    }
}
