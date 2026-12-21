//
//  ActivityTimeFormatter.swift
//  Onepazz
//

import Foundation

/// Formats check-in dates, times and visit durations for the Activity screens
/// Follows Single Responsibility Principle - formatting only, no UI
/// Locale, time zone and string lookup are injected so the output is testable
struct ActivityTimeFormatter {
    var locale: Locale = LanguageManager.shared.currentLanguage.locale
    var timeZone: TimeZone = .current
    var localize: (String) -> String = { $0.localized }

    /// e.g. "Wednesday, January 28, 2026"
    func dateText(_ date: Date) -> String {
        format(date, template: "EEEEdMMMMyyyy")
    }

    /// e.g. "5:05 PM" (or "17:05", depending on the locale)
    func timeText(_ date: Date) -> String {
        format(date, template: "jmm")
    }

    /// e.g. "1h 27m", "45 min", "2h"; a placeholder when there is no check-out
    func durationText(from checkIn: Date, to checkOut: Date?) -> String {
        guard let checkOut, checkOut > checkIn else {
            return localize("activity_no_checkout")
        }

        let totalMinutes = Int(checkOut.timeIntervalSince(checkIn) / 60)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60

        switch (hours, minutes) {
        case (0, 0):
            return localize("duration_under_minute")
        case (0, _):
            return String(format: localize("duration_minutes"), locale: locale, minutes)
        case (_, 0):
            return String(format: localize("duration_hours"), locale: locale, hours)
        default:
            return String(format: localize("duration_hours_minutes"), locale: locale, hours, minutes)
        }
    }

    private func format(_ date: Date, template: String) -> String {
        let formatter = DateFormatter()
        formatter.locale = locale
        formatter.timeZone = timeZone
        formatter.setLocalizedDateFormatFromTemplate(template)
        return formatter.string(from: date)
    }
}
