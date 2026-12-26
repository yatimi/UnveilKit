//
//  TextSpoilerTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

@MainActor
struct TextSpoilerTests {
    @Test func resettingScratchStateHidesTheGlyphsAgain() throws {
        var state = ScratchState(isRevealed: true)
        func hasVisibleText() throws -> Bool {
            // Transparent grain isolates the underlying glyph mask.
            let image = try render(Text(verbatim: "MMMM").scratchSpoiler(state: .constant(state), color: .clear))
            return try (0..<image.width).contains { x in
                try image.alpha(x: x, y: image.height / 2) > 0
            }
        }

        #expect(try hasVisibleText())
        state.reset()
        #expect(try !hasVisibleText())
    }

    @Test func scratchGrainFollowsEachLineWithoutASolidBacking() throws {
        let message = Text(verbatim: "A longer first line\nEnd")
        let hidden = try render(message.scratchSpoiler(isRevealed: .constant(false)))
        let plain = try render(message)
        #expect(hidden.width == plain.width)
        #expect(hidden.height == plain.height)

        // Sample regions instead of a single pixel because the grain is sparse.
        let top = hidden.height / 4
        let bottom = 3 * hidden.height / 4
        let left = 0..<(hidden.width / 5)
        let right = (hidden.width / 2)..<hidden.width
        for y in [top, bottom] {
            let samples = try [y - 4, y, y + 4].flatMap { row in
                try left.map { try hidden.alpha(x: $0, y: row) }
            }
            #expect(samples.contains { $0 > 0 })
            #expect(samples.contains(0))
        }
        let first = try right.map { try hidden.alpha(x: $0, y: top) }
        let second = try right.map { try hidden.alpha(x: $0, y: bottom) }
        #expect(first.allSatisfy { $0 == 0 } != second.allSatisfy { $0 == 0 })
    }

    @Test(arguments: [DynamicTypeSize.large, .accessibility3])
    func singleLineMaskStaysCentered(size: DynamicTypeSize) throws {
        let hint = Text(verbatim: "Look under the bridge.")
        let renderer = ImageRenderer(content:
            SpoilerTextMask(text: hint)
                .dynamicTypeSize(size)
                .environment(\.displayScale, 3)
        )
        renderer.scale = 3
        let image = try #require(renderer.cgImage)
        #expect(try image.alpha(x: image.width / 2, y: image.height / 2) > 0)
    }

    @Test(arguments: [0.5, 1.0])
    func maskHonorsMinimumScaleFactor(_ scale: CGFloat) throws {
        let text = Text(verbatim: "MMMMMMMMMMMMMMMM")
        let plain = try render(text.lineLimit(1).minimumScaleFactor(scale).frame(width: 180))
        let mask = try render(
            SpoilerTextMask(text: text).lineLimit(1).minimumScaleFactor(scale).frame(width: 180)
        )
        #expect(mask.height == plain.height)
    }

    @Test func scaledMaskPreservesTheGapBetweenWords() throws {
        // Both words fit only when the mask inherits the caller's scale factor.
        let message = Text(verbatim: "MMMMMM\u{2003}\u{2003}\u{2003}MMMMMM")
        let mask = try render(
            SpoilerTextMask(text: message)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(width: 150)
        )
        let y = mask.height / 2
        #expect(try mask.alpha(x: mask.width / 4, y: y) > 0)
        #expect(try mask.alpha(x: mask.width / 2, y: y) == 0)
        #expect(try mask.alpha(x: 3 * mask.width / 4, y: y) > 0)
    }

    @Test(arguments: [false, true])
    func spoilersRespectTheSameLineLimitAsPlainText(revealed: Bool) {
        // Measure the live layout because ImageRenderer skips the UIKit particle layer.
        func height(of view: some View) -> CGFloat {
            let host = UIHostingController(rootView: view.font(.system(size: 20)).lineLimit(1))
            return host.sizeThatFits(in: CGSize(width: 180, height: 500)).height
        }

        let message = Text(verbatim: "Take the long way home. There’s a little bookshop just past the bridge.")
        let plain = height(of: message)
        #expect(height(of: message.dustSpoiler(isRevealed: .constant(revealed))) == plain)
        #expect(height(of: message.scratchSpoiler(isRevealed: .constant(revealed))) == plain)
    }

    private func render(_ view: some View) throws -> CGImage {
        let renderer = ImageRenderer(content: view.font(.system(size: 20)).lineSpacing(6))
        renderer.scale = 2
        return try #require(renderer.cgImage)
    }
}
