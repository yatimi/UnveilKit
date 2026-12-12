//
//  FoilSurface.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

struct FoilSurface: View {
    let tint: Color
    let highlight: Double

    var body: some View {
        ZStack {
            LinearGradient(
                stops: [
                    .init(color: Color(white: 0.38), location: 0),
                    .init(color: Color(white: 0.92), location: 0.22),
                    .init(color: Color(white: 0.62), location: 0.38),
                    .init(color: Color(white: 0.97), location: 0.52),
                    .init(color: Color(white: 0.52), location: 0.7),
                    .init(color: Color(white: 0.84), location: 1)
                ],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            tint.opacity(0.35).blendMode(.color)
            AngularGradient(
                colors: [.cyan, .purple, .pink, .orange, .yellow, .cyan],
                center: UnitPoint(x: highlight, y: 0.35),
                startAngle: .degrees(-45), endAngle: .degrees(315)
            )
            .blendMode(.softLight)
            .opacity(0.5)
            LinearGradient(
                stops: [
                    .init(color: .clear, location: 0),
                    .init(color: .white.opacity(0.08), location: 0.35),
                    .init(color: .white.opacity(0.85), location: 0.5),
                    .init(color: .white.opacity(0.08), location: 0.65),
                    .init(color: .clear, location: 1)
                ],
                startPoint: UnitPoint(x: highlight - 0.35, y: 0),
                endPoint: UnitPoint(x: highlight + 0.35, y: 1)
            )
        }
        .compositingGroup()
    }
}
