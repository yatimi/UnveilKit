//
//  RippleArtwork.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI
import UnveilKit

struct RippleArtwork: View {
    enum Finish: String, CaseIterable {
        case solid = "Solid"
        case gradient = "Gradient"
        case foil = "Foil"
    }

    let finish: Finish
    let revealsOnTap: Bool

    var body: some View {
        background
            .overlay {
                VStack(spacing: 10) {
                    Image(systemName: "water.waves")
                        .font(.largeTitle)
                    Text(revealsOnTap ? "Tap to reveal" : "Hidden landscape")
                        .font(.headline)
                        .multilineTextAlignment(.center)
                }
                .foregroundStyle(finish == .foil ? Color.black : Color.white)
                .padding()
            }
            .clipped()
    }

    @ViewBuilder
    private var background: some View {
        switch finish {
        case .solid:
            Color.indigo
        case .gradient:
            LinearGradient(
                colors: [
                    Color(red: 0.08, green: 0.73, blue: 0.8),
                    Color(red: 0.12, green: 0.27, blue: 0.66),
                    Color(red: 0.26, green: 0.12, blue: 0.55)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            .overlay {
                Canvas { context, size in
                    let center = CGPoint(x: size.width * 0.16, y: size.height * 0.76)
                    for index in 1...14 {
                        let radius = size.width * CGFloat(index) / 15
                        let bounds = CGRect(x: center.x - radius, y: center.y - radius,
                                            width: radius * 2, height: radius * 2)
                        context.stroke(Path(ellipseIn: bounds), with: .color(.white.opacity(0.16)), lineWidth: 1)
                    }
                }
            }
        case .foil:
            FoilCover(tint: .cyan)
        }
    }
}
