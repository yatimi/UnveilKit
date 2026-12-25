//
//  ScratchCoverage.swift
//  UnveilKit
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import CoreGraphics

/// Estimates the union of hard-edged brush strokes over a rectangular surface.
/// Each equal-area cell contributes once when its sample is covered. This is not a
/// pixel mask: subcell strokes may be missed, and feathered alpha is not represented.
/// Size and resolution stay fixed for a cycle; create a new grid after a layout change.
struct ScratchCoverage {
    let size: CGSize
    let columns: Int
    let rows: Int

    private var covered: [Bool]
    private var coveredCount = 0
    private let cellWidth: CGFloat
    private let cellHeight: CGFloat

    // A regular grid can count a thin stroke as an entire row or miss it.
    // Golden-ratio offsets spread samples across each axis and stay fixed across strokes.
    private static let offsets: [CGFloat] = (0..<1024).map { index in
        let phase = 0.5 + CGFloat(index) * (CGFloat(5).squareRoot() - 1) / 2
        return phase - phase.rounded(.down)
    }

    /// Caps storage at 1,048,576 cells. Choose resolution for the surface's aspect ratio.
    init?(size: CGSize, columns: Int = 128, rows: Int = 128) {
        guard size.width.isFinite, size.height.isFinite,
              size.width > 0, size.height > 0,
              (1...Self.offsets.count).contains(columns),
              (1...Self.offsets.count).contains(rows) else { return nil }
        let cellWidth = size.width / CGFloat(columns)
        let cellHeight = size.height / CGFloat(rows)
        guard cellWidth > 0, cellHeight > 0 else { return nil }
        self.size = size
        self.columns = columns
        self.rows = rows
        self.cellWidth = cellWidth
        self.cellHeight = cellHeight
        covered = Array(repeating: false, count: columns * rows)
    }

    var progress: Double {
        Double(coveredCount) / Double(covered.count)
    }

    mutating func apply(_ segment: ScratchSegment) {
        let minX = max(segment.bounds.minX, 0)
        let minY = max(segment.bounds.minY, 0)
        let maxX = min(segment.bounds.maxX, size.width)
        let maxY = min(segment.bounds.maxY, size.height)
        guard minX < maxX, minY < maxY else { return }

        // Clamp before integer conversion, including strokes extending beyond the surface.
        let firstColumn = min(columns - 1, Int(minX / cellWidth))
        let lastColumn = min(columns - 1, Int(maxX / cellWidth))
        let firstRow = min(rows - 1, Int(minY / cellHeight))
        let lastRow = min(rows - 1, Int(maxY / cellHeight))

        for row in firstRow...lastRow {
            let offsetX = Self.offsets[row]
            for column in firstColumn...lastColumn {
                let index = row * columns + column
                guard covered[index] == false else { continue }
                let sample = CGPoint(
                    x: (CGFloat(column) + offsetX) * cellWidth,
                    y: (CGFloat(row + 1) - Self.offsets[column]) * cellHeight
                )
                if segment.contains(sample) {
                    covered[index] = true
                    coveredCount += 1
                }
            }
        }
    }

    mutating func reset() {
        for index in covered.indices {
            covered[index] = false
        }
        coveredCount = 0
    }
}
