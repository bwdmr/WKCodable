import Testing
@testable import WKCodable

@Suite("WKT Coding – Negative and Fractional Coordinates")
struct WKTEdgeCaseTests {

    let encoder = WKTEncoder()
    let decoder = WKTDecoder()

    @Test func negativeCoordinates() throws {
        let value = Point(vector: [-122.4194, 37.7749])
        let string = encoder.encode(value)
        let decoded: Point = try decoder.decode(from: string)
        #expect(value == decoded)
    }

    @Test func verySmallCoordinates() throws {
        let value = Point(vector: [0.000001, -0.000001])
        let string = encoder.encode(value)
        let decoded: Point = try decoder.decode(from: string)
        #expect(value == decoded)
    }

    @Test func veryLargeCoordinates() throws {
        let value = Point(vector: [1e15, -1e15])
        let string = encoder.encode(value)
        let decoded: Point = try decoder.decode(from: string)
        #expect(value == decoded)
    }
}
