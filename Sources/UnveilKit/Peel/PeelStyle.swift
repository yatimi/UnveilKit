//
//  PeelStyle.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import CoreGraphics

/// The shape of the bend where a sticker leaves its surface.
public enum PeelStyle: Equatable, Sendable {
    /// A sharp crease with a flat back.
    case fold

    /// A rounded bend. The sticker's ``PeelMaterial`` controls its highlights.
    /// - Parameter radius: Bend radius in points. The roll tightens for short pulls.
    ///   Zero creates a fold. Negative or nonfinite values use 16 points.
    case curl(radius: CGFloat = 16)

    var radius: CGFloat {
        switch self {
        case .fold:
            return 0
        case let .curl(radius):
            guard radius.isFinite, radius >= 0 else { return 16 }
            return min(radius, CGFloat(Float.greatestFiniteMagnitude))
        }
    }
}
