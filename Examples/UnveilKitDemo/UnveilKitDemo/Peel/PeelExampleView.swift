//
//  PeelExampleView.swift
//  UnveilKitDemo
//
//  Created by Artem Zabihailo on 12.12.2026.
//

import SwiftUI
import UnveilKit

struct PeelExampleView: View {
    @State private var curled = true
    @State private var anchor = PeelAnchor.automatic
    @State private var finish = Finish.sunrise
    @State private var radius = 16.0

    private enum Finish: String, CaseIterable {
        case aurora = "Aurora"
        case sunrise = "Sunrise"
        case lilac = "Lilac"

        var colors: (Color, Color) {
            switch self {
            case .aurora: (.init(red: 0.39, green: 0.96, blue: 0.83), .init(red: 0.48, green: 0.58, blue: 1))
            case .sunrise: (.init(red: 1, green: 0.50, blue: 0.76), .init(red: 1, green: 0.76, blue: 0.36))
            case .lilac: (.init(red: 0.64, green: 0.50, blue: 1), .init(red: 1, green: 0.78, blue: 0.95))
            }
        }
    }

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private var controlLayout: AnyLayout {
        dynamicTypeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading))
            : AnyLayout(HStackLayout())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            Picker("Bend", selection: $curled) {
                Text("Fold").tag(false)
                Text("Curl").tag(true)
            }
            .pickerStyle(.segmented)

            PeelCard(
                anchor: anchor, style: curled ? .curl(radius: radius) : .fold,
                colors: finish.colors, controlLayout: controlLayout
            )
            .id(anchor)

            Divider()
            controlLayout {
                Text("Pull from").accessibilityHidden(true)
                if !dynamicTypeSize.isAccessibilitySize { Spacer() }
                Menu {
                    Picker("Pull from", selection: $anchor) {
                        ForEach(PeelAnchor.allCases, id: \.self) { position in
                            Text(position.title).tag(position)
                        }
                    }
                } label: {
                    HStack {
                        Text(anchor.title)
                        Image(systemName: "chevron.up.chevron.down").font(.caption)
                    }
                    .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityLabel("Pull from")
                .accessibilityValue(Text(anchor.title))
            }
            Picker("Finish", selection: $finish) {
                ForEach(Finish.allCases, id: \.self) { finish in
                    Text(finish.rawValue).tag(finish)
                }
            }
            .pickerStyle(.segmented)
            if curled {
                controlLayout {
                    Text("Curl radius")
                    Slider(value: $radius, in: 6...32, step: 1) {
                        Text("Curl radius")
                    }
                    Text("\(Int(radius)) pt")
                        .monospacedDigit()
                        .foregroundStyle(.secondary)
                }
            }
        }
    }
}

private extension PeelAnchor {
    var title: String {
        switch self {
        case .automatic: "Nearest corner"
        case .topLeft: "Top left"
        case .topRight: "Top right"
        case .bottomLeft: "Bottom left"
        case .bottomRight: "Bottom right"
        case .left: "Left edge"
        case .right: "Right edge"
        case .top: "Top edge"
        case .bottom: "Bottom edge"
        @unknown default: "Other"
        }
    }
}

#Preview { ScrollView { PeelExampleView().padding() } }
