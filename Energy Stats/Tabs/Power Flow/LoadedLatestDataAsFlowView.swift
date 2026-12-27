//
//  LoadedLatestDataAsFlowView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 08/09/2022.
//

import Combine
import Energy_Stats_Core
import SwiftUI

struct LoadedLatestDataAsFlowView: View {
    @State private var iconFooterHeight: Double = 0
    @State private var appSettings: AppSettings
    @State private var size: CGSize = .zero
    private let availableWidth: CGFloat
    private let configManager: ConfigManaging
    private let viewModel: LoadedPowerFlowViewModel
    private var appSettingsPublisher: LatestAppSettingsPublisher
    @State private var showSchedule = false
    private let networking: Networking
    private let templateStore: TemplateStoring
    @Environment(\.verticalSizeClass) var verticalSizeClass
    @State private var isReady = false

    init(
        configManager: ConfigManaging,
        viewModel: LoadedPowerFlowViewModel,
        networking: Networking,
        templateStore: TemplateStoring,
        availableWidth: CGFloat
    ) {
        self.configManager = configManager
        self.viewModel = viewModel
        self.networking = networking
        self.templateStore = templateStore
        self.availableWidth = availableWidth
        self.appSettingsPublisher = configManager.appSettingsPublisher
        self.appSettings = configManager.currentAppSettings
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(alignment: .center, spacing: 0) {
                AdaptiveStackView(verticalSpacing: 0, horizontalSpacing: 12) {
                    if appSettings.showTotalYieldOnPowerFlow {
                        HStack(spacing: 0) {
                            (Text("Solar today") + Text(" ")).accessibilityHidden(true)

                            EnergyText(amount: viewModel.todaysGeneration?.todayGeneration ?? 0, appSettings: appSettings, type: .totalYield, decimalPlaceOverride: 1)
                                .redactedShimmer(when: viewModel.todaysGeneration == nil)

                            if let todayPercentageSolarForecastAchieved = viewModel.todayPercentageSolarForecastAchieved, configManager.showTodayPercentageSolarForecastAchieved {
                                Text(", \(todayPercentageSolarForecastAchieved, format: .number.precision(.fractionLength(0)))% of forecast")
                            }
                        }
                    }

                    if appSettings.showFinancialSummaryOnFlowPage, let earnings = viewModel.earnings {
                        EarningsView(viewModel: earnings, appSettings: appSettings)
                    }
                }
                .padding(.bottom, 12)

                VStack(spacing: 0) {
                    topFlowLines()

                    InverterView(
                        viewModel: InverterViewModel(
                            configManager: configManager,
                            temperatures: viewModel.inverterTemperatures,
                            deviceState: viewModel.deviceState,
                            faults: viewModel.faults
                        ),
                        appSettings: appSettings
                    )
                    .frame(height: 2)
                    .frame(width: inverterLineWidth)
                    .padding(.vertical, 1)
                    .zIndex(1)

                    bottomFlowLines()
                    bottomTotals()
                }
                .readSize(into: $size)
            }

            inverterScheduleQuickLink()
        }
        .frame(maxWidth: .infinity)
        .transition(.opacity)
        .opacity(isReady ? 1 : 0)
        .allowsHitTesting(isReady)
        .accessibilityHidden(!isReady)
        .onChange(of: size) { _, newSize in
            if !isReady, newSize != .zero {
                DispatchQueue.main.async { // force the animation to appear on the next layout pass
                    withAnimation(.easeIn) {
                        isReady = true
                    }
                }
            }
        }
        .onReceive(appSettingsPublisher) {
            self.appSettings = $0
        }
        .sheet(isPresented: $showSchedule) {
            NavigationStack {
                ScheduleSummaryView(
                    networking: networking,
                    configManager: configManager,
                    templateStore: templateStore
                )
            }
        }
    }

    @ViewBuilder
    func topFlowLines() -> some View {
        if size == .zero {
            Color.clear.frame(minWidth: 0, maxWidth: .infinity)
        } else {
            ZStack {
                HStack {
                    if appSettings.ct2DisplayMode == .separateIcon {
                        VStack(spacing: 0) {
                            CT2_icon()
                            SinglePowerFlowView(amount: viewModel.ct2, appSettings: appSettings, showColouredLines: false, type: .solarFlowCT2)
                            Color.clear.frame(height: size.height * 0.073)
                        }
                        .frame(width: topColumnWidth, height: size.height * aboveInverterHeightPercentage)

                        Spacer().frame(width: horizontalPadding)
                    }

                    SolarPowerView(appSettings: appSettings,
                                   viewModel: SolarPowerViewModel(solar: viewModel.solar,
                                                                  displayStrings: viewModel.displayStrings,
                                                                  todaysGeneration: viewModel.todaysGeneration))
                        .frame(width: topColumnWidth, height: size.height * aboveInverterHeightPercentage)
                        .overlay(
                            Group {
                                if !appSettings.shouldCombineCT2WithPVPower,
                                   appSettings.ct2DisplayMode == .separateIcon
                                {
                                    PowerAmountView(
                                        amount: viewModel.solar + viewModel.ct2,
                                        backgroundColor: .linesNotFlowing,
                                        textColor: .textNotFlowing,
                                        appSettings: appSettings,
                                        type: .solarFlow
                                    )
                                    .font(.body.bold())
                                    .offset(x: 0, y: 100)
                                }
                            }
                        )

                    if appSettings.ct2DisplayMode == .separateIcon {
                        Spacer().frame(width: horizontalPadding)

                        Color.clear
                            .frame(width: topColumnWidth, height: size.height * aboveInverterHeightPercentage)
                    }
                }

                if appSettings.ct2DisplayMode == .separateIcon {
                    SinglePowerFlowView(
                        amount: viewModel.ct2,
                        appSettings: appSettings,
                        showColouredLines: false,
                        type: .solarFlow,
                        shape: MidYHorizontalLine(),
                        showAmount: false
                    )
                    .offset(x: -0.5 * topColumnWidth - (horizontalPadding / 2.0), y: size.height * 0.1)
                    .frame(width: topColumnWidth + horizontalPadding)
                }
            }
        }
    }

    @ViewBuilder
    func bottomFlowLines() -> some View {
        HStack(alignment: .top) {
            if viewModel.hasBattery || viewModel.hasBatteryError {
                BatteryPowerView(viewModel: BatteryPowerViewModel(configManager: configManager,
                                                                  batteryStateOfCharge: viewModel.batteryStateOfCharge,
                                                                  batteryChargekW: viewModel.battery,
                                                                  temperatures: viewModel.batteryTemperatures,
                                                                  batteryResidual: viewModel.batteryResidual,
                                                                  error: viewModel.batteryError,
                                                                  minSOC: appSettings.minSOC,
                                                                  maxChargeCurrent: viewModel.maxChargeCurrent),
                                 appSettings: appSettings)
                    .frame(width: bottomColumnWidth)

                Spacer().frame(width: horizontalPadding)
            }

            HomePowerView(amount: viewModel.home, appSettings: appSettings)
                .frame(width: bottomColumnWidth)

            Spacer().frame(width: horizontalPadding)

            GridPowerView(amount: viewModel.grid, appSettings: appSettings)
                .frame(width: bottomColumnWidth)
        }
        .padding(.bottom, 4)
        .padding(.horizontal, horizontalPadding)
    }

    @ViewBuilder
    func bottomTotals() -> some View {
        HStack(alignment: .top) {
            if viewModel.hasBattery || viewModel.hasBatteryError {
                BatteryPowerFooterView(viewModel: BatteryPowerViewModel(configManager: configManager,
                                                                        batteryStateOfCharge: viewModel.batteryStateOfCharge,
                                                                        batteryChargekW: viewModel.battery,
                                                                        temperatures: viewModel.batteryTemperatures,
                                                                        batteryResidual: viewModel.batteryResidual,
                                                                        error: viewModel.batteryError,
                                                                        minSOC: appSettings.minSOC,
                                                                        maxChargeCurrent: viewModel.maxChargeCurrent),
                                       appSettings: appSettings)
                    .frame(width: bottomColumnWidth)

                Spacer().frame(width: horizontalPadding)
            }

            HomePowerFooterView(amount: viewModel.homeTotal, appSettings: appSettings)
                .frame(width: bottomColumnWidth)

            Spacer().frame(width: horizontalPadding)

            GridPowerFooterView(importTotal: viewModel.gridImportTotal,
                                exportTotal: viewModel.gridExportTotal,
                                appSettings: appSettings)
                .frame(width: bottomColumnWidth)
        }
        .padding(.bottom, verticalSizeClass == .regular ? 16 : 4)
        .padding(.horizontal, horizontalPadding)
    }

    @ViewBuilder
    private func inverterScheduleQuickLink() -> some View {
        if appSettings.showInverterScheduleQuickLink {
            Button {
                showSchedule.toggle()
            } label: {
                VStack(alignment: .trailing) {
                    Image(systemName: "calendar")

                    if let detectedActiveTemplate = appSettings.detectedActiveTemplate, detectedActiveTemplate.isNotEmpty {
                        Text(detectedActiveTemplate)
                            .font(.caption2)
                            .lineLimit(1)
                            .truncationMode(.tail)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: 100, alignment: .trailing)
                    }
                }
                .padding(.trailing)
            }
        }
    }

    private let horizontalPadding: CGFloat = 14
    private var bottomColumnWidth: CGFloat {
        let spacerCount: CGFloat = 3 + (showingBatteryColumn ? 1 : 0)
        return (availableWidth - (horizontalPadding * spacerCount)) / (showingBatteryColumn ? 3 : 2)
    }

    private var topColumnWidth: CGFloat {
        let spacerCount: CGFloat = 4
        return (availableWidth - (horizontalPadding * spacerCount)) / (showingCT2Column ? 2.8 : 1)
    }

    private var columnCount: CGFloat {
        showingBatteryColumn ? 3 : 2
    }

    private var inverterPadding: CGFloat {
        showingBatteryColumn ? 6 : 2
    }

    private var showingBatteryColumn: Bool {
        viewModel.hasBattery || viewModel.hasBatteryError
    }

    private var showingCT2Column: Bool {
        appSettings.ct2DisplayMode == .separateIcon
    }

    private var inverterLineWidth: CGFloat {
        let lineWidth: CGFloat = 4
        return bottomColumnWidth * (columnCount - 1) + (horizontalPadding * (columnCount - 1)) + (2.0 * (lineWidth / 2.0))
    }

    private var aboveInverterHeightPercentage: CGFloat {
        0.37
    }
}

struct LoadedLatestDataAsFlowView_Previews: PreviewProvider {
    static var previews: some View {
        let appSettings = AppSettings.mock().copy(
            powerFlowStrings: PowerFlowStringsSettings.none.copy(enabled: true,
                                                                 pv1Name: "Front",
                                                                 pv2Name: "Back",
                                                                 pv3Name: "Left",
                                                                 pv4Name: "Right")
        )

        LoadedLatestDataAsFlowView(configManager: ConfigManager.preview(appSettings: appSettings),
                                   viewModel: LoadedPowerFlowViewModel.any(battery: .any(), appSettings: appSettings),
                                   networking: NetworkService.preview(),
                                   templateStore: TemplateStore.preview(),
                                   availableWidth: 390)
            .environment(\.locale, .init(identifier: "en"))
            .environment(BannerAlertManager())
    }
}

extension UIWindowScene {
    static var isVerticallyConstrained: Bool {
        height < 740
    }

    private static var height: Double {
        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let window = windowScene.windows.first
        {
            return window.frame.size.height
        } else {
            return UIScreen.main.bounds.width
        }
    }
}
