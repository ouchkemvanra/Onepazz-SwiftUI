//
//  AppRouter.swift
//  Onepazz
//
//  Created by Ouch Kemvanra on 8/25/25.
//

import SwiftUI

// Observable class for scan button visibility
class ScanButtonVisibility: ObservableObject {
    @Published var isVisible: Bool = true

    /// Bumped on every request so a delayed "show" from a page being popped
    /// can't override a "hide" from a page pushed right after it
    private var latestRequest = 0

    func request(_ visible: Bool, after delay: TimeInterval) {
        latestRequest += 1
        let request = latestRequest
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
            guard let self, request == self.latestRequest else { return }
            // Only publish real changes: re-publishing the same value re-renders the router,
            // which re-runs this onAppear and loops forever
            if self.isVisible != visible {
                self.isVisible = visible
            }
        }
    }
}

// View modifier to control scan button visibility
struct ScanButtonVisibilityModifier: ViewModifier {
    @EnvironmentObject var scanButtonVisibility: ScanButtonVisibility
    let isVisible: Bool

    func body(content: Content) -> some View {
        content
            .onAppear {
                scanButtonVisibility.request(isVisible, after: isVisible ? 0.5 : 0)
            }
    }
}

extension View {
    func scanButtonVisible(_ isVisible: Bool = true) -> some View {
        self.modifier(ScanButtonVisibilityModifier(isVisible: isVisible))
    }
}

struct AppRouter: View {
    @EnvironmentObject private var env: AppEnvironment
    @StateObject private var scanButtonVisibility = ScanButtonVisibility()
    @ObservedObject private var languageManager = LanguageManager.shared
    @State private var showQRScanner = false
    @State private var showOnboarding = false
    @State private var selectedTab = 0

    var body: some View {
        Group {
            if !env.hasCompletedOnboarding {
                OnboardingView()
                    .environmentObject(env)
            } else if env.isAuthenticated {
                TabBarContainer(
                    selectedTab: $selectedTab,
                    isTabBarVisible: $scanButtonVisibility.isVisible,
                    onScanTapped: {
                        showQRScanner = true
                    }
                ) {
                    ZStack {
                        switch selectedTab {
                        case 0:
                            NavigationStack {
                                HomePageView(user: .init(name: "Viseth", avatarImage: "avatar1", visitsThisMonth: 12))
                                    .navigationTitle("")
                                    .toolbar(.hidden, for: .navigationBar)
                            }
                        case 1:
                            NavigationStack {
                                ExploreView()
                            }
                        case 2:
                            NavigationStack {
                                ActivityView()
                            }
                        case 3:
                            NavigationStack {
                                SettingsView(
                                    authRepository: env.authRepository,
                                    sessionManager: env.sessionManager
                                )
                            }
                        default:
                            NavigationStack {
                                HomePageView(user: .init(name: "Viseth", avatarImage: "avatar1", visitsThisMonth: 12))
                                    .navigationTitle("")
                                    .toolbar(.hidden, for: .navigationBar)
                            }
                        }
                    }
                }
                .environmentObject(scanButtonVisibility)
                .sheet(isPresented: $showQRScanner) {
                    QRScannerView()
                }
            } else {
                NavigationStack {
                    LoginView()
                }
            }
        }
        // Rebuild the screens when the language changes so every string is looked up again;
        // router state (selected tab, session) lives above this and is kept
        .id(languageManager.currentLanguage)
        .onChange(of: env.isAuthenticated) { isAuthenticated in
            if isAuthenticated {
                selectedTab = 0
            }
        }
    }
}

#Preview {
    let env = AppEnvironment()
    return AppRouter()
        .environmentObject(env)
        .themed(env.theme)
}
