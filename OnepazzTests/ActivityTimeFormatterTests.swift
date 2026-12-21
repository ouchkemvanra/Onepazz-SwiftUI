import XCTest
@testable import Onepazz

final class ActivityTimeFormatterTests: XCTestCase {
    private let strings: [String: String] = [
        "activity_no_checkout": "Not recorded",
        "duration_under_minute": "< 1 min",
        "duration_minutes": "%d min",
        "duration_hours": "%dh",
        "duration_hours_minutes": "%dh %dm"
    ]

    private var sut: ActivityTimeFormatter!
    private let checkIn = Date(timeIntervalSince1970: 1_769_594_700) // 2026-01-28 10:05 UTC

    override func setUp() {
        super.setUp()
        let strings = self.strings
        sut = ActivityTimeFormatter(
            locale: Locale(identifier: "en_US"),
            timeZone: TimeZone(identifier: "UTC")!,
            localize: { strings[$0] ?? $0 }
        )
    }

    // MARK: - Duration

    func testDurationWithHoursAndMinutes() {
        let checkOut = checkIn.addingTimeInterval(87 * 60)
        XCTAssertEqual(sut.durationText(from: checkIn, to: checkOut), "1h 27m")
    }

    func testDurationWithMinutesOnly() {
        let checkOut = checkIn.addingTimeInterval(45 * 60)
        XCTAssertEqual(sut.durationText(from: checkIn, to: checkOut), "45 min")
    }

    func testDurationWithWholeHours() {
        let checkOut = checkIn.addingTimeInterval(2 * 3600)
        XCTAssertEqual(sut.durationText(from: checkIn, to: checkOut), "2h")
    }

    func testDurationIgnoresLeftoverSeconds() {
        let checkOut = checkIn.addingTimeInterval(59 * 60 + 59)
        XCTAssertEqual(sut.durationText(from: checkIn, to: checkOut), "59 min")
    }

    func testDurationUnderOneMinute() {
        let checkOut = checkIn.addingTimeInterval(30)
        XCTAssertEqual(sut.durationText(from: checkIn, to: checkOut), "< 1 min")
    }

    func testDurationWithoutCheckOut() {
        XCTAssertEqual(sut.durationText(from: checkIn, to: nil), "Not recorded")
    }

    func testDurationWithCheckOutBeforeCheckIn() {
        let checkOut = checkIn.addingTimeInterval(-60)
        XCTAssertEqual(sut.durationText(from: checkIn, to: checkOut), "Not recorded")
    }

    // MARK: - Date & Time

    func testTimeTextUsesInjectedTimeZone() {
        XCTAssertEqual(sut.timeText(checkIn), "10:05\u{202F}AM".replacingOccurrences(of: "\u{202F}", with: separator))
    }

    func testDateText() {
        XCTAssertEqual(sut.dateText(checkIn), "Wednesday, January 28, 2026")
    }

    // MARK: - Mocks

    func testMockListIsVaried() {
        let mocks = ActivityItem.mockList
        XCTAssertGreaterThanOrEqual(mocks.count, 4)
        XCTAssertEqual(Set(mocks.map(\.id)).count, mocks.count, "ids must be unique")
        XCTAssertGreaterThan(Set(mocks.map(\.displayName)).count, 1)
        XCTAssertTrue(mocks.contains { $0.checkOutDate == nil }, "include a visit without check-out")
    }

    /// The space before AM/PM differs between OS versions (U+202F vs a plain space)
    private var separator: String {
        let text = sut.timeText(checkIn)
        return text.contains("\u{202F}") ? "\u{202F}" : " "
    }
}
