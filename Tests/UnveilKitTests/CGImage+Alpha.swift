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
        try pixel(x: x, y: y).alpha
    }

    func pixel(x: Int, y: Int) throws -> (red: UInt8, green: UInt8, blue: UInt8, alpha: UInt8) {
        // ImageRenderer and the scratch bitmap may use different pixel formats.
        let pixel = try #require(cropping(to: CGRect(x: x, y: y, width: 1, height: 1)))
        let context = try #require(CGContext(
            data: nil, width: 1, height: 1, bitsPerComponent: 8, bytesPerRow: 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGBitmapInfo.byteOrder32Big.rawValue | CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(pixel, in: CGRect(x: 0, y: 0, width: 1, height: 1))
        return try withExtendedLifetime(context) {
            let bytes = try #require(context.data).assumingMemoryBound(to: UInt8.self)
            return (bytes[0], bytes[1], bytes[2], bytes[3])
        }
    }
}
