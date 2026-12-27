//
//  LeftTabbedView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 23/09/2024.
//

import Energy_Stats_Core
import SwiftUI

enum SelectedTab {
    case PowerFlow
    case Parameters
    case Stats
    case Summary
    case Settings
}

struct LeftTabbedView: View {
    let configManager: ConfigManaging
    let networking: Networking
    let userManager: UserManager
    let solarForecastProvider: SolarForecastProviding
    let templateStore: TemplateStoring
    @State private var settingsTabViewModel: SettingsTabViewModel
    @State private var parametersGraphTabViewModel: ParametersGraphTabViewModel
    @AppStorage("leftTabbedBarVisibility") private var storedVisibility = StoredSplitVisibility.automatic.rawValue

    private var leftBarVisibility: Binding<NavigationSplitViewVisibility> {
        Binding(
            get: {
                StoredSplitVisibility(rawValue: storedVisibility)?
                    .value ?? .automatic
            },
            set: {
                storedVisibility = StoredSplitVisibility($0).rawValue
            }
        )
    }

    init(networking: Networking, userManager: UserManager, configManager: ConfigManaging, solarForecastProvider: @escaping SolarForecastProviding, templateStore: TemplateStoring) {
        self.networking = networking
        self.userManager = userManager
        self.configManager = configManager
        self.solarForecastProvider = solarForecastProvider
        _settingsTabViewModel = State(initialValue: SettingsTabViewModel(
            userManager: userManager,
            config: configManager,
            networking: networking
        ))
        _parametersGraphTabViewModel = State(initialValue: ParametersGraphTabViewModel(
            networking: networking,
            configManager: configManager,
            solarForecastProvider: solarForecastProvider
        ))
        self.templateStore = templateStore
    }

    var body: some View {
        NavigationSplitView(
            columnVisibility: leftBarVisibility,
            sidebar: {
                List {
                    NavigationLink {
                        LatestDataTabView(
                            configManager: configManager,
                            networking: networking,
                            userManager: userManager,
                            templateStore: templateStore,
                            solarForecastProvider: solarForecastProvider
                        )
                    } label: {
                        PowerFlowTabItem()
                    }

                    NavigationLink {
                        StatsTabView(
                            configManager: configManager,
                            networking: networking
                        )
                    } label: {
                        StatsTabItem()
                    }

                    NavigationLink {
                        ParametersGraphTabView(
                            configManager: configManager,
                            viewModel: parametersGraphTabViewModel
                        )
                    } label: {
                        ParametersTabItem()
                    }

                    NavigationLink {
                        SummaryTabView(
                            configManager: configManager,
                            networking: networking,
                            solarForecastProvider: solarForecastProvider
                        )
                    } label: {
                        SummaryTabItem()
                    }

                    NavigationLink {
                        SettingsTabView(
                            viewModel: settingsTabViewModel,
                            configManager: configManager,
                            networking: networking,
                            solarService: solarForecastProvider,
                            templateStore: templateStore
                        )
                    } label: {
                        SettingsTabItem()
                    }
                }
            },
            detail: {
                LatestDataTabView(
                    configManager: configManager,
                    networking: networking,
                    userManager: userManager,
                    templateStore: templateStore,
                    solarForecastProvider: solarForecastProvider
                )
            }
        )
    }
}

#Preview {
    LeftTabbedView(networking: NetworkService.preview(),
                   userManager: .preview(),
                   configManager: ConfigManager.preview(),
                   solarForecastProvider: { DemoSolcast() },
                   templateStore: TemplateStore.preview())
        .environment(VersionChecker(urlSession: URLSession.shared))
}

private enum StoredSplitVisibility: String {
    case automatic
    case all
    case doubleColumn
    case detailOnly

    var value: NavigationSplitViewVisibility {
        switch self {
        case .automatic: .automatic
        case .all: .all
        case .doubleColumn: .doubleColumn
        case .detailOnly: .detailOnly
        }
    }

    init(_ value: NavigationSplitViewVisibility) {
        switch value {
        case .all: self = .all
        case .doubleColumn: self = .doubleColumn
        case .detailOnly: self = .detailOnly
        default: self = .automatic
        }
    }
}

