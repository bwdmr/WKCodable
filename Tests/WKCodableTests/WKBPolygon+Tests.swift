import Testing
@testable import WKCodable

@Suite("WKB Coding – Polygon with Interior Rings")
struct WKBPolygonInteriorRingTests {
    
    let encoder = WKBEncoder()
    let decoder = WKBDecoder()
    
    @Test func polygonWithHole() throws {
        let exterior = LineString(points: [
            Point(vector: [0, 0]), Point(vector: [10, 0]),
            Point(vector: [10, 10]), Point(vector: [0, 0]),
        ])
        let hole = LineString(points: [
            Point(vector: [2, 2]), Point(vector: [4, 2]),
            Point(vector: [4, 4]), Point(vector: [2, 2]),
        ])
        let value = Polygon(exteriorRing: exterior, interiorRings: [hole])
        let data = encoder.encode(value)
        let decoded: Polygon = try decoder.decode(from: data)
        #expect(value == decoded)
        #expect(decoded.interiorRings.count == 1)
    }
    
    @Test func polygonWithMultipleHoles() throws {
        let exterior = LineString(points: [
            Point(vector: [0, 0]), Point(vector: [20, 0]),
            Point(vector: [20, 20]), Point(vector: [0, 0]),
        ])
        let hole1 = LineString(points: [
            Point(vector: [1, 1]), Point(vector: [3, 1]),
            Point(vector: [3, 3]), Point(vector: [1, 1]),
        ])
        let hole2 = LineString(points: [
            Point(vector: [5, 5]), Point(vector: [7, 5]),
            Point(vector: [7, 7]), Point(vector: [5, 5]),
        ])
        let value = Polygon(exteriorRing: exterior, interiorRings: [hole1, hole2])
        let data = encoder.encode(value)
        let decoded: Polygon = try decoder.decode(from: data)
        #expect(value == decoded)
        #expect(decoded.interiorRings.count == 2)
    }
}
