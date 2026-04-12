
import Testing
@testable import WKCodable

@Suite("WKB/WKT Cross-Format Consistency")
struct CrossFormatTests {

    @Test func pointConsistentAcrossFormats() throws {
        let value = Point(vector: [1.5, 2.5], srid: 4326)

        let wkbData = WKBEncoder().encode(value)
        let wkbDecoded: Point = try WKBDecoder().decode(from: wkbData)

        let wktString = WKTEncoder().encode(value)
        let wktDecoded: Point = try WKTDecoder().decode(from: wktString)

        #expect(wkbDecoded == wktDecoded)
    }

    @Test func polygonConsistentAcrossFormats() throws {
        let ring = LineString(points: [
            Point(vector: [0, 0]), Point(vector: [1, 0]),
            Point(vector: [1, 1]), Point(vector: [0, 0]),
        ])
        let value = Polygon(exteriorRing: ring, srid: 4326)

        let wkbData = WKBEncoder().encode(value)
        let wkbDecoded: Polygon = try WKBDecoder().decode(from: wkbData)

        let wktString = WKTEncoder().encode(value)
        let wktDecoded: Polygon = try WKTDecoder().decode(from: wktString)

        #expect(wkbDecoded == wktDecoded)
    }
}
