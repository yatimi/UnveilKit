//
//  Picker+DemoStyle.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 28.12.2026.
//

import SwiftUI

extension Picker {
    @ViewBuilder
    func demoPickerStyle(for size: DynamicTypeSize) -> some View {
        if size.isAccessibilitySize {
            pickerStyle(.menu)
        } else {
            pickerStyle(.segmented)
        }
    }
}
