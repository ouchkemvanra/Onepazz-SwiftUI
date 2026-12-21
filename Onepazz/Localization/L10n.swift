import Foundation

public enum L10n {
    public static var loading: String { NSLocalizedString("loading", bundle: LanguageManager.shared.bundle, comment: "Loading") }
    public static var error: String { NSLocalizedString("error", bundle: LanguageManager.shared.bundle, comment: "Error") }
    public static var tryAgain: String { NSLocalizedString("try_again", bundle: LanguageManager.shared.bundle, comment: "Try again") }
    public static var gymsTitle: String { NSLocalizedString("gyms_title", bundle: LanguageManager.shared.bundle, comment: "Gyms") }
    public static var noSubs: String { NSLocalizedString("no_subs", bundle: LanguageManager.shared.bundle, comment: "No subscriptions") }
    public static var nothing: String { NSLocalizedString("nothing", bundle: LanguageManager.shared.bundle, comment: "Nothing here") }
    public static var uploading: String { NSLocalizedString("uploading", bundle: LanguageManager.shared.bundle, comment: "Uploading…") }
    public static var downloading: String { NSLocalizedString("downloading", bundle: LanguageManager.shared.bundle, comment: "Downloading…") }
    public static var loginTitle: String { NSLocalizedString("login_title", bundle: LanguageManager.shared.bundle, comment: "Login") }
}
