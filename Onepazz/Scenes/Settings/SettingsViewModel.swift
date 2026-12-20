//
//  SettingsViewModel.swift
//  Onepazz
//

import Foundation

/// ViewModel for the Settings tab
/// Follows Dependency Inversion Principle - depends on repository and session abstractions
@MainActor
final class SettingsViewModel: ObservableObject {
    @Published var showSignOutConfirmation = false
    @Published private(set) var isSigningOut = false

    private let authRepository: any AuthRepositoryProtocol
    private let sessionManager: any SessionManagementProtocol
    private let infoDictionary: [String: Any]?

    init(
        authRepository: any AuthRepositoryProtocol,
        sessionManager: any SessionManagementProtocol,
        infoDictionary: [String: Any]? = Bundle.main.infoDictionary
    ) {
        self.authRepository = authRepository
        self.sessionManager = sessionManager
        self.infoDictionary = infoDictionary
    }

    /// Marketing version and build number, e.g. "1.0.0 (1)"
    var appVersion: String {
        let version = infoDictionary?["CFBundleShortVersionString"] as? String ?? "-"
        guard let build = infoDictionary?["CFBundleVersion"] as? String else { return version }
        return "\(version) (\(build))"
    }

    func signOut() async {
        isSigningOut = true
        defer { isSigningOut = false }

        // Clear the local session even if the server call fails so the user is never stuck signed in
        do {
            try await authRepository.logout()
        } catch {
            print("Logout request failed: \(error)")
        }
        sessionManager.clearSession()
    }
}
