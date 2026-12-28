//
//  PeelRenderingTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import Testing
import UnveilKit

@MainActor
struct PeelRenderingTests {
    @Test(arguments: [PeelStyle.fold, .curl()])
    func flatStickerLeavesCustomArtworkUntouched(_ style: PeelStyle) throws {
        let view = PeelRevealView(
            isRevealed: .constant(false), style: style, anchor: .left, cornerRadius: 0
        ) {
            Color.black
        } cover: {
            Color.white
        }
        .peelRestingLift(0)
        .peelMaterial(.init(backTint: .red, shadowIntensity: 2, highlightIntensity: 2))
        let image = try render(view)
        for x in [0, 5, 100, 199] {
            let pixel = try image.pixel(x: x, y: 50)
            #expect(pixel.red >= 254)
            #expect(pixel.green >= 254)
            #expect(pixel.blue >= 254)
        }
    }

    @Test func thinStickerKeepsItsDefaultEdgeLiftAndFadesToFlat() throws {
        let view = PeelRevealView(
            isRevealed: .constant(false), style: .fold, anchor: .left, cornerRadius: 0
        ) {
            Color.clear
        } cover: {
            Color.white
        }
        // A 0.38-point pull exposes the first pixel at 3x. Only the 30% cast shadow remains there.
        let lifted = try render(view, height: 4, scale: 3)
        let halfway = try render(view.peelRestingLift(0.5), height: 4, scale: 3)
        let flat = try render(view.peelRestingLift(0), height: 4, scale: 3)
        let alpha = try lifted.alpha(x: 0, y: 6)
        #expect((70...80).contains(alpha))

        // The contact shadow on the white artwork fades before the sticker is completely flat.
        let midtone = try halfway.pixel(x: 6, y: 6).red
        #expect(try lifted.pixel(x: 6, y: 6).red < midtone)
        #expect(try flat.pixel(x: 6, y: 6).red > midtone)
    }

    @Test func matteRemovesTheReflectionFromTheBuiltInCover() throws {
        let view = PeelRevealView(isRevealed: .constant(false)) {
            Color.clear
        } cover: {
            PeelCover(startColor: .black, endColor: .black)
        }
        .peelRestingLift(0)
        let original = try render(view)
        let matte = try render(view.peelMaterial(.matte))
        let glossy = try render(view.peelMaterial(.glossy))
        let bright = try render(view.peelMaterial(.init(highlightIntensity: 2)))
        let reflection = try original.pixel(x: 100, y: 50).red
        #expect(reflection > 10)
        #expect(try glossy.pixel(x: 100, y: 50).red == reflection)
        #expect(try matte.pixel(x: 100, y: 50).red <= 1)
        #expect(try bright.pixel(x: 100, y: 50).red > reflection)
    }

    @Test func tintOnlyColorsTheBackAndKeepsItOpaque() throws {
        let view = quarterOpenSticker(cover: .blue)
        func sticker(tint: Color) throws -> CGImage {
            try render(view.peelMaterial(.init(backTint: tint, shadowIntensity: 0, highlightIntensity: 0)))
        }
        let red = Color(red: 1, green: 0, blue: 0)
        let opaque = try sticker(tint: red)
        let back = try opaque.pixel(x: 75, y: 50)
        let neutral = try sticker(tint: .white)
        let white = try neutral.pixel(x: 75, y: 50)
        let tinted = try sticker(tint: red.opacity(0.5)).pixel(x: 75, y: 50)
        let front = try opaque.pixel(x: 170, y: 50)
        #expect(back.red > 0 && back.green == 0 && back.blue == 0)
        #expect(abs(Int(tinted.red) - Int(back.red)) <= 1)
        #expect(abs(2 * Int(tinted.green) - Int(white.green)) <= 2)
        #expect(abs(2 * Int(tinted.blue) - Int(white.blue)) <= 2)
        #expect(tinted.alpha == 255)
        #expect(try front == neutral.pixel(x: 170, y: 50))
    }

    @Test func mattePreservesTheBendWithoutTheReflectedBand() throws {
        let view = quarterOpenSticker(style: .curl(radius: 16), cover: .black)
        let glossy = try render(view)
        let matte = try render(view.peelMaterial(.matte))
        // The highlight crosses the curved back near x = 64 at this position.
        let reflection = try glossy.pixel(x: 64, y: 50)
        let paper = try matte.pixel(x: 64, y: 50)
        #expect(paper.alpha == 255)
        #expect(paper.red > 0)
        #expect(reflection.red > paper.red)
    }

    @Test(arguments: [
        (PeelAnchor.automatic, 195, 95), (.topLeft, 5, 5), (.topRight, 195, 5),
        (.bottomLeft, 5, 95), (.bottomRight, 195, 95),
        (.left, 5, 50), (.right, 195, 50), (.top, 100, 5), (.bottom, 100, 95)
    ])
    func partialCurlFromFlatExposesTheSelectedAnchor(anchor: PeelAnchor, x: Int, y: Int) throws {
        let view = PeelRevealView(position: .constant(0.25), anchor: anchor, cornerRadius: 0) {
            Color.clear
        } cover: {
            Color.white
        }
        .peelMaterial(.init(shadowIntensity: 0))
        .peelRestingLift(0)
        let image = try render(view)
        #expect(try image.alpha(x: x, y: y) == 0)
        #expect(try image.alpha(x: 200 - x, y: 100 - y) == 255)
    }

    @Test func flatStickerOpensFromTheSelectedEdge() throws {
        let view = quarterOpenSticker(cover: .white)

        // A fold at 25% exposes the first 50 points of this 200-point card.
        let shadow = try render(view)
        let clear = try render(view.peelMaterial(.init(shadowIntensity: 0)))
        let strong = try render(view.peelMaterial(.init(shadowIntensity: 2)))
        let cast = try shadow.alpha(x: 46, y: 50)
        #expect(cast > 0)
        #expect(try strong.alpha(x: 46, y: 50) > cast)
        #expect(try clear.alpha(x: 46, y: 50) == 0)
        #expect(try clear.alpha(x: 75, y: 50) == 255)
        #expect(try clear.alpha(x: 170, y: 50) == 255)
        let contact = try shadow.pixel(x: 105, y: 50).red
        #expect(try clear.pixel(x: 105, y: 50).red > contact)
        #expect(try strong.pixel(x: 105, y: 50).red < contact)
    }

    private func quarterOpenSticker(style: PeelStyle = .fold, cover: Color) -> PeelRevealView<Color, Color> {
        PeelRevealView(
            position: .constant(0.25), style: style, anchor: .left, cornerRadius: 0
        ) {
            Color.clear
        } cover: {
            cover
        }
        .peelRestingLift(0)
    }

    private func render(_ view: some View, height: CGFloat = 100, scale: CGFloat = 1) throws -> CGImage {
        let renderer = ImageRenderer(content: view.frame(width: 200, height: height))
        renderer.scale = scale
        return try #require(renderer.cgImage)
    }
}
