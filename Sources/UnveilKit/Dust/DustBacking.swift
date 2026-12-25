//
//  DustBacking.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 25.12.2026.
//

import SwiftUI

struct DustBacking: View {
    let tint: Color
    let reduceTransparency: Bool

    var body: some View {
        if reduceTransparency {
            Color(white: 0.14).overlay { tint }
        } else {
            Rectangle()
                .fill(.regularMaterial)
                .overlay { tint.opacity(0.25) }
        }
    }
}
