//
//  DustEmitterHost.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 11.12.2026.
//

import UIKit

/// Owns the particle layer and its local clock. No touch history or recurring timers.
@MainActor
final class DustEmitterHost: UIView {
    static let lifetime: TimeInterval = 1
    private var emitter: CAEmitterLayer?
    private var dissolution: Task<Void, Never>?
    private var revealed = true
    private var running = false
    private var generationReadyTime: CFTimeInterval = 0
    private var particleColor = UIColor.white
    private var parameters: DustParticleParameters

    private static let texture: CGImage? = {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: CGSize(width: 6, height: 6), format: format).image { context in
            UIColor.white.setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 0, y: 0, width: 6, height: 6))
        }.cgImage
    }()

    private let isText: Bool

    init(frame: CGRect = .zero, isText: Bool = false) {
        self.isText = isText
        parameters = DustParticleParameters(.standard, isText: isText)
        super.init(frame: frame)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    required init?(coder: NSCoder) { nil }

    func configure(
        color: UIColor, particles: DustParticleConfiguration,
        revealed: Bool, active: Bool, animated: Bool, dissolves: Bool
    ) {
        let wasCovered = !self.revealed
        self.revealed = revealed
        running = active && (revealed ? dissolves : animated)

        if revealed {
            guard running, window != nil else {
                stop()
                return
            }
            if wasCovered, let emitter {
                withoutImplicitAnimations { emitter.birthRate = 0 }
                dissolution = Task { [weak self, weak emitter] in
                    do {
                        try await Task.sleep(for: .seconds(Self.lifetime))
                    } catch { return }
                    guard let self, let emitter, self.emitter === emitter else { return }
                    self.stop()
                }
            }
        } else {
            updateCover(color: color, particles: particles, restoring: !wasCovered)
        }
        updatePlayback()
    }

    private func updateCover(color: UIColor, particles: DustParticleConfiguration, restoring: Bool) {
        let previous = parameters
        parameters = DustParticleParameters(particles, isText: isText)
        if restoring || !particleColor.isEqual(color) {
            particleColor = color
            rebuild()
            return
        }

        guard parameters != previous else { return }
        let cellChanged = parameters.scale != previous.scale
            || parameters.scaleRange != previous.scaleRange
            || parameters.velocityRange != previous.velocityRange
        updateField(replacingCell: cellChanged)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Keep the existing particles alive during a resize while dissolving.
        guard !revealed, emitter?.bounds.size != bounds.size else { return }
        updateField(replacingCell: false)
        updatePlayback()
    }

    private func updateField(replacingCell: Bool) {
        guard let emitter, !bounds.isEmpty else {
            rebuild()
            return
        }
        let resized = emitter.bounds.size != bounds.size
        let rate = parameters.birthRate(for: bounds.size)
        guard resized || replacingCell || rate != emitter.birthRate else { return }

        // A frozen field needs a prewarmed generation to show the new settings.
        guard running, emitter.speed != 0 else {
            rebuild()
            return
        }
        withoutImplicitAnimations {
            if resized { position(emitter) }
            if replacingCell { emitter.emitterCells = [makeCell()] }
            emitter.birthRate = rate
        }
        // Live edits affect new particles. The previous generation takes one lifetime to disappear.
        generationReadyTime = emitter.convertTime(CACurrentMediaTime(), from: nil) + Self.lifetime
    }

    private func withoutImplicitAnimations(_ changes: () -> Void) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        defer { CATransaction.commit() }
        changes()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil && revealed {
            stop()
        } else {
            updatePlayback()
        }
    }

    func stop() {
        dissolution?.cancel()
        dissolution = nil
        emitter?.removeFromSuperlayer()
        emitter = nil
        generationReadyTime = 0
    }

    private func position(_ emitter: CAEmitterLayer) {
        emitter.frame = bounds
        emitter.emitterPosition = CGPoint(x: emitter.bounds.midX, y: emitter.bounds.midY)
        emitter.emitterSize = bounds.size
    }

    private func makeCell() -> CAEmitterCell {
        let cell = CAEmitterCell()
        cell.contents = Self.texture
        cell.color = particleColor.cgColor
        cell.birthRate = 1
        cell.lifetime = Float(Self.lifetime)
        cell.velocity = 0
        cell.velocityRange = parameters.velocityRange
        cell.emissionRange = .pi * 2
        cell.scale = parameters.scale
        cell.scaleRange = parameters.scaleRange
        cell.alphaRange = 0.3
        cell.alphaSpeed = -0.8
        return cell
    }

    private func rebuild() {
        stop()
        guard !bounds.isEmpty else { return }
        let emitter = CAEmitterLayer()
        self.emitter = emitter
        position(emitter)
        emitter.birthRate = parameters.birthRate(for: bounds.size)
        emitter.emitterShape = .rectangle
        emitter.emitterMode = .surface
        emitter.emitterCells = [makeCell()]
        // Prewarm a full generation, including when motion is disabled.
        emitter.speed = 0
        emitter.timeOffset = Self.lifetime
        layer.addSublayer(emitter)
    }

    private func updatePlayback() {
        guard let emitter else { return }
        let shouldRun = running && window != nil
        guard shouldRun != (emitter.speed != 0) else { return }
        if shouldRun {
            let paused = emitter.timeOffset
            emitter.speed = 1
            emitter.timeOffset = 0
            emitter.beginTime = 0
            emitter.beginTime = emitter.convertTime(CACurrentMediaTime(), from: nil) - paused
        } else {
            let paused = emitter.convertTime(CACurrentMediaTime(), from: nil)
            emitter.speed = 0
            // A quick pause after an edit must not freeze a mix of old and new particles.
            emitter.timeOffset = max(paused, generationReadyTime)
        }
    }
}
