import XCTest
@testable import Onepazz

final class RepositoryTests: XCTestCase {
    func testGymsRepositoryReturnsMockInDebug() async {
        let repo = GymsRepository(api: APIManager())
        let gyms = try? await repo.fetchGyms()
        XCTAssertNotNil(gyms)
        XCTAssertFalse(gyms!.isEmpty)
    }

    func testAuthRepositoryCheckPhoneSucceedsInDebug() async {
        let repo = AuthRepository(api: APIManager())
        let result = await repo.checkPhone(phone: "12345678", countryCode: "855")
        guard case .success(let data) = result else {
            return XCTFail("Expected success, got \(result)")
        }
        XCTAssertEqual(data.phone, "85512345678")
    }

    func testAuthRepositoryRequestOTPSucceedsInDebug() async throws {
        let repo = AuthRepository(api: APIManager())
        let response = try await repo.requestOTP(phone: "12345678", countryCode: "855")
        XCTAssertTrue(response.success)
    }

    func testAuthRepositoryVerifyOTPReturnsUserInDebug() async throws {
        let repo = AuthRepository(api: APIManager())
        let response = try await repo.verifyOTP(phone: "12345678", countryCode: "855", otp: "123456")
        XCTAssertEqual(response.user.phone, "12345678")
        XCTAssertFalse(response.accessToken.isEmpty)
        XCTAssertFalse(response.refreshToken.isEmpty)
    }
}
