import Testing
@testable import WKCodable

@Suite("WKB Coding – SRID Propagation")
struct WKBSRIDTests {
    
    let encoder = WKBEncoder()
    let decoder = WKBDecoder()
    
    @Test func pointPreservesSRID() throws {
        let value = Point(vector: [1, 2], srid: 4326)
        let data = encoder.encode(value)
        let decoded: Point = try decoder.decode(from: data)
        #expect(decoded.srid == 4326)
    }
    
    @Test func lineStringPreservesSRID() throws {
        let value = LineString(points: [Point(vector: [1, 2]), Point(vector: [3, 4])], srid: 4326)
        let data = encoder.encode(value)
        let decoded: LineString = try decoder.decode(from: data)
        #expect(decoded.srid == 4326)
    }
    
    @Test func polygonPreservesSRID() throws {
        let ring = LineString(points: [
            Point(vector: [0, 0]), Point(vector: [1, 0]),
            Point(vector: [1, 1]), Point(vector: [0, 0]),
        ])
        let value = Polygon(exteriorRing: ring, srid: 4326)
        let data = encoder.encode(value)
        let decoded: Polygon = try decoder.decode(from: data)
        #expect(decoded.srid == 4326)
    }
    
    @Test func multiPointPreservesSRID() throws {
        let value = MultiPoint(points: [Point(vector: [1, 2])], srid: 4326)
        let string = encoder.encode(value)
        let decoded: MultiPoint = try decoder.decode(from: string)
        #expect(decoded.srid == 4326)
    }
    
    @Test func geometryCollectionPreservesSRID() throws {
        let value = GeometryCollection(geometries: [Point(vector: [1, 2])], srid: 4326)
        let string = encoder.encode(value)
        let decoded: GeometryCollection = try decoder.decode(from: string)
        #expect(decoded.srid == 4326)
    }
}
