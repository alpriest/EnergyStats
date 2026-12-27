//
//  AppSettings.swift
//  Energy Stats
//
//  Created by Alistair Priest on 02/04/2023.
//

import Combine
import Foundation

public enum PowerTabStyle: Int, Codable {
    case flow = 0
    case tabular = 1
}

public enum SelfSufficiencyEstimateMode: Int, RawRepresentable {
    case off = 0
    case net = 1
    case absolute = 2
}

public struct AppSettings: Equatable {
    public var showColouredLines: Bool
    public var showBatteryTemperature: Bool
    public var refreshFrequency: RefreshFrequency
    public var showSunnyBackground: Bool
    public var decimalPlaces: Int
    public var showBatteryEstimate: Bool
    public var showUsableBatteryOnly: Bool
    public var displayUnit: DisplayUnit
    public var selfSufficiencyEstimateMode: SelfSufficiencyEstimateMode
    public var showFinancialEarnings: Bool
    public var feedInPriceRates: [EnergyPriceRate]
    public var gridImportPriceRates: [EnergyPriceRate]
    public var showInverterTemperature: Bool
    public var showHomeTotalOnPowerFlow: Bool
    public var showInverterIcon: Bool
    public var shouldInvertCT2: Bool
    public var showInverterStationName: Bool
    public var showGridTotalsOnPowerFlow: Bool
    public var showLastUpdateTimestamp: Bool
    public var solarDefinitions: SolarRangeDefinitions
    public var parameterGroups: [ParameterGroup]
    public var shouldCombineCT2WithPVPower: Bool
    public var showGraphValueDescriptions: Bool
    public var solcastSettings: SolcastSettings
    public var dataCeiling: DataCeiling
    public var showTotalYieldOnPowerFlow: Bool
    public var showFinancialSummaryOnFlowPage: Bool
    public var separateParameterGraphsByUnit: Bool
    public var currencySymbol: String
    public var showInverterTypeName: Bool
    public var powerFlowStrings: PowerFlowStringsSettings
    public var showBatteryPercentageRemaining: Bool
    public var showBatteryMaxChargeCurrent: Bool
    public var showSelfSufficiencyStatsGraphOverlay: Bool
    public var truncatedYAxisOnParameterGraphs: Bool
    public var earningsModel: EarningsModel
    public var minSOC: Double
    public var batteryTemperatureDisplayMode: BatteryTemperatureDisplayMode
    public var showInverterScheduleQuickLink: Bool
    public var fetchSolcastOnAppLaunch: Bool
    public var ct2DisplayMode: CT2DisplayMode
    public var shouldCombineCT2WithLoadsPower: Bool
    public var detectedActiveTemplate: String?
    public var showInverterConsumption: Bool
    public var showBatterySOCOnDailyStats: Bool
    public var allowNegativeLoad: Bool
    public var showOutputEnergyOnStats: Bool
    public var isReadOnly: Bool
    public var deductInverterConsumptionFromGridAvoided: Bool
    public var powerTabStyle: PowerTabStyle
    public var powerTabTabularItems: [SelectablePowerTabTabularItem]
    public var powerTabTabularFontSize: Double

    public init(
        showColouredLines: Bool,
        showBatteryTemperature: Bool,
        refreshFrequency: RefreshFrequency,
        showSunnyBackground: Bool,
        decimalPlaces: Int,
        showBatteryEstimate: Bool,
        showUsableBatteryOnly: Bool,
        displayUnit: DisplayUnit,
        selfSufficiencyEstimateMode: SelfSufficiencyEstimateMode,
        showFinancialEarnings: Bool,
        feedInPriceRates: [EnergyPriceRate],
        gridImportPriceRates: [EnergyPriceRate],
        showInverterTemperature: Bool,
        showHomeTotalOnPowerFlow: Bool,
        showInverterIcon: Bool,
        shouldInvertCT2: Bool,
        showInverterStationName: Bool,
        showGridTotalsOnPowerFlow: Bool,
        showLastUpdateTimestamp: Bool,
        solarDefinitions: SolarRangeDefinitions,
        parameterGroups: [ParameterGroup],
        shouldCombineCT2WithPVPower: Bool,
        showGraphValueDescriptions: Bool,
        solcastSettings: SolcastSettings,
        dataCeiling: DataCeiling,
        showTotalYieldOnPowerFlow: Bool,
        showFinancialSummaryOnFlowPage: Bool,
        separateParameterGraphsByUnit: Bool,
        currencySymbol: String,
        showInverterTypeName: Bool,
        powerFlowStrings: PowerFlowStringsSettings,
        showBatteryPercentageRemaining: Bool,
        showBatteryMaxChargeCurrent: Bool,
        showSelfSufficiencyStatsGraphOverlay: Bool,
        truncatedYAxisOnParameterGraphs: Bool,
        earningsModel: EarningsModel,
        minSOC: Double,
        batteryTemperatureDisplayMode: BatteryTemperatureDisplayMode,
        showInverterScheduleQuickLink: Bool,
        fetchSolcastOnAppLaunch: Bool,
        ct2DisplayMode: CT2DisplayMode,
        shouldCombineCT2WithLoadsPower: Bool,
        detectedActiveTemplate: String?,
        showInverterConsumption: Bool,
        showBatterySOCOnDailyStats: Bool,
        allowNegativeLoad: Bool,
        showOutputEnergyOnStats: Bool,
        isReadOnly: Bool,
        deductInverterConsumptionFromGridAvoided: Bool,
        powerTabStyle: PowerTabStyle = .flow,
        powerTabTabularItems: [SelectablePowerTabTabularItem] = SelectablePowerTabTabularItem.defaults,
        powerTabTabularFontSize: Double = 28.0
    ) {
        self.showColouredLines = showColouredLines
        self.showBatteryTemperature = showBatteryTemperature
        self.refreshFrequency = refreshFrequency
        self.showSunnyBackground = showSunnyBackground
        self.decimalPlaces = decimalPlaces
        self.showBatteryEstimate = showBatteryEstimate
        self.showUsableBatteryOnly = showUsableBatteryOnly
        self.displayUnit = displayUnit
        self.showTotalYieldOnPowerFlow = showTotalYieldOnPowerFlow
        self.selfSufficiencyEstimateMode = selfSufficiencyEstimateMode
        self.showFinancialEarnings = showFinancialEarnings
        self.feedInPriceRates = feedInPriceRates
        self.gridImportPriceRates = gridImportPriceRates
        self.showInverterTemperature = showInverterTemperature
        self.showHomeTotalOnPowerFlow = showHomeTotalOnPowerFlow
        self.showInverterIcon = showInverterIcon
        self.shouldInvertCT2 = shouldInvertCT2
        self.showInverterStationName = showInverterStationName
        self.showGridTotalsOnPowerFlow = showGridTotalsOnPowerFlow
        self.showLastUpdateTimestamp = showLastUpdateTimestamp
        self.solarDefinitions = solarDefinitions
        self.parameterGroups = parameterGroups
        self.shouldCombineCT2WithPVPower = shouldCombineCT2WithPVPower
        self.showGraphValueDescriptions = showGraphValueDescriptions
        self.solcastSettings = solcastSettings
        self.dataCeiling = dataCeiling
        self.showFinancialSummaryOnFlowPage = showFinancialSummaryOnFlowPage
        self.separateParameterGraphsByUnit = separateParameterGraphsByUnit
        self.currencySymbol = currencySymbol
        self.showInverterTypeName = showInverterTypeName
        self.powerFlowStrings = powerFlowStrings
        self.showBatteryPercentageRemaining = showBatteryPercentageRemaining
        self.showBatteryMaxChargeCurrent = showBatteryMaxChargeCurrent
        self.showSelfSufficiencyStatsGraphOverlay = showSelfSufficiencyStatsGraphOverlay
        self.truncatedYAxisOnParameterGraphs = truncatedYAxisOnParameterGraphs
        self.earningsModel = earningsModel
        self.minSOC = minSOC
        self.batteryTemperatureDisplayMode = batteryTemperatureDisplayMode
        self.showInverterScheduleQuickLink = showInverterScheduleQuickLink
        self.fetchSolcastOnAppLaunch = fetchSolcastOnAppLaunch
        self.ct2DisplayMode = ct2DisplayMode
        self.shouldCombineCT2WithLoadsPower = shouldCombineCT2WithLoadsPower
        self.detectedActiveTemplate = detectedActiveTemplate
        self.showInverterConsumption = showInverterConsumption
        self.showBatterySOCOnDailyStats = showBatterySOCOnDailyStats
        self.allowNegativeLoad = allowNegativeLoad
        self.showOutputEnergyOnStats = showOutputEnergyOnStats
        self.isReadOnly = isReadOnly
        self.deductInverterConsumptionFromGridAvoided = deductInverterConsumptionFromGridAvoided
        self.powerTabStyle = powerTabStyle
        self.powerTabTabularItems = powerTabTabularItems
        self.powerTabTabularFontSize = powerTabTabularFontSize
    }

    public func copy(
        showColouredLines: Bool? = nil,
        showBatteryTemperature: Bool? = nil,
        refreshFrequency: RefreshFrequency? = nil,
        showSunnyBackground: Bool? = nil,
        decimalPlaces: Int? = nil,
        showBatteryEstimate: Bool? = nil,
        showUsableBatteryOnly: Bool? = nil,
        displayUnit: DisplayUnit? = nil,
        selfSufficiencyEstimateMode: SelfSufficiencyEstimateMode? = nil,
        showFinancialEarnings: Bool? = nil,
        feedInPriceRates: [EnergyPriceRate]? = nil,
        gridImportPriceRates: [EnergyPriceRate]? = nil,
        showInverterTemperature: Bool? = nil,
        showHomeTotalOnPowerFlow: Bool? = nil,
        showInverterIcon: Bool? = nil,
        shouldInvertCT2: Bool? = nil,
        showInverterStationName: Bool? = nil,
        showGridTotalsOnPowerFlow: Bool? = nil,
        showLastUpdateTimestamp: Bool? = nil,
        solarDefinitions: SolarRangeDefinitions? = nil,
        parameterGroups: [ParameterGroup]? = nil,
        shouldCombineCT2WithPVPower: Bool? = nil,
        showGraphValueDescriptions: Bool? = nil,
        solcastSettings: SolcastSettings? = nil,
        dataCeiling: DataCeiling? = nil,
        showTotalYieldOnPowerFlow: Bool? = nil,
        showFinancialSummaryOnFlowPage: Bool? = nil,
        separateParameterGraphsByUnit: Bool? = nil,
        currencySymbol: String? = nil,
        showInverterTypeName: Bool? = nil,
        powerFlowStrings: PowerFlowStringsSettings? = nil,
        showBatteryPercentageRemaining: Bool? = nil,
        showBatteryMaxChargeCurrent: Bool? = nil,
        showSelfSufficiencyStatsGraphOverlay: Bool? = nil,
        truncatedYAxisOnParameterGraphs: Bool? = nil,
        earningsModel: EarningsModel? = nil,
        minSOC: Double? = nil,
        batteryTemperatureDisplayMode: BatteryTemperatureDisplayMode? = nil,
        showInverterScheduleQuickLink: Bool? = nil,
        fetchSolcastOnAppLaunch: Bool? = nil,
        ct2DisplayMode: CT2DisplayMode? = nil,
        shouldCombineCT2WithLoadsPower: Bool? = nil,
        detectedActiveTemplate: String? = nil,
        showInverterConsumption: Bool? = nil,
        showBatterySOCOnDailyStats: Bool? = nil,
        allowNegativeLoad: Bool? = nil,
        showOutputEnergyOnStats: Bool? = nil,
        isReadOnly: Bool? = nil,
        deductInverterConsumptionFromGridAvoided: Bool? = nil,
        powerTabStyle: PowerTabStyle? = nil,
        powerTabTabularItems: [SelectablePowerTabTabularItem]? = nil,
        powerTabTabularFontSize: Double? = nil
    ) -> AppSettings {
        AppSettings(
            showColouredLines: showColouredLines ?? self.showColouredLines,
            showBatteryTemperature: showBatteryTemperature ?? self.showBatteryTemperature,
            refreshFrequency: refreshFrequency ?? self.refreshFrequency,
            showSunnyBackground: showSunnyBackground ?? self.showSunnyBackground,
            decimalPlaces: decimalPlaces ?? self.decimalPlaces,
            showBatteryEstimate: showBatteryEstimate ?? self.showBatteryEstimate,
            showUsableBatteryOnly: showUsableBatteryOnly ?? self.showUsableBatteryOnly,
            displayUnit: displayUnit ?? self.displayUnit,
            selfSufficiencyEstimateMode: selfSufficiencyEstimateMode ?? self.selfSufficiencyEstimateMode,
            showFinancialEarnings: showFinancialEarnings ?? self.showFinancialEarnings,
            feedInPriceRates: feedInPriceRates ?? self.feedInPriceRates,
            gridImportPriceRates: gridImportPriceRates ?? self.gridImportPriceRates,
            showInverterTemperature: showInverterTemperature ?? self.showInverterTemperature,
            showHomeTotalOnPowerFlow: showHomeTotalOnPowerFlow ?? self.showHomeTotalOnPowerFlow,
            showInverterIcon: showInverterIcon ?? self.showInverterIcon,
            shouldInvertCT2: shouldInvertCT2 ?? self.shouldInvertCT2,
            showInverterStationName: showInverterStationName ?? self.showInverterStationName,
            showGridTotalsOnPowerFlow: showGridTotalsOnPowerFlow ?? self.showGridTotalsOnPowerFlow,
            showLastUpdateTimestamp: showLastUpdateTimestamp ?? self.showLastUpdateTimestamp,
            solarDefinitions: solarDefinitions ?? self.solarDefinitions,
            parameterGroups: parameterGroups ?? self.parameterGroups,
            shouldCombineCT2WithPVPower: shouldCombineCT2WithPVPower ?? self.shouldCombineCT2WithPVPower,
            showGraphValueDescriptions: showGraphValueDescriptions ?? self.showGraphValueDescriptions,
            solcastSettings: solcastSettings ?? self.solcastSettings,
            dataCeiling: dataCeiling ?? self.dataCeiling,
            showTotalYieldOnPowerFlow: showTotalYieldOnPowerFlow ?? self.showTotalYieldOnPowerFlow,
            showFinancialSummaryOnFlowPage: showFinancialSummaryOnFlowPage ?? self.showFinancialSummaryOnFlowPage,
            separateParameterGraphsByUnit: separateParameterGraphsByUnit ?? self.separateParameterGraphsByUnit,
            currencySymbol: currencySymbol ?? self.currencySymbol,
            showInverterTypeName: showInverterTypeName ?? self.showInverterTypeName,
            powerFlowStrings: powerFlowStrings ?? self.powerFlowStrings,
            showBatteryPercentageRemaining: showBatteryPercentageRemaining ?? self.showBatteryPercentageRemaining,
            showBatteryMaxChargeCurrent: showBatteryMaxChargeCurrent ?? self.showBatteryMaxChargeCurrent,
            showSelfSufficiencyStatsGraphOverlay: showSelfSufficiencyStatsGraphOverlay ?? self.showSelfSufficiencyStatsGraphOverlay,
            truncatedYAxisOnParameterGraphs: truncatedYAxisOnParameterGraphs ?? self.truncatedYAxisOnParameterGraphs,
            earningsModel: earningsModel ?? self.earningsModel,
            minSOC: minSOC ?? self.minSOC,
            batteryTemperatureDisplayMode: batteryTemperatureDisplayMode ?? self.batteryTemperatureDisplayMode,
            showInverterScheduleQuickLink: showInverterScheduleQuickLink ?? self.showInverterScheduleQuickLink,
            fetchSolcastOnAppLaunch: fetchSolcastOnAppLaunch ?? self.fetchSolcastOnAppLaunch,
            ct2DisplayMode: ct2DisplayMode ?? self.ct2DisplayMode,
            shouldCombineCT2WithLoadsPower: shouldCombineCT2WithLoadsPower ?? self.shouldCombineCT2WithLoadsPower,
            detectedActiveTemplate: detectedActiveTemplate ?? self.detectedActiveTemplate,
            showInverterConsumption: showInverterConsumption ?? self.showInverterConsumption,
            showBatterySOCOnDailyStats: showBatterySOCOnDailyStats ?? self.showBatterySOCOnDailyStats,
            allowNegativeLoad: allowNegativeLoad ?? self.allowNegativeLoad,
            showOutputEnergyOnStats: showOutputEnergyOnStats ?? self.showOutputEnergyOnStats,
            isReadOnly: isReadOnly ?? self.isReadOnly,
            deductInverterConsumptionFromGridAvoided: deductInverterConsumptionFromGridAvoided ?? self.deductInverterConsumptionFromGridAvoided,
            powerTabStyle: powerTabStyle ?? self.powerTabStyle,
            powerTabTabularItems: powerTabTabularItems ?? self.powerTabTabularItems,
            powerTabTabularFontSize: powerTabTabularFontSize ?? self.powerTabTabularFontSize
        )
    }

    public static func make(from config: ConfigManaging) -> AppSettings {
        AppSettings(
            showColouredLines: config.showColouredLines,
            showBatteryTemperature: config.showBatteryTemperature,
            refreshFrequency: config.refreshFrequency,
            showSunnyBackground: config.showSunnyBackground,
            decimalPlaces: config.decimalPlaces,
            showBatteryEstimate: config.showBatteryEstimate,
            showUsableBatteryOnly: config.showUsableBatteryOnly,
            displayUnit: config.displayUnit,
            selfSufficiencyEstimateMode: config.selfSufficiencyEstimateMode,
            showFinancialEarnings: config.showFinancialEarnings,
            feedInPriceRates: config.feedInPriceRates,
            gridImportPriceRates: config.gridImportPriceRates,
            showInverterTemperature: config.showInverterTemperature,
            showHomeTotalOnPowerFlow: config.showHomeTotalOnPowerFlow,
            showInverterIcon: config.showInverterIcon,
            shouldInvertCT2: config.shouldInvertCT2,
            showInverterStationName: config.showInverterStationName,
            showGridTotalsOnPowerFlow: config.showGridTotalsOnPowerFlow,
            showLastUpdateTimestamp: config.showLastUpdateTimestamp,
            solarDefinitions: config.solarDefinitions,
            parameterGroups: config.parameterGroups,
            shouldCombineCT2WithPVPower: config.shouldCombineCT2WithPVPower,
            showGraphValueDescriptions: config.showGraphValueDescriptions,
            solcastSettings: config.solcastSettings,
            dataCeiling: config.dataCeiling,
            showTotalYieldOnPowerFlow: config.showTotalYieldOnPowerFlow,
            showFinancialSummaryOnFlowPage: config.showFinancialSummaryOnFlowPage,
            separateParameterGraphsByUnit: config.separateParameterGraphsByUnit,
            currencySymbol: config.currencySymbol,
            showInverterTypeName: config.showInverterTypeName,
            powerFlowStrings: config.powerFlowStrings,
            showBatteryPercentageRemaining: config.showBatteryPercentageRemaining,
            showBatteryMaxChargeCurrent: config.showBatteryMaxChargeCurrent,
            showSelfSufficiencyStatsGraphOverlay: config.showSelfSufficiencyStatsGraphOverlay,
            truncatedYAxisOnParameterGraphs: config.truncatedYAxisOnParameterGraphs,
            earningsModel: config.earningsModel,
            minSOC: config.minSOC,
            batteryTemperatureDisplayMode: config.batteryTemperatureDisplayMode,
            showInverterScheduleQuickLink: config.showInverterScheduleQuickLink,
            fetchSolcastOnAppLaunch: config.fetchSolcastOnAppLaunch,
            ct2DisplayMode: config.ct2DisplayMode,
            shouldCombineCT2WithLoadsPower: config.shouldCombineCT2WithLoadsPower,
            detectedActiveTemplate: nil,
            showInverterConsumption: config.showInverterConsumption,
            showBatterySOCOnDailyStats: config.showBatterySOCOnDailyStats,
            allowNegativeLoad: config.allowNegativeLoad,
            showOutputEnergyOnStats: config.showOutputEnergyOnStats,
            isReadOnly: config.isReadOnly,
            deductInverterConsumptionFromGridAvoided: config.deductInverterConsumptionFromGridAvoided,
            powerTabStyle: config.powerTabStyle,
            powerTabTabularItems: config.powerTabTabularItems,
            powerTabTabularFontSize: config.powerTabTabularFontSize
        )
    }
}

public typealias LatestAppSettingsPublisher = AnyPublisher<AppSettings, Never>
