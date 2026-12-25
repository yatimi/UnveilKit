//
//  ScratchCoverView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct ScratchCoverView: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [Color(red: 0.89, green: 0.92, blue: 0.96), Color(red: 0.65, green: 0.72, blue: 0.83)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
            VStack(spacing: 12) {
                Image(systemName: "hand.draw")
                    .font(.largeTitle)
                    .accessibilityHidden(true)
                Text("Scratch here").font(.title2.bold())
                Text("Hold, then drag").font(.callout)
            }
            .multilineTextAlignment(.center)
            .foregroundStyle(Color(red: 0.12, green: 0.18, blue: 0.29))
            .padding(24)
        }
    }
}
