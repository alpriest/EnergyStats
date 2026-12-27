//
//  LatestDataTabViewModel.swift
//  Energy Stats
//
//  Created by Alistair Priest on 06/09/2022.
//

import Combine
import Energy_Stats_Core
import Foundation
import os
import UIKit

@Observable
@MainActor
class LatestDataTabViewModel: @preconcurrency VisibilityTracking {
    private let network: Networking
    private(set) var configManager: ConfigManaging
    private let userManager: UserManager
    private var timer: Timer?
    private(set) var lastUpdated = Date()
    private(set) var nextUpdate = Date()
    private(set) var state: State = .unloaded
    private(set) var isLoading = false
    private var totalTicks = 60
    private var currentDeviceCancellable: AnyCancellable?
    private var themeChangeCancellable: AnyCancellable?
    private var appSettings: AppSettings
    private var latestDeviceSN: String?
    var visible: Bool = false
    private var currentStatusCalculator: CurrentStatusCalculator?
    public var earnings: EnergyStatsFinancialModel?
    private let solarForecastProvider: SolarForecastProviding

    enum State: Equatable {
        case unloaded
        case loaded(LoadedPowerFlowViewModel)
        case failed(Error?, String)

        static func ==(lhs: State, rhs: State) -> Bool {
            switch (lhs, rhs) {
            case (.unloaded, .unloaded):
                return true
            case (.loaded, .loaded):
                return true
            case (.failed, .failed):
                return true
            default:
                return false
            }
        }

        var isLoaded: Bool {
            if case .loaded = self {
                return true
            } else {
                return false
            }
        }
    }

    init(_ network: Networking, configManager: ConfigManaging, userManager: UserManager, solarForecastProvider: @escaping SolarForecastProviding) {
        self.network = network
        self.configManager = configManager
        self.userManager = userManager
        self.appSettings = configManager.currentAppSettings
        self.solarForecastProvider = solarForecastProvider

        NotificationCenter.default.addObserver(self, selector: #selector(self.willResignActiveNotification), name: UIApplication.willResignActiveNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.didBecomeActiveNotification), name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    @MainActor
    func startTimer() async {
        self.timer?.invalidate()
        self.nextUpdate = Date().addingTimeInterval(TimeInterval(self.totalTicks))
        self.timer = Timer.scheduledTimer(withTimeInterval: TimeInterval(self.totalTicks), repeats: false) { [weak self] _ in
            Task {
                await self?.timerFired()
            }
        }
    }

    @MainActor
    func viewAppeared() async {
        guard self.userManager.isLoggedIn == true else { return }

        if self.timer?.isValid != true {
            try? await Task.sleep(nanoseconds: 1 * 1_000_000_000)
            await self.timerFired()
        }
        self.addDeviceChangeObserver()
        self.addThemeChangeObserver()
    }

    @MainActor
    func timerFired() async {
        self.timer?.invalidate()
        self.timer = nil
        await self.loadData()
        if self.state.isLoaded {
            await self.startTimer()
        }
    }

    func addDeviceChangeObserver() {
        guard self.currentDeviceCancellable == nil else { return }

        self.currentDeviceCancellable = self.configManager.currentDevice
            .removeDuplicates()
            .drop { [weak self] _ in self?.latestDeviceSN == nil }
            .drop { [weak self] in self?.latestDeviceSN == $0?.deviceSN }
            .sink { [weak self] _ in
                Task { [weak self] in
                    await self?.timerFired()
                }
            }
    }

    func addThemeChangeObserver() {
        guard self.themeChangeCancellable == nil else { return }

        self.themeChangeCancellable = self.configManager.appSettingsPublisher.sink { [weak self] theme in
            guard let self else { return }

            if self.appSettings.showInverterTemperature != theme.showInverterTemperature ||
                self.appSettings.shouldInvertCT2 != theme.shouldInvertCT2 ||
                self.appSettings.shouldCombineCT2WithPVPower != theme.shouldCombineCT2WithPVPower
            {
                self.appSettings = theme
                Task { [weak self] in
                    await self?.loadData()
                }
            }
        }
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    @MainActor
    func stopTimer() async {
        self.timer?.invalidate()
        self.timer = nil
    }

    @MainActor
    func loadData() async {
        guard self.isLoading == false else { return }
        self.isLoading = true
        
        defer { isLoading = false }

        do {
            if self.configManager.currentDevice.value == nil {
                try await self.configManager.fetchDevices()
            }

            guard let currentDevice = configManager.currentDevice.value else {
                self.state = .failed(nil, "No devices found. Please logout and try logging in again.")
                return
            }

            self.latestDeviceSN = currentDevice.deviceSN

            if case .failed = self.state {
                state = .unloaded
            }

            let real = try await loadRealData(currentDevice, config: configManager)
            let currentStatusCalculator = CurrentStatusCalculator(device: currentDevice,
                                                                  response: real,
                                                                  config: configManager)
            self.currentStatusCalculator = currentStatusCalculator

            let battery = BatteryViewModel.make(currentDevice: currentDevice, real: real)
            if battery.hasBattery {
                Task {
                    if let batterySettings = try? await network.fetchBatterySettings(deviceSN: currentDevice.deviceSN) {
                        self.configManager.minSOC = batterySettings.minSocOnGridPercent
                    }
                }
            }

            let (totals, financialModel, generation) = try await self.loadTotals(for: currentDevice)
            let todaySolarForecast = try await loadTotalSolarForecastForToday()

            let summary = LoadedPowerFlowViewModel(
                currentValuesPublisher: currentStatusCalculator.currentValuesPublisher,
                battery: battery,
                currentDevice: currentDevice,
                network: self.network,
                configManager: self.configManager,
                totals: totals,
                financialModel: financialModel,
                generation: generation,
                todaySolarForecast: todaySolarForecast
            )

            if Task.isCancelled { return }

            self.state = .loaded(summary)
            self.lastUpdated = currentStatusCalculator.lastUpdate
            self.calculateTicks(historicalViewModel: currentStatusCalculator)
        } catch {
            await self.stopTimer()
            self.state = .failed(error, error.localizedDescription)
        }
    }

    private func loadTotalSolarForecastForToday() async throws -> Double? {
        let settings = self.configManager.solcastSettings
        guard let apiKey = settings.apiKey,
              settings.sites.any,
              configManager.showTotalYieldOnPowerFlow else { return nil }
        let service = self.solarForecastProvider()
        let now = Date()
        let today = Calendar.current.startOfDay(for: now)

        let siteTotals = try await settings.sites.asyncMap { site in
            let data = try await service.fetchForecast(for: site, apiKey: apiKey, ignoreCache: false)
            return data.forecasts.filter { $0.periodEnd.isSame(as: today) }
                .filter { !configManager.useRollingSolarForecastTotalForToday || (configManager.useRollingSolarForecastTotalForToday && $0.periodEnd < now) }
                .total()
        }

        return siteTotals.reduce(0) { $0 + $1 }
    }

    private func loadTotals(for device: Device) async throws -> (TotalsViewModel?, EnergyStatsFinancialModel?, GenerationViewModel?) {
        guard self.configManager.showHomeTotalOnPowerFlow ||
            self.configManager.showGridTotalsOnPowerFlow ||
            self.configManager.showFinancialEarnings ||
            self.configManager.showTotalYieldOnPowerFlow ||
            (self.configManager.showTodayPercentageSolarForecastAchieved && configManager.showTotalYieldOnPowerFlow) else { return (nil, nil, nil) }

        let generation = try await self.loadGeneration(for: device)
        let totals = try TotalsViewModel(reports: await self.loadReportData(device), generationViewModel: generation)
        generation?.updatePvTotal(totals.solar)
        let financialModel = EnergyStatsFinancialModel(totalsViewModel: totals, config: self.configManager)

        if Task.isCancelled { return (nil, nil, nil) }

        return (totals, financialModel, generation)
    }

    private func loadGeneration(for device: Device) async throws -> GenerationViewModel? {
        guard self.configManager.showTotalYieldOnPowerFlow ||
            self.configManager.powerFlowStrings.enabled ||
            self.configManager.ct2DisplayMode != .hidden ||
            self.configManager.shouldCombineCT2WithPVPower ||
            (self.configManager.showTodayPercentageSolarForecastAchieved && configManager.showTotalYieldOnPowerFlow)
        else { return nil }

        return try await GenerationViewModelBuilder.build(
            configManager: self.configManager,
            network: self.network,
            device: device
        )
    }

    private func loadReportData(_ currentDevice: Device) async throws -> [OpenReportResponse] {
        var reportVariables = [ReportVariable.loads, .feedIn, .gridConsumption, .pvEnergyTotal]
        if currentDevice.hasBattery {
            reportVariables.append(contentsOf: [.chargeEnergyToTal, .dischargeEnergyToTal])
        }

        return try await self.network.fetchReport(deviceSN: currentDevice.deviceSN,
                                                  variables: reportVariables,
                                                  queryDate: .now(),
                                                  reportType: .month)
    }

    private func loadRealData(_ currentDevice: Device, config: ConfigManaging) async throws -> OpenQueryResponse {
        var variables = [
            "feedinPower",
            "gridConsumptionPower",
            "loadsPower",
            "generationPower",
            "pvPower",
            "meterPower2",
            "ambientTemperation",
            "invTemperation",
            "batChargePower",
            "batDischargePower",
            "SoC",
            "SoC_1",
            "batTemperature",
            "batTemperature_1",
            "batTemperature_2",
            "ResidualEnergy",
            "maxChargeCurrent"
        ]

        if config.powerFlowStrings.enabled {
            variables.append(contentsOf: config.powerFlowStrings.variableNames())
        }

        return try await self.network.fetchRealData(
            deviceSN: currentDevice.deviceSN,
            variables: variables
        )
    }

    func calculateTicks(historicalViewModel: CurrentStatusCalculator) {
        switch self.configManager.refreshFrequency {
        case .ONE_MINUTE:
            self.totalTicks = 60
        case .FIVE_MINUTES:
            self.totalTicks = 300
        case .AUTO:
            if self.configManager.isDemoUser {
                self.totalTicks = 300
            } else {
                self.totalTicks = Int(300 - (Date().timeIntervalSince(historicalViewModel.lastUpdate)) + 10)
                if self.totalTicks <= 0 {
                    self.totalTicks = 300
                }
            }
        }
    }

    @objc
    func didBecomeActiveNotification() {
        if self.visible {
            Task { await self.timerFired() }
        }
    }

    @objc
    func willResignActiveNotification() {
        Task { await self.stopTimer() }
    }

    func sleep() async {
        do {
            try await Task.sleep(nanoseconds: 1_000_000_000)
        } catch {}
    }
}
