import Testing
@testable import WKCodable

@Suite("WKT Coding – Error Handling")
struct WKTErrorTests {
    
    let decoder = WKTDecoder()
    
    @Test func missingSRIDThrows() throws {
        #expect(throws: WKTDecoder.Error.self) {
            let _: Point = try decoder.decode(from: "Point(1 2)")
        }
    }
    
    @Test func invalidGeometryTypeThrows() throws {
        #expect(throws: WKTDecoder.Error.self) {
            let _: Point = try decoder.decode(from: "SRID=0;Nonsense(1 2)")
        }
    }
    
    @Test func wrongTypeThrows() throws {
        #expect(throws: WKTDecoder.Error.self) {
            let _: Polygon = try decoder.decode(from: "SRID=0;Point(1.0 2.0)")
        }
    }
}
