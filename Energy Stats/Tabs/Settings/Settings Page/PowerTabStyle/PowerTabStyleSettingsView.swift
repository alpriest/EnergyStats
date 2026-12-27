//
//  PowerTabStyleSettingsView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 27/12/2026.
//

import Energy_Stats_Core
import SwiftUI

enum PowerTabStyle: Int, RawRepresentable {
    case flow = 0
    case tabular = 1
}

enum PowerTabTabularItem: String, CaseIterable, Codable, Identifiable {
    case currentSolar
    case currentGridIn
    case currentGridOut
    case currentCT2
    case currentHome
    case currentBattery
    case totalSolar
    case totalGridIn
    case totalGridOut
    case totalHome
    case totalBatteryIn
    case totalBatteryOut

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .currentSolar:
            "Current solar"
        case .currentGridIn:
            "Current grid in"
        case .currentGridOut:
            "Current grid out"
        case .currentCT2:
            "Current CT2"
        case .currentHome:
            "Current home"
        case .currentBattery:
            "Current battery"
        case .totalSolar:
            "Total solar"
        case .totalGridIn:
            "Total grid in"
        case .totalGridOut:
            "Total grid out"
        case .totalHome:
            "Total home"
        case .totalBatteryIn:
            "Total battery in"
        case .totalBatteryOut:
            "Total battery out"
        }
    }
}

struct PowerTabStyleSettingsView: View {
    @State private var powerTabStyle = PowerTabStyle.tabular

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

            VStack {
                let title = switch powerTabStyle {
                case .flow:
                    "Latest values are shown in a flow diagram"
                case .tabular:
                    "Latest values are shown in a configurable table."
                }

                Text(title)
                    .frame(maxWidth: .infinity, alignment: .leading)
                TabularItemSelectionView()
                TabularItemFontSizeView()
            }
        }
    }
}

struct TabularItemSelectionView: View {
    @State private var orderedItems = PowerTabTabularItem.allCases
    @State private var selectedItems = Set(PowerTabTabularItem.allCases)

    var body: some View {
        List {
            ForEach(orderedItems) { item in
                Button {
                    toggleSelection(of: item)
                } label: {
                    HStack {
                        Text(item.title)

                        Spacer()

                        if selectedItems.contains(item) {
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
            }
        }
        .listStyle(.plain)
        .environment(\.editMode, .constant(.active))
    }

    private func toggleSelection(of item: PowerTabTabularItem) {
        if selectedItems.contains(item) {
            selectedItems.remove(item)
        } else {
            selectedItems.insert(item)
        }
    }
}

struct TabularItemFontSizeView: View {
    var body: some View {
        HStack {
            Button(action: {}) {
                Text("abc")
                    .font(.system(size: 18))
            }
            .buttonStyle(.bordered)
            
            Button(action: {}) {
                Text("abc")
                    .font(.system(size: 28))
            }
            .buttonStyle(.bordered)

            Button(action: {}) {
                Text("abc")
                    .font(.system(size: 38))
            }
            .buttonStyle(.bordered)
        }
    }
}

#Preview {
    PowerTabStyleSettingsView()
}
