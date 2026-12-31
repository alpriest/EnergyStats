//
//  PowerTabStyleSettingsView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 27/12/2026.
//

import Energy_Stats_Core
import SwiftUI

extension PowerTabStyle {
    var title: LocalizedStringResource {
        switch self {
        case .flow:
            "Flow"
        case .list:
            "List"
        case .grid:
            "Grid"
        }
    }
}

extension PowerTabItem {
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
                Text(PowerTabStyle.flow.title).tag(PowerTabStyle.flow)
                Text(PowerTabStyle.list.title).tag(PowerTabStyle.list)
                Text(PowerTabStyle.grid.title).tag(PowerTabStyle.grid)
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
                case .list:
                    "Latest values are shown in a configurable list."
                case .grid:
                    "Latest values are shown in a configurable grid."
                }

                Text(title)
                    .frame(maxWidth: .infinity, alignment: .leading)

                switch powerTabStyle {
                case .flow:
                    Spacer()
                case .list:
                    ItemSelectionView(config: config)
                    ItemFontSizeView(config: config)
                case .grid:
                    ItemSelectionView(config: config)
                    ItemFontSizeView(config: config)
                }
            }
        }
        .padding(.horizontal)
    }
}

struct ItemSelectionView: View {
    let config: ConfigManaging
    @State private var orderedItems: [SelectablePowerTabItem]

    init(config: ConfigManaging) {
        self.config = config
        _orderedItems = State(initialValue: config.powerTabItems)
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
                config.powerTabItems = orderedItems
            }
        }
        .scrollIndicators(.visible)
        .listStyle(.plain)
        .environment(\.editMode, .constant(.active))
    }

    private func toggleSelection(of item: SelectablePowerTabItem) {
        guard let index = orderedItems.firstIndex(where: { $0.id == item.id }) else { return }
        orderedItems[index].isSelected.toggle()
        config.powerTabItems = orderedItems
    }
}

struct ItemFontSizeView: View {
    let config: ConfigManaging
    @State private var fontSize: Double

    init(config: ConfigManaging) {
        self.config = config
        _fontSize = State(initialValue: config.powerTabFontSize)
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
        config.powerTabFontSize = value
    }
}

#Preview {
    PowerTabStyleSettingsView(config: ConfigManager.preview())
}
