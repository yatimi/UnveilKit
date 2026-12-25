//
//  DustBackingTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 25.12.2026.
//

import SwiftUI
import Testing
@testable import UnveilKit

@MainActor
struct DustBackingTests {
    @Test(arguments: [Color.clear, Color.blue.opacity(0.4)])
    func reduceTransparencyKeepsTheCoverOpaque(tint: Color) throws {
        let renderer = ImageRenderer(content:
            DustBacking(tint: tint, reduceTransparency: true)
                .frame(width: 16, height: 16)
        )
        let image = try #require(renderer.cgImage)
        #expect(try image.alpha(x: 8, y: 8) == 255)
    }
}
