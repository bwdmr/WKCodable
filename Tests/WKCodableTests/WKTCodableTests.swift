import Testing
@testable import WKCodable

@Suite("WKT Coding")
struct WKTCodableTests {
    
    let encoder = WKTEncoder()
    let decoder = WKTDecoder()
    
    @Test func point2D() throws {
        let value = Point(vector: [1, 2])
        let string = encoder.encode(value)
        let decoded: Point = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func point3D() throws {
        let value = Point(vector: [1, 2, 3])
        let string = encoder.encode(value)
        let decoded: Point = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func point4D() throws {
        let value = Point(vector: [1, 2, 3, 4])
        let string = encoder.encode(value)
        let decoded: Point = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func lineStringEmpty() throws {
        let value = LineString(points: [])
        let string = encoder.encode(value)
        let decoded: LineString = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func lineString2D() throws {
        let value = LineString(points: [Point(vector: [1, 2]), Point(vector: [2, 3])])
        let string = encoder.encode(value)
        let decoded: LineString = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func lineString3D() throws {
        let value = LineString(points: [Point(vector: [1, 2, 3]), Point(vector: [4, 5, 6])])
        let string = encoder.encode(value)
        let decoded: LineString = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func lineString4D() throws {
        let value = LineString(points: [Point(vector: [1, 2, 3, 4]), Point(vector: [5, 6, 7, 8])])
        let string = encoder.encode(value)
        let decoded: LineString = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func polygonEmpty() throws {
        let value = Polygon(exteriorRing: LineString(points: []))
        let string = encoder.encode(value)
        let decoded: Polygon = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func polygon() throws {
        let lineString = LineString(points: [
            Point(vector: [1, 2]),
            Point(vector: [3, 4]),
            Point(vector: [6, 5]),
            Point(vector: [1, 2]),
        ])
        let value = Polygon(exteriorRing: lineString)
        let string = encoder.encode(value)
        let decoded: Polygon = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func multiPointEmpty() throws {
        let value = MultiPoint(points: [])
        let string = encoder.encode(value)
        let decoded: MultiPoint = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func multiPoint() throws {
        let value = MultiPoint(points: [Point(vector: [1, 2]), Point(vector: [2, 3])])
        let string = encoder.encode(value)
        let decoded: MultiPoint = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func multiLineStringEmpty() throws {
        let value = MultiLineString(lineStrings: [])
        let string = encoder.encode(value)
        let decoded: MultiLineString = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func multiLineString() throws {
        let value = MultiLineString(lineStrings: [
            LineString(points: [Point(vector: [1, 2]), Point(vector: [2, 3])]),
            LineString(points: [Point(vector: [4, 5]), Point(vector: [6, 7])]),
        ])
        let string = encoder.encode(value)
        let decoded: MultiLineString = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func multiPolygonEmpty() throws {
        let value = MultiPolygon(polygons: [])
        let string = encoder.encode(value)
        let decoded: MultiPolygon = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func multiPolygon() throws {
        let lineString = LineString(points: [
            Point(vector: [1, 2]),
            Point(vector: [3, 4]),
            Point(vector: [6, 5]),
            Point(vector: [1, 2]),
        ])
        let value = MultiPolygon(polygons: [
            Polygon(exteriorRing: lineString),
            Polygon(exteriorRing: lineString),
        ])
        let string = encoder.encode(value)
        let decoded: MultiPolygon = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func geometryCollectionEmpty() throws {
        let value = GeometryCollection(geometries: [])
        let string = encoder.encode(value)
        let decoded: GeometryCollection = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func geometryCollection() throws {
        let value = GeometryCollection(geometries: [Point(vector: [1, 2])])
        let string = encoder.encode(value)
        let decoded: GeometryCollection = try decoder.decode(from: string)
        #expect(value == decoded)
    }
    
    @Test func geometryCollectionLineString() throws {
        let value = GeometryCollection(geometries: [
            LineString(points: [Point(vector: [1, 2]), Point(vector: [2, 3])]),
        ])
        let string = encoder.encode(value)
        let decoded: GeometryCollection = try decoder.decode(from: string)
        #expect(value == decoded)
    }
}
