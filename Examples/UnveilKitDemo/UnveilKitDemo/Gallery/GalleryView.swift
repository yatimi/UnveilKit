//
//  GalleryView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 09.12.2026.
//

import SwiftUI

struct GalleryView: View {
    var body: some View {
        NavigationStack {
            List {
                Section("Scratch") {
                    ExampleLink("Scratch card", "Brush size and progress", "hand.draw.fill", .indigo) {
                        ScratchDemoView()
                    }
                }
            }
            .navigationTitle("UnveilKit")
        }
    }
}

#Preview { GalleryView() }
