import XCTest
@testable import Onepazz

// MARK: - Mocks

private final class MockAuthRepository: AuthRepositoryProtocol {
    var shouldFailLogout = false
    private(set) var logoutCallCount = 0

    func checkPhone(phone: String, countryCode: String) async -> Result<CheckPhoneData, LoginError> {
        .success(CheckPhoneData(phone: phone))
    }

    func requestOTP(phone: String, countryCode: String) async throws -> OTPResponse {
        OTPResponse(success: true, message: "Success", expiresIn: 300)
    }

    func verifyOTP(phone: String, countryCode: String, otp: String) async throws -> AuthResponse {
        throw URLError(.unsupportedURL)
    }

    func logout() async throws {
        logoutCallCount += 1
        if shouldFailLogout { throw URLError(.notConnectedToInternet) }
    }
}

private final class MockSessionManager: SessionManagementProtocol {
    private(set) var currentSession: AuthSession?
    private(set) var clearSessionCallCount = 0
    var isAuthenticated: Bool { currentSession != nil }

    init(session: AuthSession?) {
        currentSession = session
    }

    func saveSession(_ session: AuthSession) {
        currentSession = session
    }

    func clearSession() {
        clearSessionCallCount += 1
        currentSession = nil
    }
}

private func makeSession() -> AuthSession {
    let user = User(id: "u1", name: "Test", email: "", token: "t", phone: "012678997", refreshToken: "r")
    return AuthSession(user: user, accessToken: "t", refreshToken: "r", expiresAt: Date().addingTimeInterval(3600))
}

// MARK: - SettingsViewModel

@MainActor
final class SettingsViewModelTests: XCTestCase {
    func testSignOutCallsLogoutAndClearsSession() async {
        let repository = MockAuthRepository()
        let session = MockSessionManager(session: makeSession())
        let viewModel = SettingsViewModel(authRepository: repository, sessionManager: session)

        await viewModel.signOut()

        XCTAssertEqual(repository.logoutCallCount, 1)
        XCTAssertEqual(session.clearSessionCallCount, 1)
        XCTAssertFalse(session.isAuthenticated)
        XCTAssertFalse(viewModel.isSigningOut)
    }

    func testSignOutClearsSessionEvenWhenLogoutRequestFails() async {
        let repository = MockAuthRepository()
        repository.shouldFailLogout = true
        let session = MockSessionManager(session: makeSession())
        let viewModel = SettingsViewModel(authRepository: repository, sessionManager: session)

        await viewModel.signOut()

        XCTAssertFalse(session.isAuthenticated)
    }

    func testAppVersionIncludesBuildNumber() {
        let viewModel = SettingsViewModel(
            authRepository: MockAuthRepository(),
            sessionManager: MockSessionManager(session: nil),
            infoDictionary: ["CFBundleShortVersionString": "2.3.0", "CFBundleVersion": "45"]
        )
        XCTAssertEqual(viewModel.appVersion, "2.3.0 (45)")
    }

    func testAppVersionWithoutBuildNumber() {
        let viewModel = SettingsViewModel(
            authRepository: MockAuthRepository(),
            sessionManager: MockSessionManager(session: nil),
            infoDictionary: ["CFBundleShortVersionString": "2.3.0"]
        )
        XCTAssertEqual(viewModel.appVersion, "2.3.0")
    }
}

// MARK: - LanguageManager

final class LanguageManagerTests: XCTestCase {
    private var defaults: UserDefaults!
    private let suiteName = "LanguageManagerTests"

    override func setUp() {
        super.setUp()
        defaults = UserDefaults(suiteName: suiteName)
        defaults.removePersistentDomain(forName: suiteName)
    }

    override func tearDown() {
        defaults.removePersistentDomain(forName: suiteName)
        super.tearDown()
    }

    func testSetLanguagePersistsChoice() {
        let manager = LanguageManager(userDefaults: defaults)
        manager.setLanguage(.khmer)

        let reloaded = LanguageManager(userDefaults: defaults)
        XCTAssertEqual(reloaded.currentLanguage, .khmer)
    }

    func testBundleReturnsStringsForSelectedLanguage() {
        let manager = LanguageManager(userDefaults: defaults)

        manager.setLanguage(.chinese)
        XCTAssertEqual(NSLocalizedString("sign_out", bundle: manager.bundle, comment: ""), "退出登录")

        manager.setLanguage(.english)
        XCTAssertEqual(NSLocalizedString("sign_out", bundle: manager.bundle, comment: ""), "Sign out")
    }

    func testEveryLanguageHasTheSettingsStrings() {
        let keys = ["settings", "language", "notifications", "our_story", "terms_and_conditions",
                    "sign_out", "sign_out_confirm_title", "version_format", "placeholder_notice"]
        let manager = LanguageManager(userDefaults: defaults)

        for language in AppLanguage.allCases {
            manager.setLanguage(language)
            for key in keys {
                let value = NSLocalizedString(key, bundle: manager.bundle, comment: "")
                XCTAssertNotEqual(value, key, "\(language.rawValue) is missing \(key)")
            }
        }
    }
}
