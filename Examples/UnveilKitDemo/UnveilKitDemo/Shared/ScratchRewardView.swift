//
//  ScratchRewardView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct ScratchRewardView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "sparkles")
                .font(.largeTitle)
                .accessibilityHidden(true)
            Text("Stay curious.")
                .font(.largeTitle.bold())
                .multilineTextAlignment(.center)
            Text("There’s always something\nworth discovering.")
                .font(.title3)
                .multilineTextAlignment(.center)
        }
        .foregroundStyle(.white)
        .padding(32)
        .frame(maxWidth: .infinity, minHeight: 300)
        .background(
            LinearGradient(
                colors: [Color(red: 0.23, green: 0.12, blue: 0.48), Color(red: 0.08, green: 0.22, blue: 0.36)],
                startPoint: .topLeading, endPoint: .bottomTrailing
            )
        )
        .accessibilityElement(children: .combine)
    }
}
