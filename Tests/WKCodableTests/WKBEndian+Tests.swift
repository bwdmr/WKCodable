import Testing
@testable import WKCodable

@Suite("WKB Coding – Endianness Cross-Compatibility")
struct WKBEndiannessTests {
    
    let decoder = WKBDecoder()
    
    @Test func bigEndianEncodedDecodesCorrectly() throws {
        let encoder = WKBEncoder(byteOrder: .bigEndian)
        let value = Point(vector: [1, 2])
        let data = encoder.encode(value)
        let decoded: Point = try decoder.decode(from: data)
        #expect(value == decoded)
    }
    
    @Test func littleEndianEncodedDecodesCorrectly() throws {
        let encoder = WKBEncoder(byteOrder: .littleEndian)
        let value = Point(vector: [1, 2])
        let data = encoder.encode(value)
        let decoded: Point = try decoder.decode(from: data)
        #expect(value == decoded)
    }
    
    @Test func crossEndianRoundTrip() throws {
        let beEncoder = WKBEncoder(byteOrder: .bigEndian)
        let leEncoder = WKBEncoder(byteOrder: .littleEndian)
        let value = MultiPoint(points: [Point(vector: [1, 2]), Point(vector: [3, 4])])
        
        let beData = beEncoder.encode(value)
        let leData = leEncoder.encode(value)
        
        let fromBE: MultiPoint = try decoder.decode(from: beData)
        let fromLE: MultiPoint = try decoder.decode(from: leData)
        #expect(fromBE == fromLE)
    }
}
