
import Testing
@testable import WKCodable

@Suite("Sendable Conformance")
struct SendableTests {

    @Test func typesAreSendable() {
        func assertSendable<T: Sendable>(_: T.Type) {}

        assertSendable(Point.self)
        assertSendable(LineString.self)
        assertSendable(Polygon.self)
        assertSendable(MultiPoint.self)
        assertSendable(MultiLineString.self)
        assertSendable(MultiPolygon.self)
        assertSendable(GeometryCollection.self)
        assertSendable(WKBEncoder.self)
        assertSendable(WKBDecoder.self)
        assertSendable(WKTEncoder.self)
        assertSendable(WKTDecoder.self)
        assertSendable(ByteOrder.self)
    }

    @Test func encoderDecoderUsableAcrossTasks() async throws {
        let encoder = WKBEncoder()
        let decoder = WKBDecoder()
        let value = Point(vector: [1, 2], srid: 4326)

        let decoded: Point = try await Task.detached {
            let data = encoder.encode(value)
            return try decoder.decode(from: data)
        }.value

        #expect(value == decoded)
    }
}
