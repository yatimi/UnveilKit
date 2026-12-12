//
//  ScratchTextCover.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI
import UIKit

struct ScratchTextCover: View {
    let text: Text
    let color: Color

    var body: some View {
        color.mask {
            Self.grain.resizable(resizingMode: .tile)
        }
        .mask { SpoilerTextMask(text: text) }
    }

    // One small tile shared across cards. Scratching never regenerates the pattern.
    private static let grain: Image = {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        let image = UIGraphicsImageRenderer(size: CGSize(width: 96, height: 96), format: format).image { context in
            UIColor.white.setFill()
            for _ in 0..<1800 {
                let diameter = CGFloat.random(in: 0.6...1.8)
                context.cgContext.fillEllipse(in: CGRect(
                    x: .random(in: 0..<96), y: .random(in: 0..<96),
                    width: diameter, height: diameter
                ))
            }
        }
        return Image(uiImage: image)
    }()
}
