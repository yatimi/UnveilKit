//
//  PeelDrag.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import CoreGraphics

/// A drag reports cumulative translation. Once interrupted, ignore its remaining
/// samples until the finger lifts, even if the view becomes interactive again.
struct PeelDrag {
    private(set) var translation = CGSize.zero
    private(set) var interrupted = false

    mutating func update(_ value: CGSize) {
        guard !interrupted else { return }
        guard value.width.isFinite, value.height.isFinite else {
            interrupt()
            return
        }
        translation = value
    }

    mutating func interrupt() {
        interrupted = true
        translation = .zero
    }
}
