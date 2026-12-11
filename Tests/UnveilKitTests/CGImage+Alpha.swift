//
//  CGImage+Alpha.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import CoreGraphics
import Testing

extension CGImage {
    func alpha(x: Int, y: Int) throws -> UInt8 {
        // ImageRenderer and the scratch bitmap may use different pixel formats.
        let pixel = try #require(cropping(to: CGRect(x: x, y: y, width: 1, height: 1)))
        let context = try #require(CGContext(
            data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(pixel, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        let data = try #require(context.data)
        return data.load(fromByteOffset: 3, as: UInt8.self)
    }
}
