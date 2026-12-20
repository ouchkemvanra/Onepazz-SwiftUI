//
//  LanguageManager.swift
//  Onepazz
//

import Foundation
import Combine

/// Languages the app ships translations for
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case khmer = "km"
    case chinese = "zh-Hans"

    var id: String { rawValue }

    /// Name shown in the language's own script so users can always find it
    var nativeName: String {
        switch self {
        case .english: return "English"
        case .khmer: return "ភាសាខ្មែរ"
        case .chinese: return "简体中文"
        }
    }

    var locale: Locale { Locale(identifier: rawValue) }
}

/// Abstraction over the in-app language choice
/// Follows Dependency Inversion Principle - views and tests depend on this protocol
protocol LanguageManaging: AnyObject {
    var currentLanguage: AppLanguage { get }
    func setLanguage(_ language: AppLanguage)
}

/// Stores the in-app language and provides the bundle used for string lookups
/// Follows Single Responsibility Principle - manages language selection only
final class LanguageManager: ObservableObject, LanguageManaging {
    static let shared = LanguageManager()

    @Published private(set) var currentLanguage: AppLanguage
    private(set) var bundle: Bundle

    private let userDefaults: UserDefaults
    private static let languageKey = "app.language"

    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        let saved = userDefaults.string(forKey: Self.languageKey).flatMap(AppLanguage.init(rawValue:))
        let language = saved ?? Self.preferredSystemLanguage()
        self.currentLanguage = language
        self.bundle = Self.bundle(for: language)
    }

    func setLanguage(_ language: AppLanguage) {
        guard language != currentLanguage else { return }
        bundle = Self.bundle(for: language)
        userDefaults.set(language.rawValue, forKey: Self.languageKey)
        currentLanguage = language
    }

    // MARK: - Private Methods

    private static func bundle(for language: AppLanguage) -> Bundle {
        guard let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj"),
              let bundle = Bundle(path: path) else {
            return .main
        }
        return bundle
    }

    private static func preferredSystemLanguage() -> AppLanguage {
        let preferred = Bundle.main.preferredLocalizations.first ?? AppLanguage.english.rawValue
        return AppLanguage(rawValue: preferred) ?? .english
    }
}
