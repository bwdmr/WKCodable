
import Testing
@testable import WKCodable

@Suite("GeometryCollection – Heterogeneous Contents")
struct GeometryCollectionMixedTests {

    let wkbEncoder = WKBEncoder()
    let wkbDecoder = WKBDecoder()
    let wktEncoder = WKTEncoder()
    let wktDecoder = WKTDecoder()

    @Test func wkbMixedGeometryTypes() throws {
        let value = GeometryCollection(geometries: [
            Point(vector: [1, 2]),
            LineString(points: [Point(vector: [3, 4]), Point(vector: [5, 6])]),
            MultiPoint(points: [Point(vector: [7, 8])]),
        ])
        let data = wkbEncoder.encode(value)
        let decoded: GeometryCollection = try wkbDecoder.decode(from: data)
        #expect(value == decoded)
        #expect(decoded.geometries.count == 3)
    }

    @Test func wktMixedGeometryTypes() throws {
        let value = GeometryCollection(geometries: [
            Point(vector: [1, 2]),
            LineString(points: [Point(vector: [3, 4]), Point(vector: [5, 6])]),
        ])
        let string = wktEncoder.encode(value)
        let decoded: GeometryCollection = try wktDecoder.decode(from: string)
        #expect(value == decoded)
        #expect(decoded.geometries.count == 2)
    }

    @Test func nestedGeometryCollection() throws {
        let inner = GeometryCollection(geometries: [Point(vector: [1, 2])])
        let outer = GeometryCollection(geometries: [inner, Point(vector: [3, 4])])
        let data = wkbEncoder.encode(outer)
        let decoded: GeometryCollection = try wkbDecoder.decode(from: data)
        #expect(decoded.geometries.count == 2)
    }
}
