import Foundation
import Testing
@testable import WKCodable

@Suite("WKB Coding – Error Handling")
struct WKBErrorTests {
    
    let decoder = WKBDecoder()
    
    @Test func emptyDataThrows() throws {
        #expect(throws: WKBDecoder.Error.self) {
            let _: Point = try decoder.decode(from: Data())
        }
    }
    
    @Test func truncatedDataThrows() throws {
        let encoder = WKBEncoder()
        let data = encoder.encode(Point(vector: [1, 2]))
        let truncated = data.prefix(5)
        #expect(throws: WKBDecoder.Error.self) {
            let _: Point = try decoder.decode(from: Data(truncated))
        }
    }
    
    @Test func wrongTypeThrows() throws {
        let encoder = WKBEncoder()
        let data = encoder.encode(Point(vector: [1, 2]))
        #expect(throws: WKBDecoder.Error.self) {
            let _: LineString = try decoder.decode(from: data)
        }
    }
}
