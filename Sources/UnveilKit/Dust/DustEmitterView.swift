//
//  DustEmitterView.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import SwiftUI

struct DustEmitterView: UIViewRepresentable {
    let color: Color
    let particles: DustParticleConfiguration
    let isRevealed: Bool
    let isActive: Bool
    let isAnimated: Bool
    let dissolves: Bool
    let isText: Bool

    func makeUIView(context: Context) -> DustEmitterHost { DustEmitterHost(isText: isText) }

    func updateUIView(_ uiView: DustEmitterHost, context: Context) {
        uiView.configure(
            color: UIColor(cgColor: color.resolve(in: context.environment).cgColor),
            particles: particles,
            revealed: isRevealed,
            active: isActive,
            animated: isAnimated,
            dissolves: dissolves
        )
    }

    static func dismantleUIView(_ uiView: DustEmitterHost, coordinator: ()) {
        uiView.stop()
    }
}
