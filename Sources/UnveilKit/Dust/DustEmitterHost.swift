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
    private var particleColor = UIColor.white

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
        super.init(frame: frame)
        isUserInteractionEnabled = false
        clipsToBounds = true
    }

    required init?(coder: NSCoder) { nil }

    func configure(color: UIColor, revealed: Bool, active: Bool, animated: Bool, dissolves: Bool) {
        let wasCovered = !self.revealed
        self.revealed = revealed
        running = active && (revealed ? dissolves : animated)

        if revealed {
            guard running, window != nil else {
                stop()
                return
            }
            if wasCovered, let emitter {
                CATransaction.begin()
                CATransaction.setDisableActions(true)
                emitter.birthRate = 0
                CATransaction.commit()
                dissolution = Task { [weak self, weak emitter] in
                    do {
                        try await Task.sleep(for: .seconds(Self.lifetime))
                    } catch { return }
                    guard let self, let emitter, self.emitter === emitter else { return }
                    self.stop()
                }
            }
        } else if !wasCovered || !particleColor.isEqual(color) {
            particleColor = color
            rebuild()
        }
        updatePlayback()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        // Keep the existing particles alive during a resize while dissolving.
        guard !revealed, emitter?.bounds.size != bounds.size else { return }
        guard !bounds.isEmpty else {
            stop()
            return
        }
        // A paused field cannot emit particles into newly visible space.
        if let emitter, emitter.speed != 0 {
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            resize(emitter)
            CATransaction.commit()
        } else {
            rebuild()
        }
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
    }

    private func resize(_ emitter: CAEmitterLayer) {
        emitter.frame = bounds
        emitter.emitterPosition = CGPoint(x: emitter.bounds.midX, y: emitter.bounds.midY)
        emitter.emitterSize = bounds.size
        // Text masks discard particles in whitespace and between glyphs.
        let areaPerParticle: CGFloat = isText ? 4 : 35
        emitter.birthRate = Float(min(2400, bounds.width * bounds.height / areaPerParticle))
    }

    private func rebuild() {
        stop()
        guard !bounds.isEmpty else { return }
        let emitter = CAEmitterLayer()
        self.emitter = emitter
        let cell = CAEmitterCell()
        cell.contents = Self.texture
        cell.color = particleColor.cgColor
        cell.birthRate = 1
        cell.lifetime = Float(Self.lifetime)
        cell.velocity = 0
        cell.velocityRange = 3.5
        cell.emissionRange = .pi * 2
        cell.scale = isText ? 0.25 : 0.175
        cell.scaleRange = 0.075
        cell.alphaRange = 0.3
        cell.alphaSpeed = -0.8
        resize(emitter)
        emitter.emitterShape = .rectangle
        emitter.emitterMode = .surface
        emitter.emitterCells = [cell]
        // Prewarm a full generation, including when motion is disabled.
        emitter.speed = 0
        emitter.timeOffset = Self.lifetime
        layer.addSublayer(emitter)
        updatePlayback()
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
            emitter.timeOffset = paused
        }
    }
}
