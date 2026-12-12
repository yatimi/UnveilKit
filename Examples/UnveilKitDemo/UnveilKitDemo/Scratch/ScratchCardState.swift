//
//  ScratchCardState.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 11.12.2026.
//

struct ScratchCardState {
    var isRevealed = false
    private(set) var cycle = 0

    mutating func reset() {
        // Only a partial scratch needs a new view identity.
        if !isRevealed { cycle += 1 }
        isRevealed = false
    }
}
