//
//  EarningsView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 06/09/2023.
//

import Energy_Stats_Core
import OrderedCollections
import SwiftUI

struct EarningsView: View {
    @State var viewModel: EnergyStatsFinancialModel
    let appSettings: AppSettings

    var body: some View {
        HStack {
            ForEach(viewModel.amounts, id: \.self) { amount in
                SubLabelledView(
                    value: amount.formattedAmount(appSettings.currencySymbol),
                    label: LocalizedStringResource(stringLiteral: String(key: amount.shortTitle)),
                    alignment: .center
                )
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(amount.accessibilityLabel(appSettings.currencySymbol))
            }
        }
    }
}

#Preview {
    EarningsView(viewModel: .any(), appSettings: .mock())
}
