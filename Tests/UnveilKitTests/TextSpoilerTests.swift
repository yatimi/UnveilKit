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

    @Test(arguments: [false, true])
    func spoilersRespectTheSameLineLimitAsPlainText(revealed: Bool) throws {
        let message = Text(verbatim: "Take the long way home. There’s a little bookshop just past the bridge.")
        let plain = try render(message.lineLimit(1).frame(width: 180))
        let dust = try render(
            message.dustSpoiler(isRevealed: .constant(revealed)).lineLimit(1).frame(width: 180)
        )
        let scratch = try render(
            message.scratchSpoiler(isRevealed: .constant(revealed)).lineLimit(1).frame(width: 180)
        )
        #expect(dust.height == plain.height)
        #expect(scratch.height == plain.height)
    }

    private func render(_ view: some View) throws -> CGImage {
        let renderer = ImageRenderer(content: view.font(.system(size: 20)).lineSpacing(6))
        renderer.scale = 2
        return try #require(renderer.cgImage)
    }
}
