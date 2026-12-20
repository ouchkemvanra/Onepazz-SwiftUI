import XCTest
@testable import Onepazz

final class NetworkingTests: XCTestCase {
    func testAPIManagerDecodesWrappedPayload() async throws {
        let session = URLSession.mockSession()
        let api = APIManager(session: session)

        let sample = """
        { "status":"success", "data": { "name":"Gym A", "city":"Phnom Penh", "isOpenNow": true, "id":"g1" } }
        """.data(using: .utf8)!

        MockURLProtocol.requestHandler = { request in
            let resp = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            return (resp, sample)
        }

        struct One: Decodable { let name: String; let city: String; let isOpenNow: Bool; let id: String }
        let result: One = try await api.send(GymsService.list, as: One.self)
        XCTAssertEqual(result.name, "Gym A")
    }

    func testJSONEncodableBodySendsRawPayload() async throws {
        let session = URLSession.mockSession()
        let api = APIManager(session: session)

        let expected = """
        { "code":200, "success":true, "message":"success", "data": { "phone":"85512345678" } }
        """.data(using: .utf8)!

        var capturedBody: Data?
        MockURLProtocol.requestHandler = { request in
            capturedBody = request.httpBody ?? request.httpBodyStream.map(Data.init(reading:))
            let resp = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: ["Content-Type":"application/json"])!
            return (resp, expected)
        }

        let response = try await api.send(
            AuthServiceTarget.checkPhone(parameter: CheckPhoneParam(phone: "85512345678")),
            as: BaseResponse<CheckPhoneData>.self
        )
        XCTAssertTrue(response.success)
        XCTAssertEqual(response.data?.phone, "85512345678")

        guard let body = capturedBody,
              let json = try? JSONSerialization.jsonObject(with: body) as? [String:Any] else {
            return XCTFail("Body not encoded as expected")
        }
        XCTAssertEqual(json["phone"] as? String, "85512345678")
        XCTAssertNil(json["base"])
    }

    func testRequestParametersBodyIncludesBaseParams() throws {
        struct ParamsTarget: TargetType {
            var baseURL: URL { URL(string: "https://example.com")! }
            var path: String { "/v1/test" }
            var httpMethod: HTTPMethod { .POST }
            var task: HTTPTask { .requestParameters(body: AnyEncodable(["key": "value"]), url: ["page": "1"]) }
            var headers: HTTPHeaders? { nil }
            var defaultHeaders: HTTPHeaders? { nil }
        }

        let request = try RequestBuilder.build(ParamsTarget(), token: nil)
        XCTAssertEqual(request.url?.query, "page=1")
        XCTAssertEqual(request.value(forHTTPHeaderField: "Content-Type"), "application/json")

        guard let body = request.httpBody,
              let json = try? JSONSerialization.jsonObject(with: body) as? [String:Any] else {
            return XCTFail("Body not encoded as expected")
        }
        XCTAssertNotNil(json["base"])
        XCTAssertEqual((json["payload"] as? [String:String])?["key"], "value")
    }
}
