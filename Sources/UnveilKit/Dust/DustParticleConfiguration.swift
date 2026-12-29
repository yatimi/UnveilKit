//
//  DustParticleConfiguration.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 27.12.2026.
//

/// Relative particle settings shared by dust covers and text spoilers.
///
/// A multiplier of 1 preserves the defaults for each surface. Rendering clamps
/// finite values to the documented ranges and treats nonfinite values as 1.
/// While covered, new particles use the latest settings. A frozen field updates
/// immediately. Changes during a reveal apply the next time the cover appears.
public struct DustParticleConfiguration: Equatable, Sendable {
    /// A lighter field of smaller, slower particles.
    public static let subtle = Self(density: 0.65, sizeScale: 0.85, driftSpeed: 0.7)

    /// The original dust appearance for each surface.
    public static let standard = Self()

    /// A fuller field with larger particles, even at the emission limit.
    public static let dense = Self(density: 1.5, sizeScale: 1.2)

    /// The area-based emission multiplier, from 0.25 to 2. Each surface emits at most 2,400 particles per second.
    public var density: Double

    /// The particle diameter multiplier, from 0.5 to 2.
    public var sizeScale: Double

    /// The movement multiplier, from 0 to 3. At zero, particles still appear and fade.
    public var driftSpeed: Double

    /// The spread of sizes relative to ``sizeScale``, from 0 to 2. Zero gives all particles the same size.
    public var sizeVariation: Double

    /// Creates a configuration with standard values for any omitted settings.
    ///
    /// - Parameters:
    ///   - density: Emission rate relative to the surface's standard rate.
    ///   - sizeScale: Multiplier for particle diameter.
    ///   - driftSpeed: Motion multiplier. Use zero for particles that fade in place.
    ///   - sizeVariation: Spread around the scaled diameter. Use zero for uniform sizes.
    public init(
        density: Double = 1,
        sizeScale: Double = 1,
        driftSpeed: Double = 1,
        sizeVariation: Double = 1
    ) {
        self.density = density
        self.sizeScale = sizeScale
        self.driftSpeed = driftSpeed
        self.sizeVariation = sizeVariation
    }
}
