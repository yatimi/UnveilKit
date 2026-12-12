//
//  LandscapeArtworkView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

struct LandscapeArtworkView: View {
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.10, green: 0.16, blue: 0.30), .indigo],
                    startPoint: .top, endPoint: .bottom
                )
                Circle()
                    .fill(.orange.gradient)
                    .frame(width: 72, height: 72)
                    .position(x: geometry.size.width * 0.72, y: geometry.size.height * 0.28)
                Path { path in
                    let width = geometry.size.width
                    let height = geometry.size.height
                    path.move(to: CGPoint(x: 0, y: height))
                    path.addLine(to: CGPoint(x: 0, y: height * 0.75))
                    path.addLine(to: CGPoint(x: width * 0.3, y: height * 0.28))
                    path.addLine(to: CGPoint(x: width * 0.6, y: height * 0.72))
                    path.addLine(to: CGPoint(x: width * 0.8, y: height * 0.5))
                    path.addLine(to: CGPoint(x: width, y: height * 0.8))
                    path.addLine(to: CGPoint(x: width, y: height))
                    path.closeSubpath()
                }
                .fill(Color(red: 0.07, green: 0.12, blue: 0.19))
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("An orange sun above indigo mountains")
        .accessibilityAddTraits(.isImage)
    }
}
