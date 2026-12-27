//
//  PowerTabStyleSettingsView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 27/12/2026.
//

import Energy_Stats_Core
import SwiftUI

extension PowerTabTabularItem {
    var title: LocalizedStringResource {
        switch self {
        case .currentSolar:
            "Current solar"
        case .currentGrid:
            "Current grid"
        case .currentCT2:
            "Current CT2"
        case .currentHome:
            "Current home"
        case .currentBattery:
            "Current battery"
        case .currentBatteryExtra:
            "Current battery time estimate"
        case .currentBatterySoC:
            "Current battery SoC"
        case .totalSolar:
            "Total solar"
        case .totalGridIn:
            "Total grid in"
        case .totalGridOut:
            "Total grid out"
        case .totalHome:
            "Total home"
        }
    }
}

struct PowerTabStyleSettingsView: View {
    let config: ConfigManaging
    @State private var powerTabStyle: PowerTabStyle

    init(config: ConfigManaging) {
        self.config = config
        _powerTabStyle = State(initialValue: config.powerTabStyle)
    }

    var body: some View {
        VStack {
            Picker(selection: $powerTabStyle) {
                Text("Flow").tag(PowerTabStyle.flow)
                Text("Tabular").tag(PowerTabStyle.tabular)
            } label: {
                Text("Style")
            }
            .pickerStyle(.segmented)
            .padding(.bottom)
            .onChange(of: powerTabStyle) { _, newValue in
                config.powerTabStyle = newValue
            }

            VStack {
                let title = switch powerTabStyle {
                case .flow:
                    "Latest values are shown in a flow diagram"
                case .tabular:
                    "Latest values are shown in a configurable table."
                }

                Text(title)
                    .frame(maxWidth: .infinity, alignment: .leading)

                if powerTabStyle == .tabular {
                    TabularItemSelectionView(config: config)
                    TabularItemFontSizeView(config: config)
                } else {
                    Spacer()
                }
            }
        }
        .padding(.horizontal)
    }
}

struct TabularItemSelectionView: View {
    let config: ConfigManaging
    @State private var orderedItems: [SelectablePowerTabTabularItem]

    init(config: ConfigManaging) {
        self.config = config
        _orderedItems = State(initialValue: config.powerTabTabularItems)
    }

    var body: some View {
        List {
            ForEach(orderedItems) { selectableItem in
                Button {
                    toggleSelection(of: selectableItem)
                } label: {
                    HStack {
                        Text(selectableItem.item.title)

                        Spacer()

                        if selectableItem.isSelected {
                            Image(systemName: "checkmark")
                                .foregroundStyle(.tint)
                        }
                    }
                    .contentShape(.rect)
                }
                .buttonStyle(.plain)
            }
            .onMove { source, destination in
                orderedItems.move(fromOffsets: source, toOffset: destination)
                config.powerTabTabularItems = orderedItems
            }
        }
        .scrollIndicators(.visible)
        .listStyle(.plain)
        .environment(\.editMode, .constant(.active))
    }

    private func toggleSelection(of item: SelectablePowerTabTabularItem) {
        guard let index = orderedItems.firstIndex(where: { $0.id == item.id }) else { return }
        orderedItems[index].isSelected.toggle()
        config.powerTabTabularItems = orderedItems
    }
}

struct TabularItemFontSizeView: View {
    let config: ConfigManaging
    @State private var fontSize: Double

    init(config: ConfigManaging) {
        self.config = config
        _fontSize = State(initialValue: config.powerTabTabularFontSize)
    }

    var body: some View {
        HStack {
            Button {
                setFontSize(18.0)
            } label: {
                Text("abc")
                    .font(.system(size: 18))
            }
            .buttonStyle(.bordered)
            .tint(fontSize == 18.0 ? .accentColor : .secondary)

            Button {
                setFontSize(28.0)
            } label: {
                Text("abc")
                    .font(.system(size: 28))
            }
            .buttonStyle(.bordered)
            .tint(fontSize == 28.0 ? .accentColor : .secondary)

            Button {
                setFontSize(38.0)
            } label: {
                Text("abc")
                    .font(.system(size: 38))
            }
            .buttonStyle(.bordered)
            .tint(fontSize == 38.0 ? .accentColor : .secondary)
        }
    }

    private func setFontSize(_ value: Double) {
        fontSize = value
        config.powerTabTabularFontSize = value
    }
}

#Preview {
    PowerTabStyleSettingsView(config: ConfigManager.preview())
}
