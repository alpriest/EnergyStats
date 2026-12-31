//
//  LoadedLatestDataAsGridView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 31/12/2026.
//

import Combine
import Energy_Stats_Core
import SwiftUI

struct LoadedLatestDataAsGridView: View {
    private let configManager: ConfigManaging
    private let viewModel: LoadedPowerFlowViewModel
    private var appSettingsPublisher: LatestAppSettingsPublisher
    @State private var appSettings: AppSettings
    @State private var batteryPowerViewModel: BatteryPowerViewModel?
    @Environment(\.verticalSizeClass) var verticalSizeClass

    init(
        configManager: ConfigManaging,
        viewModel: LoadedPowerFlowViewModel
    ) {
        self.configManager = configManager
        self.viewModel = viewModel
        self.appSettingsPublisher = configManager.appSettingsPublisher
        self.appSettings = configManager.currentAppSettings
    }

    var body: some View {
        ScrollView {
            VStack {
                let items = appSettings.powerTabItems.filter(\.isSelected)
                let columns = [
                    GridItem(.flexible(), spacing: 12, alignment: .topLeading),
                    GridItem(.flexible(), alignment: .topLeading),
                    verticalSizeClass == .regular ? nil : GridItem(.flexible(), alignment: .topLeading)
                ].compactMap { $0 }

                LazyVGrid(columns: columns, spacing: 8) {
                    ForEach(items.indices, id: \.self) { index in
                        make(selectableItem: items[index])
                    }
                }
                .monospacedDigit()
            }
        }
        .listStyle(.plain)
        .onReceive(appSettingsPublisher) {
            self.appSettings = $0
        }
        .onChange(of: viewModel, initial: true) {
            self.batteryPowerViewModel = BatteryPowerViewModel(configManager: configManager,
                                                               batteryStateOfCharge: viewModel.batteryStateOfCharge,
                                                               batteryChargekW: viewModel.battery,
                                                               temperatures: viewModel.batteryTemperatures,
                                                               batteryResidual: viewModel.batteryResidual,
                                                               error: viewModel.batteryError,
                                                               minSOC: appSettings.minSOC,
                                                               maxChargeCurrent: viewModel.maxChargeCurrent)
        }
    }

    @ViewBuilder
    private func make(selectableItem: SelectablePowerTabItem) -> some View {
        Group {
            switch selectableItem.item {
            case .currentSolar:
                cellView(value: viewModel.solar.kW(2), label: "Solar")
            case .currentHome:
                cellView(value: viewModel.home.kW(2), label: "Home")
            case .currentGrid:
                cellView(value: viewModel.grid.kW(2), label: "Grid")
            case .currentBatterySoC:
                cellView(value: viewModel.batteryStateOfCharge.percent(), label: "Battery SOC")
            case .currentBattery:
                if let batteryPowerViewModel {
                    cellView(
                        value: batteryPowerViewModel.batteryChargekW.kW(2),
                        label: batteryPowerViewModel.batteryChargekW > 0 ? "Battery Charging" : "Battery Discharging"
                    )
                }
            case .currentBatteryExtra:
                if let batteryPowerViewModel, let batteryExtra = batteryPowerViewModel.batteryExtra {
                    cellView(value: batteryExtra, label: "Battery")
                }
            case .currentCT2:
                cellView(value: viewModel.ct2.kW(2), label: "CT2")
            case .totalSolar:
                if let value = viewModel.todaysGeneration {
                    cellView(value: value.todayGeneration.kWh(2), label: "Today Solar")
                }
            case .totalHome:
                if let value = viewModel.homeTotal {
                    cellView(value: value.kW(2), label: "Today Home")
                }
            case .totalGridIn:
                if let value = viewModel.gridImportTotal {
                    cellView(value: value.kW(2), label: "Today Grid Import")
                }
            case .totalGridOut:
                if let value = viewModel.gridExportTotal {
                    cellView(value: value.kW(2), label: "Today Grid Export")
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .card()
    }

    @ViewBuilder
    private func cellView(value: String, label: LocalizedStringResource) -> some View {
        let labelTextSize: CGFloat = switch appSettings.powerTabFontSize {
        case 18: 8
        case 28: 12
        default: 14
        }

        VStack(alignment: .leading) {
            Text(value)
                .monospacedDigit()
                .frame(maxWidth: .infinity, alignment: .leading)
                .font(.system(size: appSettings.powerTabFontSize))
            Text(label)
                .font(.caption)
                .frame(maxWidth: .infinity, alignment: .leading)
                .font(.system(size: labelTextSize))
            Spacer()
        }
    }
}

struct LoadedLatestDataAsGridView_Previews: PreviewProvider {
    static var previews: some View {
        let appSettings = AppSettings.mock().copy(
            powerFlowStrings: PowerFlowStringsSettings.none.copy(enabled: true,
                                                                 pv1Name: "Front",
                                                                 pv2Name: "Back",
                                                                 pv3Name: "Left",
                                                                 pv4Name: "Right")
        )

        LoadedLatestDataAsGridView(configManager: ConfigManager.preview(appSettings: appSettings),
                                   viewModel: LoadedPowerFlowViewModel.any(battery: .any(), appSettings: appSettings))
            .environment(\.locale, .init(identifier: "de"))
            .environment(BannerAlertManager())
    }
}
