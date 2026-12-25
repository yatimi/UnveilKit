//
//  DustEmitterHostTests.swift
//  UnveilKitTests
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import Testing
import UIKit
@testable import UnveilKit

@MainActor
struct DustEmitterHostTests {
    private let host = DustEmitterHost(frame: CGRect(x: 0, y: 0, width: 350, height: 100))

    @Test func revealedContentStaysClearAcrossLayoutAndColorChanges() {
        host.update(revealed: true)
        host.resize(to: CGSize(width: 420, height: 240))
        host.configure(color: .red, revealed: true, active: true, animated: true, dissolves: true)
        #expect(host.particles.isEmpty)

        host.update(revealed: false)
        #expect(host.particles.count == 1)
        host.update(revealed: true, dissolves: false)
        host.resize(to: CGSize(width: 240, height: 420))
        #expect(host.particles.isEmpty)
    }

    @Test func densityTracksAreaAndCapsLargeSurfaces() throws {
        host.update(revealed: false)
        let layer = try #require(host.particles.first)
        let cell = try #require(layer.emitterCells?.first)
        #expect(layer.birthRate * cell.birthRate == 1000)
        #expect(cell.velocity == 0)
        #expect(cell.yAcceleration == 0)
        #expect(cell.emissionRange == .pi * 2)
        #expect(layer.timeOffset == Double(cell.lifetime))

        let window = UIWindow()
        window.addSubview(host)
        defer { host.removeFromSuperview() }
        host.resize(to: CGSize(width: 350, height: 200))
        #expect(host.particles.first === layer)
        #expect(layer.emitterSize == host.bounds.size)
        #expect(layer.emitterPosition == CGPoint(x: 175, y: 100))
        #expect(layer.birthRate * cell.birthRate == 2000)

        host.update(revealed: false, animated: false)
        host.resize(to: CGSize(width: 420, height: 200))
        #expect(host.particles.first !== layer)
        #expect(host.particles.first?.speed == 0)
        #expect(host.particles.first?.timeOffset == DustEmitterHost.lifetime)
        withExtendedLifetime(window) {}

        host.resize(to: .zero)
        #expect(host.particles.isEmpty)
        host.resize(to: CGSize(width: 1024, height: 768))
        #expect(host.particles.count == 1)
        #expect(host.particles.first?.birthRate == 2400)
        #expect(layer.superlayer == nil)
    }

    @Test func coveredClockPausesAndResumesWithoutReplacingParticles() throws {
        let window = UIWindow()
        host.update(revealed: false)
        let layer = try #require(host.particles.first)
        #expect(layer.speed == 0)
        window.addSubview(host)
        #expect(layer.speed == 1)
        host.update(revealed: false, active: false)
        #expect(layer.speed == 0)
        let paused = layer.timeOffset
        host.update(revealed: false, animated: false)
        #expect(layer.timeOffset == paused)
        host.update(revealed: false)
        #expect(layer.speed == 1)
        host.removeFromSuperview()
        #expect(layer.speed == 0)
        window.addSubview(host)
        #expect(host.particles.first === layer)
        #expect(layer.speed == 1)
    }

    @Test func revealDrainsExistingParticlesAndResetIsIndependentAcrossCards() async throws {
        let window = UIWindow()
        let other = DustEmitterHost(frame: host.frame)
        window.addSubview(host)
        window.addSubview(other)
        other.update(revealed: false, animated: false)
        let draining = try #require(other.particles.first)
        other.update(revealed: true)
        other.resize(to: CGSize(width: 300, height: 200))
        #expect(other.particles.first === draining)
        #expect(draining.birthRate == 0)
        #expect(draining.speed == 1)
        #expect(draining.opacity == 1)

        host.update(revealed: false)
        for _ in 0..<20 {
            host.update(revealed: true)
            await Task.yield()
            host.update(revealed: false)
            #expect(host.particles.count == 1)
        }
        let restored = try #require(host.particles.first)
        #expect(restored.birthRate == 1000)
        #expect(restored.speed == 1)
        let deadline = ContinuousClock.now + .seconds(3)
        while !other.particles.isEmpty && ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(50))
        }
        #expect(other.particles.isEmpty)
        #expect(host.particles.first === restored)
        withExtendedLifetime(window) {}
    }

    @Test func interruptedRevealNeverRestarts() {
        let window = UIWindow()
        window.addSubview(host)
        host.update(revealed: false)
        host.update(revealed: true)
        host.update(revealed: true, active: false)
        host.update(revealed: true)
        #expect(host.particles.isEmpty)
        host.update(revealed: false)
        host.update(revealed: true)
        host.removeFromSuperview()
        window.addSubview(host)
        #expect(host.particles.isEmpty)
    }
}

private extension DustEmitterHost {
    var particles: [CAEmitterLayer] {
        layer.sublayers?.compactMap { $0 as? CAEmitterLayer } ?? []
    }

    func update(revealed: Bool, active: Bool = true, animated: Bool = true, dissolves: Bool = true) {
        configure(color: .white, revealed: revealed, active: active, animated: animated, dissolves: dissolves)
    }

    func resize(to size: CGSize) {
        bounds.size = size
        setNeedsLayout()
        layoutIfNeeded()
    }
}
