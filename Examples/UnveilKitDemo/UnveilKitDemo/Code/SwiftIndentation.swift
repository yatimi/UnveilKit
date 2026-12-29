//
//  SwiftIndentation.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 29.12.2026.
//

extension String {
    // The surrounding multiline literal already indents the first line.
    func indentFollowingLines(by spaces: Int) -> String {
        let indent = String(repeating: " ", count: spaces)
        return split(separator: "\n", omittingEmptySubsequences: false)
            .joined(separator: "\n" + indent)
    }
}
