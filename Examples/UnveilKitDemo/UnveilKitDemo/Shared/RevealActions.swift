//
//  RevealActions.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

struct RevealActions: View {
    let canReveal: Bool
    let canReset: Bool
    let reveal: () -> Void
    let reset: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack { actions }
            VStack { actions }
        }
        .frame(maxWidth: .infinity)
        .controlSize(.large)
    }

    @ViewBuilder
    private var actions: some View {
        Button("Reveal", systemImage: "play.fill", action: reveal)
            .buttonStyle(.borderedProminent)
            .disabled(!canReveal)
        Button("Reset", systemImage: "arrow.counterclockwise", action: reset)
            .buttonStyle(.bordered)
            .disabled(!canReset)
    }
}

extension RevealActions {
    init(isRevealed: Binding<Bool>) {
        self.init(
            canReveal: !isRevealed.wrappedValue, canReset: isRevealed.wrappedValue,
            reveal: { isRevealed.wrappedValue = true },
            reset: { isRevealed.wrappedValue = false }
        )
    }
}
