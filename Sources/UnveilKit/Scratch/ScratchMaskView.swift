//
//  ScratchMaskView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct ScratchMaskView: View {
    let image: CGImage?

    var body: some View {
        if let image {
            Image(decorative: image, scale: 1).resizable()
        } else {
            // Keep content covered before layout or if allocation fails.
            Color.white
        }
    }
}
