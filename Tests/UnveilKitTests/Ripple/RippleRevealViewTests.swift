//
//  RippleRevealViewTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

@MainActor
struct RippleRevealViewTests {
    @Test(arguments: [false, true], [RippleStyle.circle, .soft, .wave])
    func initiallyReflectsTheBindingWithoutAnAnimation(_ open: Bool, style: RippleStyle) throws {
        let view = RippleRevealView(isRevealed: .constant(open), style: style) {
            Color.white
        } cover: {
            Color.black
        }
        let image = try #require(ImageRenderer(content: view.frame(width: 80, height: 40)).cgImage)
        #expect(try image.pixel(x: 10, y: 10).red == (open ? 255 : 0))
    }

    @Test(arguments: [false, true])
    func instantRevealAndResetKeepTheContentAndGateInteraction(inactive: Bool) throws {
        let marker = Marker()
        func card(_ open: Bool) -> some View {
            RippleRevealView(
                isRevealed: .constant(open), style: .wave, revealsOnTap: false,
                revealAnimation: inactive ? .linear(duration: 5) : nil
            ) {
                Probe(marker: marker)
            } cover: {
                Color.black
            }
            .environment(\.scenePhase, inactive ? .inactive : .active)
        }

        let (host, window) = mount(card(false))
        defer { window.isHidden = true }
        let original = try #require(marker.view)
        #expect(original.isUserInteractionEnabled == false)
        for open in [true, false, true] {
            host.render(card(open))
            #expect(marker.view === original)
            #expect(original.isUserInteractionEnabled == open)
        }
    }

    @Test(arguments: [RippleStyle.circle, .soft, .wave])
    func resetAndInactivityInterruptAnActiveReveal(_ style: RippleStyle) throws {
        let marker = Marker()
        func card(_ open: Bool, scene: ScenePhase = .active) -> some View {
            RippleRevealView(
                isRevealed: .constant(open), style: style, revealAnimation: .linear(duration: 5)
            ) {
                Probe(marker: marker)
            } cover: {
                Color.indigo.onAppear { marker.appearances += 1 }
            }
            .environment(\.scenePhase, scene)
        }

        let (host, window) = mount(card(false))
        defer { window.isHidden = true }
        let original = try #require(marker.view)
        for open in [true, false, true] {
            host.render(card(open))
            #expect(original.isUserInteractionEnabled == (open && marker.reduceMotion))
        }
        #expect(marker.appearances == (marker.reduceMotion ? 2 : 1))

        host.render(card(true, scene: .inactive))
        #expect(original.isUserInteractionEnabled)
        host.render(card(true, scene: .active))
        #expect(marker.view === original)
        #expect(original.isUserInteractionEnabled)
    }

    @Test(arguments: [RippleStyle.circle, .soft, .wave])
    func openingAndSpringOvershootKeepTheSameCover(_ style: RippleStyle) {
        let marker = Marker()
        let opening = RipplePhase.opening(id: UUID(), style: style, origin: .center)
        func frame(_ phase: RipplePhase, _ progress: CGFloat) -> some View {
            // Changing the next style must not replace the active cover.
            let nextStyle: RippleStyle = style == .wave ? .circle : .wave
            var effect = RippleEffect(
                phase: phase, style: progress > 0 ? nextStyle : style,
                size: CGSize(width: 240, height: 150), displayScale: 2
            )
            effect.animatableData = progress
            return Color.indigo.onAppear { marker.appearances += 1 }.modifier(effect)
        }

        let (host, window) = mount(frame(.covered, 0))
        defer { window.isHidden = true }
        for progress: CGFloat in [0, 0.01, 0.4, 0.99, 1, 1.1, 0.98] {
            host.render(frame(opening, progress))
            #expect(marker.appearances == 1, "Progress \(progress)")
        }
    }

    @Test func staleCompletionCannotRevealAResetOrNewCard() {
        let first = UUID()
        let second = UUID()
        var phase = RipplePhase(isRevealed: false)
        phase.finish(first)
        #expect(phase == .covered)
        let next = RipplePhase.opening(id: second, style: .wave, origin: .bottomTrailing)
        phase = next
        phase.finish(first)
        #expect(phase == next)
        phase.finish(second)
        #expect(phase == .revealed)
    }

    private func mount<V: View>(_ rootView: V) -> (UIHostingController<V>, UIWindow) {
        let host = UIHostingController(rootView: rootView)
        let window = UIWindow()
        window.frame = CGRect(x: 0, y: 0, width: 240, height: 150)
        window.rootViewController = host
        window.isHidden = false
        host.view.layoutIfNeeded()
        return (host, window)
    }

    private final class Marker {
        var appearances = 0
        var reduceMotion = false
        weak var view: UIView?
    }

    private struct Probe: UIViewRepresentable {
        let marker: Marker

        func makeUIView(context: Context) -> UIView {
            let view = UIView()
            marker.view = view
            return view
        }

        func updateUIView(_ view: UIView, context: Context) {
            marker.reduceMotion = context.environment.accessibilityReduceMotion
            view.isUserInteractionEnabled = context.environment.isEnabled
        }
    }
}

private extension UIHostingController {
    func render(_ next: Content) {
        rootView = next
        // An in-flight animation can defer layout until the next display refresh.
        view.setNeedsLayout()
        view.layoutIfNeeded()
    }
}
