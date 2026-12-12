//
//  ScratchRevealCompletionTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 10.12.2026.
//

import Testing
@testable import UnveilKit

struct ScratchRevealCompletionTests {
    @Test(arguments: [0.0, 0.5, 1.0])
    func manualNeverCompletesAutomatically(_ progress: Double) {
        #expect(ScratchRevealCompletion.manual.shouldReveal(progress: progress) == false)
    }

    @Test(arguments: [0.65, 1.0])
    func completionIncludesTheThresholdBoundary(_ threshold: Double) {
        let completion = ScratchRevealCompletion.automatic(threshold: threshold)
        #expect(!completion.shouldReveal(progress: threshold.nextDown))
        #expect(completion.shouldReveal(progress: threshold))
        #expect(completion.shouldReveal(progress: 1))
    }

    @Test(arguments: [Double.zero, -0.1, 1.1, .nan, .infinity, -.infinity])
    func invalidThresholdDisablesAutomaticCompletion(_ threshold: Double) {
        let completion = ScratchRevealCompletion.automatic(threshold: threshold)
        #expect(completion.shouldReveal(progress: 1) == false)
    }

    @Test(arguments: [-0.1, 1.1, Double.nan, .infinity, -.infinity])
    func invalidProgressCannotComplete(_ progress: Double) {
        #expect(ScratchRevealCompletion.automatic(threshold: 0.5).shouldReveal(progress: progress) == false)
    }
}
