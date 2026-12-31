//
//  LatestDataAsFlowTabView.swift
//  Energy Stats
//
//  Created by Alistair Priest on 08/09/2022.
//

import Combine
import Energy_Stats_Core
import SwiftUI

struct LatestDataTabView: View {
    @State private var viewModel: LatestDataTabViewModel
    @State private var appSettings: AppSettings
    private var appSettingsPublisher: LatestAppSettingsPublisher
    @AppStorage("showLastUpdateTimestamp") private var showLastUpdateTimestamp: Bool = false
    private let templateStore: TemplateStoring
    private let networking: Networking

    init(
        configManager: ConfigManaging,
        networking: Networking,
        userManager: UserManager,
        templateStore: TemplateStoring,
        solarForecastProvider: @escaping SolarForecastProviding
    ) {
        _viewModel = .init(wrappedValue: LatestDataTabViewModel(networking, configManager: configManager, userManager: userManager, solarForecastProvider: solarForecastProvider))
        self.appSettingsPublisher = configManager.appSettingsPublisher
        self.appSettings = configManager.currentAppSettings
        self.templateStore = templateStore
        self.networking = networking
    }

    var body: some View {
        GeometryReader { geometry in
            VStack {
                switch viewModel.state {
                case let .loaded(summary):
                    switch appSettings.powerTabStyle {
                    case .flow:
                        LoadedLatestDataAsFlowView(
                            configManager: viewModel.configManager,
                            viewModel: summary,
                            networking: networking,
                            templateStore: templateStore,
                            availableWidth: geometry.size.width
                        )

                    case .list:
                        LoadedLatestDataAsListView(
                            configManager: viewModel.configManager,
                            viewModel: summary
                        )

                    case .grid:
                        LoadedLatestDataAsGridView(
                            configManager: viewModel.configManager,
                            viewModel: summary
                        )
                    }

                    Spacer()

                    updateFooterMessage()
                case let .failed(error, reason):
                    Spacer()
                    ErrorAlertView(cause: error, message: reason, options: .all) {
                        Task { await viewModel.timerFired() }
                    }
                    Spacer()
                case .unloaded:
                    Spacer()
                    LoadingView(message: .loading)
                        .frame(maxWidth: .infinity)
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(background().edgesIgnoringSafeArea(.all))
        .task {
            await viewModel.viewAppeared()
        }
        .onReceive(appSettingsPublisher) {
            self.appSettings = $0
        }
        .trackVisibility(on: viewModel)
        .analyticsScreen(.powerFlowTab)
    }

    @ViewBuilder
    func background() -> some View {
        switch appSettings.showSunnyBackground {
        case true:
            backgroundGradient
        case false:
            Color.background
        }
    }

    @ViewBuilder
    func updateFooterMessage() -> some View {
        HStack {
            if appSettings.showLastUpdateTimestamp {
                lastUpdateMessage()
                nextUpdateMessage()
            } else {
                Group {
                    if showLastUpdateTimestamp {
                        lastUpdateMessage()
                    } else {
                        nextUpdateMessage()
                    }
                }.onTapGesture {
                    showLastUpdateTimestamp.toggle()
                }
            }
        }
        .monospacedDigit()
        .font(.caption)
        .foregroundColor(Color("text_dimmed"))
    }

    @ViewBuilder
    func nextUpdateMessage() -> some View {
        TimelineView(.periodic(from: .now, by: 1)) { context in
            let secondsRemaining = max(0, Int(ceil(viewModel.nextUpdate.timeIntervalSince(context.date))))
            let text = String(key: .nextUpdateIn) + " " + PreciseDateTimeFormatter.localizedString(from: secondsRemaining)
            let accessibilityText = String(key: .nextUpdateIn) + " " + PreciseDateTimeFormatter.localizedAccessibilityString(from: secondsRemaining)

            Text(text)
                .accessibilityLabel(accessibilityText)
        }
    }

    @ViewBuilder func lastUpdateMessage() -> some View {
        Text("Last update") +
            Text(" ") +
            Text(viewModel.lastUpdated, formatter: DateFormatter.hourMinuteSecond)
    }

    private var backgroundGradient: some View {
        switch viewModel.state {
        case .loaded:
            return LinearGradient(colors: [Color("Sunny"), Color.background], startPoint: UnitPoint(x: -0.6, y: 0.0), endPoint: UnitPoint(x: 0, y: 0.5))
        case .failed:
            return LinearGradient(colors: [Color.red.opacity(0.7), Color.background], startPoint: UnitPoint(x: -1.0, y: 0.0), endPoint: UnitPoint(x: 0, y: 0.7))
        case .unloaded:
            return LinearGradient(colors: [Color.white.opacity(0.5), Color.background], startPoint: UnitPoint(x: -1.0, y: 0.0), endPoint: UnitPoint(x: 0, y: 0.7))
        }
    }
}

#if DEBUG
#Preview {
    LatestDataTabView(configManager: ConfigManager.preview(),
                      networking: NetworkService.preview(),
                      userManager: UserManager.preview(),
                      templateStore: TemplateStore.preview(),
                      solarForecastProvider: { DemoSolcast() })
}
#endif
