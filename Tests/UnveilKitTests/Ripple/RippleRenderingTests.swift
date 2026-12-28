//
//  RippleRenderingTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

@MainActor
struct RippleRenderingTests {
    private let size = CGSize(width: 200, height: 100)

    @Test(arguments: [RippleStyle.circle, .soft, .wave])
    func cornersOpenFromTheSelectedPointOnly(_ style: RippleStyle) throws {
        let image = try render(style, progress: 0.25, origin: .topLeading)
        #expect(try image.alpha(x: 5, y: 5) == 0)
        #expect(try image.alpha(x: 195, y: 95) == 255)
        let rtl = try render(style, progress: 0.25, origin: .topTrailing, direction: .rightToLeft)
        #expect(try rtl.alpha(x: 195, y: 5) == 0)
        #expect(try rtl.alpha(x: 5, y: 5) == 255)
    }

    @Test(arguments: [RippleStyle.circle, .soft, .wave])
    func endpointsHandleAnimationOvershootAndClearAllCorners(_ style: RippleStyle) throws {
        for progress: CGFloat in [-0.1, 0, 1, 1.1] {
            let image = try render(style, progress: progress, origin: .topLeading, background: .white)
            for x in [0, 199] {
                for y in [0, 99] {
                    let pixel = try image.pixel(x: x, y: y)
                    if progress <= 0 {
                        #expect((126...129).contains(pixel.red))
                    } else {
                        #expect(pixel.red == 255)
                    }
                }
            }
        }
    }

    @Test func softEdgeFeathersOnlyTheMovingBoundary() throws {
        let sharp = try render(.circle, progress: 0.4)
        let soft = try render(.soft, progress: 0.4)
        #expect(try sharp.alpha(x: 80, y: 50) == 0)
        let edge = try soft.alpha(x: 80, y: 50)
        #expect(edge > 0 && edge < 255)
        #expect(try soft.alpha(x: 40, y: 50) == 0)
        #expect(try soft.alpha(x: 100, y: 50) == 255)
    }

    @Test func waveAddsACrestAndTroughOnSolidArtwork() throws {
        let image = try render(.wave, progress: 0.4)
        // The circular front crosses y = 50 at x ≈ 83, followed by an 18-point band.
        let original = try image.pixel(x: 150, y: 50).red
        #expect(try image.pixel(x: 84, y: 50).red > original)
        #expect(try image.pixel(x: 90, y: 50).red < original)
        #expect(try image.alpha(x: 40, y: 50) == 0)
        #expect(try image.alpha(x: 90, y: 50) == 255)
    }

    @Test func waveRefractsArtworkAcrossTheBoundary() throws {
        // The black half ends at x = 88. Refraction pulls the white half past x = 86.
        let image = try render(.wave, progress: 0.4) {
            HStack(spacing: 0) {
                Color.black.frame(width: 88)
                Color.white
            }
        }
        #expect(try image.pixel(x: 86, y: 50).red > 200)
        #expect(try image.pixel(x: 150, y: 50).red == 255)
    }

    @Test(arguments: [1, 2, 3])
    func refractionDoesNotExposeTransparentPadding(scale: Int) throws {
        // The refracted band crosses the outermost pixels before the cutout reaches them.
        let top = try render(.wave, progress: 0.5, origin: .center, scale: scale)
        let side = try render(.wave, progress: 0.85, origin: .center, scale: scale)
        for y in [0, top.height - 1] {
            #expect(try top.alpha(x: 64 * scale, y: y) == 255)
        }
        for x in [0, side.width - 1] {
            #expect(try side.alpha(x: x, y: 23 * scale) == 255)
        }
    }

    private func render<Cover: View>(
        _ style: RippleStyle, progress: CGFloat, origin: UnitPoint = .leading,
        direction: LayoutDirection = .leftToRight, background: Color = .clear, scale: Int = 1,
        @ViewBuilder cover: () -> Cover = { Color(white: 0.5) }
    ) throws -> CGImage {
        let phase = RipplePhase.opening(id: UUID(), style: style, origin: origin)
        var effect = RippleEffect(phase: phase, style: style, size: size, displayScale: CGFloat(scale))
        effect.animatableData = progress
        let view = cover()
            .modifier(effect)
            .frame(width: size.width, height: size.height)
            .background(background)
            .environment(\.layoutDirection, direction)
        let renderer = ImageRenderer(content: view)
        renderer.scale = CGFloat(scale)
        return try #require(renderer.cgImage)
    }
}
