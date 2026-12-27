//
//  BatteryChargeTimePeriodView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 26/07/2023.
//

import Combine
import Energy_Stats_Core
import SwiftUI

enum BatteryChargeTimePeriodMode: Equatable {
    case off
    case chargeFromGrid
    case hold
}

struct BatteryChargeTimePeriodView: View {
    @Binding var timePeriod: ChargeTimePeriod
    @State private var errorMessage: String?

    private let title: LocalizedStringKey
    private let disablePeriodURL = URL(string: "energystats://disable-period")!

    init(timePeriod: Binding<ChargeTimePeriod>, title: LocalizedStringKey) {
        self._timePeriod = timePeriod
        self.title = title
    }

    var body: some View {
        Section(
            content: {
                Picker(selection: $timePeriod.mode) {
                    Text("Off").tag(BatteryChargeTimePeriodMode.off)
                    Text("Charge").tag(BatteryChargeTimePeriodMode.chargeFromGrid)
                    Text("Hold").tag(BatteryChargeTimePeriodMode.hold)
                } label: {
                    Text("Mode")
                }.pickerStyle(.segmented)
             
                if timePeriod.mode != .off {
                    CustomTimePicker(start: $timePeriod.start, end: $timePeriod.end, includeSeconds: false)
                }
            },
            header: {
                Text(title)
            },
            footer: {
                Text(timePeriod.summary)
                    .frame(minWidth: 0, maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom)
            }
        )
    }
}

struct BatteryChargeTimePeriodView_Previews: PreviewProvider {
    static var previews: some View {
        Preview()
    }

    struct Preview: View {
        @State private var period = ChargeTimePeriod(index: 1, start: Date(), end: Date(), enabled: true)
        var body: some View {
            Form {
                BatteryChargeTimePeriodView(
                    timePeriod: $period,
                    title: "Period 1"
                )
            }
        }
    }
}
