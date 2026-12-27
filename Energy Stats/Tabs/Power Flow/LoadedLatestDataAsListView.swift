//
//  LoadedLatestDataAsListView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 26/12/2026.
//

import Combine
import Energy_Stats_Core
import SwiftUI

struct LoadedLatestDataAsListView: View {
    private let configManager: ConfigManaging
    private let viewModel: LoadedPowerFlowViewModel
    private let networking: Networking
    private var appSettingsPublisher: LatestAppSettingsPublisher
    @State private var appSettings: AppSettings
    @State private var batteryPowerViewModel: BatteryPowerViewModel?

    init(
        configManager: ConfigManaging,
        viewModel: LoadedPowerFlowViewModel,
        networking: Networking
    ) {
        self.configManager = configManager
        self.viewModel = viewModel
        self.networking = networking
        self.appSettingsPublisher = configManager.appSettingsPublisher
        self.appSettings = configManager.currentAppSettings
    }

    var body: some View {
        List {
            ForEach(appSettings.powerTabTabularItems.filter(\.isSelected)) { selectableItem in
                switch selectableItem.item {
                case .currentSolar:
                    AdaptiveLabeledContent(content: { Text(viewModel.solar.kW(2)) }, label: { Text("Solar") })
                case .currentHome:
                    AdaptiveLabeledContent(content: { Text(viewModel.home.kW(2)) }, label: { Text("Home") })
                case .currentGrid:
                    AdaptiveLabeledContent(content: { Text(viewModel.grid.kW(2)) }, label: { Text("Grid") })
                case .currentBatterySoC:
                    AdaptiveLabeledContent(content: { Text(viewModel.batteryStateOfCharge.percent()) }, label: {
                        Text("Battery SOC")
                    })
                case .currentBattery:
                    if let batteryPowerViewModel {
                        AdaptiveLabeledContent {
                            Text(batteryPowerViewModel.batteryChargekW.kW(2) + " (\(batteryPowerViewModel.batteryChargekW > 0 ? "Charging" : "Discharging"))")
                        } label: {
                            Text("Battery")
                        }
                    }
                case .currentBatteryExtra:
                    if let batteryPowerViewModel, let batteryExtra = batteryPowerViewModel.batteryExtra {
                        AdaptiveLabeledContent(content: { Text(batteryExtra) }, label: {
                            Text("Battery")
                        })
                    }
                case .currentCT2:
                    AdaptiveLabeledContent(content: { Text(viewModel.ct2.kW(2)) }, label: { Text("CT2") })
                case .totalSolar:
                    if let value = viewModel.todaysGeneration {
                        AdaptiveLabeledContent(content: { Text(value.todayGeneration.kWh(2)) }, label: { Text("Today Solar") })
                    }
                case .totalHome:
                    if let value = viewModel.homeTotal {
                        AdaptiveLabeledContent(content: { Text(value.kWh(2)) }, label: { Text("Today Home") })
                    }
                case .totalGridIn:
                    if let value = viewModel.gridImportTotal {
                        AdaptiveLabeledContent(content: { Text(value.kWh(2)) }, label: { Text("Today Grid Import") })
                    }
                case .totalGridOut:
                    if let value = viewModel.gridExportTotal {
                        AdaptiveLabeledContent(content: { Text(value.kWh(2)) }, label: { Text("Today Grid Export") })
                    }
                }
            }
            .font(.system(size: appSettings.powerTabTabularFontSize))
            .monospacedDigit()
            .listRowBackground(Color.clear)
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
}

struct LoadedLatestDataAsListView_Previews: PreviewProvider {
    static var previews: some View {
        let appSettings = AppSettings.mock().copy(
            powerFlowStrings: PowerFlowStringsSettings.none.copy(enabled: true,
                                                                 pv1Name: "Front",
                                                                 pv2Name: "Back",
                                                                 pv3Name: "Left",
                                                                 pv4Name: "Right")
        )

        LoadedLatestDataAsListView(configManager: ConfigManager.preview(appSettings: appSettings),
                                   viewModel: LoadedPowerFlowViewModel.any(battery: .any(), appSettings: appSettings),
                                   networking: NetworkService.preview())
            .environment(\.locale, .init(identifier: "de"))
            .environment(BannerAlertManager())
            .background(Color.red)
    }
}
