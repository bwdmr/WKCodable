import Foundation

public struct WKBDecoder: Sendable {
    public init() {}
}

extension WKBDecoder {

    public enum Error: Swift.Error {
        case dataCorrupted
        case unexpectedType
    }

    // MARK: - Public

    public func decode<T>(from data: Data) throws -> T {
        var state = DecoderState(bytes: [UInt8](data))
        guard let result = try state.decode() as? T else {
            throw Error.unexpectedType
        }
        return result
    }
}

private struct DecoderState {
    var bytes: [UInt8]
    var offset: Int = 0
    var byteOrder: ByteOrder = .bigEndian
    var typeCode: UInt32 = 0
    var pointSize: UInt8 = 2

    // MARK: - Geometry Dispatch

    mutating func decode(srid: UInt32? = nil) throws -> any Geometry {
        var srid = srid

        guard let byteOrder = ByteOrder(rawValue: try decode(UInt8.self)) else {
            throw WKBDecoder.Error.dataCorrupted
        }
        self.byteOrder = byteOrder
        typeCode = try decode(UInt32.self)
        pointSize = 2

        if typeCode & 0x80000000 != 0 {
            pointSize += 1
        }
        if typeCode & 0x40000000 != 0 {
            pointSize += 1
        }
        if srid == nil {
            typeCode &= 0x0fffffff
            srid = try decode(UInt32.self)
        }

        let geometrySrid = srid.map { UInt($0) } ?? 0

        guard let code = WKBTypeCode(rawValue: typeCode) else {
            throw WKBDecoder.Error.dataCorrupted
        }

        switch code {
        case .point:              return try decodePoint(srid: geometrySrid)
        case .lineString:         return try decodeLineString(srid: geometrySrid)
        case .polygon:            return try decodePolygon(srid: geometrySrid)
        case .multiPoint:         return try decodeMultiPoint(srid: srid)
        case .multiLineString:    return try decodeMultiLineString(srid: srid)
        case .multiPolygon:       return try decodeMultiPolygon(srid: srid)
        case .geometryCollection: return try decodeGeometryCollection(srid: srid)
        }
    }

    // MARK: - Geometry Decoding

    private mutating func decodePoint(srid: UInt = 0) throws -> Point {
        var vector: [Double] = []
        for _ in 0..<pointSize {
            vector.append(try decode(Double.self))
        }
        return Point(vector: vector, srid: srid)
    }

    private mutating func decodeLineString(srid: UInt = 0) throws -> LineString {
        let count = try decode(UInt32.self)
        var points: [Point] = []
        for _ in 0..<count {
            points.append(try decodePoint())
        }
        return LineString(points: points, srid: srid)
    }

    private mutating func decodePolygon(srid: UInt = 0) throws -> Polygon {
        let count = try decode(UInt32.self)

        if count == 0 {
            return Polygon(exteriorRing: LineString(points: []), srid: srid)
        }

        let exteriorRing = try decodeLineString()
        var interiorRings: [LineString] = []
        for _ in 1..<count {
            interiorRings.append(try decodeLineString())
        }
        return Polygon(exteriorRing: exteriorRing, interiorRings: interiorRings, srid: srid)
    }

    private mutating func decodeMultiPoint(srid: UInt32?) throws -> MultiPoint {
        let count = try decode(UInt32.self)
        var points: [Point] = []
        for _ in 0..<count {
            guard let point = try decode(srid: srid) as? Point else {
                throw WKBDecoder.Error.dataCorrupted
            }
            points.append(point)
        }
        let geometrySrid = srid.map { UInt($0) } ?? 0
        return MultiPoint(points: points, srid: geometrySrid)
    }

    private mutating func decodeMultiLineString(srid: UInt32?) throws -> MultiLineString {
        let count = try decode(UInt32.self)
        var lineStrings: [LineString] = []
        for _ in 0..<count {
            guard let lineString = try decode(srid: srid) as? LineString else {
                throw WKBDecoder.Error.dataCorrupted
            }
            lineStrings.append(lineString)
        }
        let geometrySrid = srid.map { UInt($0) } ?? 0
        return MultiLineString(lineStrings: lineStrings, srid: geometrySrid)
    }

    private mutating func decodeMultiPolygon(srid: UInt32?) throws -> MultiPolygon {
        let count = try decode(UInt32.self)
        var polygons: [Polygon] = []
        for _ in 0..<count {
            guard let polygon = try decode(srid: srid) as? Polygon else {
                throw WKBDecoder.Error.dataCorrupted
            }
            polygons.append(polygon)
        }
        let geometrySrid = srid.map { UInt($0) } ?? 0
        return MultiPolygon(polygons: polygons, srid: geometrySrid)
    }

    private mutating func decodeGeometryCollection(srid: UInt32?) throws -> GeometryCollection {
        let count = try decode(UInt32.self)
        var geometries: [any Geometry] = []
        for _ in 0..<count {
            geometries.append(try decode(srid: srid))
        }
        let geometrySrid = srid.map { UInt($0) } ?? 0
        return GeometryCollection(geometries: geometries, srid: geometrySrid)
    }

    // MARK: - Primitive Decoding

    private mutating func decode(_ type: UInt8.Type) throws -> UInt8 {
        var value: UInt8 = 0
        try read(into: &value)
        return byteOrder == .bigEndian ? value.bigEndian : value.littleEndian
    }

    private mutating func decode(_ type: UInt32.Type) throws -> UInt32 {
        var value: UInt32 = 0
        try read(into: &value)
        return byteOrder == .bigEndian ? value.bigEndian : value.littleEndian
    }

    private mutating func decode(_ type: Double.Type) throws -> Double {
        var value = UInt64()
        try read(into: &value)
        return Double(bitPattern: byteOrder == .bigEndian ? value.bigEndian : value.littleEndian)
    }

    // MARK: - Binary Reading

    private mutating func read<T: BitwiseCopyable>(into: inout T) throws {
        let size = MemoryLayout<T>.size
        guard offset + size <= bytes.count else {
            throw WKBDecoder.Error.dataCorrupted
        }

        withUnsafeMutableBytes(of: &into) { dest in
            bytes.withUnsafeBytes { src in
                dest.copyMemory(from: UnsafeRawBufferPointer(
                    start: src.baseAddress! + offset,
                    count: size
                ))
            }
        }

        offset += size
    }
}
