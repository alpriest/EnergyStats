//
//  ChargeTimePeriod.swift
//  Energy Stats
//
//  Created by Alistair Priest on 26/07/2023.
//

import Energy_Stats_Core
import Foundation

struct ChargeTimePeriod: Equatable {
    let index: Int
    var start: Date
    var end: Date
    var enabled: Bool

    var mode: BatteryChargeTimePeriodMode {
        didSet {
            switch mode {
            case .off:
                start = Date.fromTime(Time.zero())
                end = Date.fromTime(Time.zero())
                enabled = false
            case .chargeFromGrid:
                enabled = true
            case .hold:
                enabled = false
            }
        }
    }

    init(index: Int, start: Date, end: Date, enabled: Bool) {
        self.index = index
        self.start = start
        self.end = end
        self.enabled = enabled
        self.mode = if start.toTime() == .zero() && end.toTime() == .zero() {
            .off
        } else if enabled {
            .chargeFromGrid
        } else {
            .hold
        }
    }

    init(index: Int, startTime: Time, endTime: Time, enabled: Bool) {
        self.init(index: index, start: Date.fromTime(startTime), end: Date.fromTime(endTime), enabled: enabled)
    }

    var description: String {
        String(format: String(key: .chargeTimeSummary), arguments: [
            start.militaryTime(),
            end.militaryTime()
        ])
    }

    var hasTimes: Bool {
        start.toTime() != .zero() || end.toTime() != .zero()
    }

    func asChargeTime() -> ChargeTime {
        ChargeTime(enable: enabled,
                   startTime: start.toTime(),
                   endTime: end.toTime())
    }

    func overlaps(_ otherPeriod: ChargeTimePeriod) -> Bool {
        let thisPeriod = asChargeTime()
        let otherPeriod = otherPeriod.asChargeTime()

        return !(thisPeriod.endTime.hour < otherPeriod.startTime.hour ||
            (thisPeriod.endTime.hour == otherPeriod.startTime.hour && thisPeriod.endTime.minute <= otherPeriod.startTime.minute) ||
            thisPeriod.startTime.hour > otherPeriod.endTime.hour ||
            (thisPeriod.startTime.hour == otherPeriod.endTime.hour && thisPeriod.startTime.minute >= otherPeriod.endTime.minute))
    }
    
    var summary: AttributedString {
        var result = AttributedString()
        var description: AttributedString
        
        if hasTimes {
            if enabled {
                description = AttributedString("The battery will be charged from the grid.")
            } else {
                description = AttributedString("The battery will not discharge to your home. Solar surplus may charge the battery; unmet demand is supplied by the grid.")
            }
        } else {
            description = AttributedString()
        }

        result.append(description)
        result.append(AttributedString("\n\n"))
        
        return result
    }
}
