import Testing
@testable import WKCodable

@Suite("Geometry Equality")
struct GeometryEqualityTests {
    
    @Test func differentTypesAreNotEqual() {
        let point = Point(vector: [1, 2])
        let lineString = LineString(points: [Point(vector: [1, 2])])
        #expect(!point.isEqual(to: lineString))
    }
    
    @Test func geometryCollectionOrderMatters() {
        let a = GeometryCollection(geometries: [Point(vector: [1, 2]), Point(vector: [3, 4])])
        let b = GeometryCollection(geometries: [Point(vector: [3, 4]), Point(vector: [1, 2])])
        #expect(a != b)
    }
    
    @Test func geometryCollectionDifferentSRID() {
        let a = GeometryCollection(geometries: [Point(vector: [1, 2])], srid: 4326)
        let b = GeometryCollection(geometries: [Point(vector: [1, 2])], srid: 3857)
        #expect(a != b)
    }
}
