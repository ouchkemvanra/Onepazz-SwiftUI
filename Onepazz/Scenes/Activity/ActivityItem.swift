//
//  ActivityItem.swift
//  Onepazz
//

import Foundation

/// A single gym check-in shown in the Activity tab
struct ActivityItem: Identifiable, Hashable {
    let id: String
    let gymName: String
    let branch: String
    let checkInDate: Date
    /// `nil` when no check-out was recorded
    let checkOutDate: Date?
    let address: String
    /// Asset catalog image name; `nil` (or a missing asset) shows a placeholder
    let imageName: String?

    /// "Gym (Branch)" title used in the monthly list
    var displayName: String { "\(gymName) (\(branch))" }
}

// MARK: - Mock Data

extension ActivityItem {
    /// Builds a date in Phnom Penh time, where all mock gyms are
    private static func mockDate(day: Int, hour: Int, minute: Int) -> Date {
        var components = DateComponents()
        components.year = 2026
        components.month = 1
        components.day = day
        components.hour = hour
        components.minute = minute
        components.timeZone = TimeZone(identifier: "Asia/Phnom_Penh")
        return Calendar(identifier: .gregorian).date(from: components) ?? Date()
    }

    static let mockList: [ActivityItem] = [
        ActivityItem(
            id: "chk-0128",
            gymName: "Elite Fitness",
            branch: "Toul Tom Poung",
            checkInDate: mockDate(day: 28, hour: 17, minute: 5),
            checkOutDate: mockDate(day: 28, hour: 18, minute: 32),
            address: "St. 450, Toul Tom Poung 1, Chamkarmon, Phnom Penh",
            imageName: "recent_visit"
        ),
        ActivityItem(
            id: "chk-0124",
            gymName: "Aqua Club",
            branch: "Chroy Changvar",
            checkInDate: mockDate(day: 24, hour: 7, minute: 15),
            checkOutDate: mockDate(day: 24, hour: 8, minute: 0),
            address: "National Road 6A, Chroy Changvar, Phnom Penh",
            imageName: nil
        ),
        ActivityItem(
            id: "chk-0119",
            gymName: "Pulse Gym",
            branch: "Sen Sok",
            checkInDate: mockDate(day: 19, hour: 19, minute: 40),
            checkOutDate: mockDate(day: 19, hour: 21, minute: 55),
            address: "St. 1986, Phnom Penh Thmey, Sen Sok, Phnom Penh",
            imageName: nil
        ),
        ActivityItem(
            id: "chk-0112",
            gymName: "Elite Fitness",
            branch: "BKK1",
            checkInDate: mockDate(day: 12, hour: 6, minute: 30),
            checkOutDate: nil,
            address: "St. 278, Boeng Keng Kang 1, Chamkarmon, Phnom Penh",
            imageName: nil
        ),
        ActivityItem(
            id: "chk-0105",
            gymName: "Smash Badminton Hall",
            branch: "Toul Kork",
            checkInDate: mockDate(day: 5, hour: 18, minute: 0),
            checkOutDate: mockDate(day: 5, hour: 18, minute: 50),
            address: "St. 315, Boeung Kak 1, Toul Kork, Phnom Penh",
            imageName: nil
        )
    ]
}
