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

    @Test func liveEditsKeepTheLayerAndItsClockRunning() throws {
        let window = UIWindow()
        window.addSubview(host)
        defer { host.removeFromSuperview() }
        host.update(revealed: false)
        let layer = try #require(host.particles.first)
        let start = layer.beginTime
        let original = try #require(layer.emitterCells?.first)
        host.update(revealed: false, particles: .init(density: 1.5))
        #expect(layer.birthRate == 1500)
        #expect(layer.emitterCells?.first === original)

        host.update(revealed: false, particles: .init(sizeScale: 2, driftSpeed: 0, sizeVariation: 0))
        let changed = try #require(layer.emitterCells?.first)
        #expect(changed.scale == 0.35)
        #expect(changed.scaleRange == 0)
        #expect(changed.velocityRange == 0)
        #expect(changed.lifetime == 1)
        #expect(layer.birthRate == 1000)
        #expect(layer.speed == 1)
        #expect(layer.beginTime == start)
        #expect(host.particles.count == 1)
        #expect(host.particles.first === layer)
        withExtendedLifetime(window) {}
    }

    @Test(arguments: [
        DustParticleConfiguration.dense,
        .init(density: 1.5),
        .init(sizeScale: 1.5)
    ])
    func pausingAfterALiveEditShowsAFullGeneration(particles: DustParticleConfiguration) throws {
        let window = UIWindow()
        window.addSubview(host)
        defer { host.removeFromSuperview() }
        host.update(revealed: false)
        let layer = try #require(host.particles.first)
        let editTime = layer.convertTime(CACurrentMediaTime(), from: nil)
        host.update(revealed: false, particles: particles)
        host.update(revealed: false, particles: particles, animated: false)

        #expect(host.particles.first === layer)
        #expect(layer.speed == 0)
        #expect(layer.timeOffset >= editTime + DustEmitterHost.lifetime)
        let paused = layer.timeOffset
        host.update(revealed: false, particles: particles, animated: false)
        #expect(layer.timeOffset == paused)
        host.update(revealed: false, particles: particles)
        #expect(layer.speed == 1)
        #expect(layer.convertTime(CACurrentMediaTime(), from: nil) >= paused)
        withExtendedLifetime(window) {}
    }

    @Test func pausingAfterParticlesSettlePreservesTheCurrentFrame() throws {
        let window = UIWindow()
        window.addSubview(host)
        defer { host.removeFromSuperview() }
        host.update(revealed: false)
        host.update(revealed: false, particles: .dense)
        let layer = try #require(host.particles.first)
        // Move the layer clock past a full generation without waiting in real time.
        layer.beginTime -= 2 * DustEmitterHost.lifetime
        let beforePause = layer.convertTime(CACurrentMediaTime(), from: nil)
        host.update(revealed: false, particles: .dense, active: false)
        let afterPause = host.layer.convertTime(CACurrentMediaTime(), from: nil) - layer.beginTime
        #expect(host.particles.first === layer)
        #expect(layer.speed == 0)
        #expect(layer.timeOffset >= beforePause)
        #expect(layer.timeOffset <= afterPause)
        withExtendedLifetime(window) {}
    }

    @Test func resizingAndChangingParticlesTogetherPreparesTheNewAreaForPause() throws {
        let window = UIWindow()
        window.addSubview(host)
        defer { host.removeFromSuperview() }
        host.update(revealed: false)
        let layer = try #require(host.particles.first)
        let beforeResize = layer.convertTime(CACurrentMediaTime(), from: nil)
        // SwiftUI can configure the host before UIKit lays out the new bounds.
        host.bounds.size = CGSize(width: 350, height: 200)
        host.update(revealed: false, particles: .dense)
        host.layoutIfNeeded()
        host.update(revealed: false, particles: .dense, active: false)
        #expect(host.particles.first === layer)
        #expect(layer.emitterSize == host.bounds.size)
        #expect(layer.birthRate == 2400)
        #expect(layer.timeOffset >= beforeResize + DustEmitterHost.lifetime)

        host.resize(to: .zero)
        host.update(revealed: false, color: .red, particles: .subtle)
        #expect(host.particles.isEmpty)
        host.resize(to: CGSize(width: 350, height: 100))
        let restored = try #require(host.particles.first)
        #expect(restored.speed == 1)
        #expect(restored.birthRate == 650)
        #expect(restored.emitterCells?.first?.color == UIColor.red.cgColor)
        withExtendedLifetime(window) {}
    }

    @Test func frozenTextRebuildsOnlyWhenTheRenderedFieldChanges() throws {
        let text = DustEmitterHost(frame: CGRect(x: 0, y: 0, width: 240, height: 40), isText: true)
        text.update(revealed: false, active: false)
        let original = try #require(text.particles.first)
        text.update(revealed: false, particles: .init(density: 2), active: false)
        #expect(text.particles.first === original)
        text.resize(to: CGSize(width: 100, height: 20))
        #expect(text.particles.first?.birthRate == 1000)

        text.update(revealed: false, particles: .dense, active: false)
        let frozen = try #require(text.particles.first)
        #expect(frozen.speed == 0)
        #expect(frozen.timeOffset == DustEmitterHost.lifetime)
        #expect(frozen.birthRate == 750)
        #expect(frozen.emitterCells?.first?.scale == 0.3)
        text.update(revealed: false, particles: .dense, active: false)
        text.update(revealed: false, particles: .init(density: 1.5, sizeScale: 1.2, driftSpeed: .nan), active: false)
        #expect(text.particles.first === frozen)
        #expect(text.particles.count == 1)
    }

    @Test func changingPresetsDuringDissolutionOnlyAffectsTheNextCover() throws {
        let window = UIWindow()
        window.addSubview(host)
        defer { host.removeFromSuperview() }
        host.update(revealed: false, particles: .subtle)
        let fading = try #require(host.particles.first)
        let cell = try #require(fading.emitterCells?.first)
        host.update(revealed: true, particles: .subtle)
        host.update(revealed: true, particles: .dense)
        #expect(host.particles.first === fading)
        #expect(fading.emitterCells?.first === cell)
        #expect(fading.birthRate == 0)
        host.update(revealed: false, particles: .dense)
        #expect(fading.superlayer == nil)
        #expect(host.particles.count == 1)
        #expect(host.particles.first?.birthRate == 1500)
        host.update(revealed: true, particles: .standard, dissolves: false)
        host.update(revealed: true, particles: .subtle)
        #expect(host.particles.isEmpty)
        withExtendedLifetime(window) {}
    }

    @Test func revealedContentStaysClearAcrossLayoutAndColorChanges() {
        host.update(revealed: true)
        host.resize(to: CGSize(width: 420, height: 240))
        host.update(revealed: true, color: .red)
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

extension DustEmitterHost {
    var particles: [CAEmitterLayer] {
        layer.sublayers?.compactMap { $0 as? CAEmitterLayer } ?? []
    }
}

private extension DustEmitterHost {
    func update(
        revealed: Bool, color: UIColor = .white, particles: DustParticleConfiguration = .standard,
        active: Bool = true, animated: Bool = true, dissolves: Bool = true
    ) {
        configure(
            color: color, particles: particles,
            revealed: revealed, active: active, animated: animated, dissolves: dissolves
        )
    }

    func resize(to size: CGSize) {
        bounds.size = size
        setNeedsLayout()
        layoutIfNeeded()
    }
}
