//
//  BatteryChargeScheduleSettingsViewModel.swift
//  Energy Stats
//
//  Created by Alistair Priest on 27/07/2023.
//

import Combine
import Energy_Stats_Core
import Foundation
import Observation

struct BatteryChargeScheduleSettingsViewData: Copiable {
    var timePeriod1: ChargeTimePeriod
    var timePeriod2: ChargeTimePeriod
    var summary: AttributedString

    func create(copying previous: BatteryChargeScheduleSettingsViewData) -> BatteryChargeScheduleSettingsViewData {
        BatteryChargeScheduleSettingsViewData(
            timePeriod1: previous.timePeriod1,
            timePeriod2: previous.timePeriod2,
            summary: previous.summary
        )
    }
}

@MainActor
@Observable
final class BatteryChargeScheduleSettingsViewModel: @preconcurrency HasLoadState, ViewDataProviding {
    typealias ViewData = BatteryChargeScheduleSettingsViewData

    private let networking: Networking
    private let config: ConfigManaging
    private var cancellable: AnyCancellable?
    var state: LoadState = .inactive
    var alertContent: AlertContent?
    var isDirty = false
    var viewData = ViewData(
        timePeriod1: .init(index: 1, start: Date(), end: Date(), enabled: false),
        timePeriod2: .init(index: 2, start: Date(), end: Date(), enabled: false),
        summary: ""
    ) { didSet {
        isDirty = viewData != originalValue
    }}
    var originalValue: ViewData?

    init(networking: Networking, config: ConfigManaging) {
        self.networking = networking
        self.config = config
    }

    func load() {
        guard state == .inactive else { return }

        Task { @MainActor in
            guard state == .inactive else { return }
            guard let deviceSN = config.currentDevice.value?.deviceSN else { return }
            await setState(.active(.loading))

            do {
                let settings = try await networking.fetchBatteryTimes(deviceSN: deviceSN)
                let timePeriod1: ChargeTimePeriod
                let timePeriod2: ChargeTimePeriod

                if let first = settings[safe: 0] {
                    timePeriod1 = ChargeTimePeriod(index: 1, startTime: first.startTime, endTime: first.endTime, enabled: first.enable)
                } else {
                    timePeriod1 = .now()
                }

                if let second = settings[safe: 1] {
                    timePeriod2 = ChargeTimePeriod(index: 2, startTime: second.startTime, endTime: second.endTime, enabled: second.enable)
                } else {
                    timePeriod2 = .now()
                }

                let viewData = ViewData(
                    timePeriod1: timePeriod1,
                    timePeriod2: timePeriod2,
                    summary: generateSummary(period1: timePeriod1, period2: timePeriod2)
                )
                self.originalValue = viewData
                self.viewData = viewData

                await setState(.inactive)
            } catch {
                await setState(.error(error, "Could not load settings"))
            }
        }
    }

    func retry() {
        guard state.isError else { return }
        state = .inactive
        load()
    }

    func save() {
        Task { @MainActor in
            guard let deviceSN = config.currentDevice.value?.deviceSN else { return }
            await setState(.active(.saving))

            do {
                let times: [ChargeTime] = [
                    viewData.timePeriod1.asChargeTime(),
                    viewData.timePeriod2.asChargeTime()
                ]

                try await networking.setBatteryTimes(deviceSN: deviceSN, times: times)
                resetDirtyState()
                alertContent = AlertContent(title: "Success", message: "battery_charge_schedule_settings_saved")
                await setState(.inactive)
            } catch let NetworkError.foxServerError(code, _) where code == 44096 {
                alertContent = AlertContent(title: "Failed", message: "cannot_save_due_to_active_schedule")
                await setState(.inactive)
            } catch {
                await setState(.error(error, "Could not save settings"))
            }
        }
    }

    func reset() {
        viewData = viewData.copy {
            $0.timePeriod1 = ChargeTimePeriod(index: 1, start: .zero(), end: .zero(), enabled: false)
            $0.timePeriod2 = ChargeTimePeriod(index: 2, start: .zero(), end: .zero(), enabled: false)
        }
    }

    func updateSummary(period1: ChargeTimePeriod, period2: ChargeTimePeriod) {
        viewData = viewData.copy {
            $0.summary = generateSummary(period1: period1, period2: period2)
        }
    }

    private func generateSummary(period1: ChargeTimePeriod, period2: ChargeTimePeriod) -> AttributedString {
        var result = AttributedString()
        
        return result
    }
}

extension ChargeTimePeriod {
    static func now() -> ChargeTimePeriod {
        .init(index: 1, start: Date(), end: Date(), enabled: false)
    }
}
