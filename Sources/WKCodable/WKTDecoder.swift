import Foundation

public struct WKTDecoder: Sendable {
    public init() {}
}

extension WKTDecoder {

    public enum Error: Swift.Error {
        case dataCorrupted
        case unexpectedType
    }

    // MARK: - Public

    public func decode<T>(from value: String) throws -> T {
        var state = DecoderState(scanner: Scanner(string: value))
        state.scanner.charactersToBeSkipped = .whitespaces
        state.scanner.caseSensitive = false
        state.srid = try state.scanSRID()
        guard let result = try state.scanGeometry() as? T else {
            throw Error.unexpectedType
        }
        return result
    }
}

private struct DecoderState {
    var scanner: Scanner
    var srid: UInt = 0

    // MARK: - SRID

    mutating func scanSRID() throws -> UInt {
        guard scanner.scanString("SRID=") != nil else {
            throw WKTDecoder.Error.dataCorrupted
        }

        guard let srid = scanner.scanInt32() else {
            throw WKTDecoder.Error.dataCorrupted
        }

        guard scanner.scanString(";") != nil else {
            throw WKTDecoder.Error.dataCorrupted
        }

        return UInt(srid)
    }

    // MARK: - Geometry Dispatch

    mutating func scanGeometry() throws -> (any Geometry)? {
        guard let type = scanType() else {
            throw WKTDecoder.Error.dataCorrupted
        }

        let empty = scanEmpty()

        switch type {
        case .point:
            guard let point = scanPoint() else {
                throw WKTDecoder.Error.dataCorrupted
            }
            return Point(vector: point.vector, srid: srid)

        case .lineString:
            if empty {
                return LineString(srid: srid)
            }
            var points: [Point] = []
            while let point = scanPoint() {
                points.append(point)
            }
            return LineString(points: points, srid: srid)

        case .polygon:
            if empty {
                return Polygon(exteriorRing: LineString(points: []), srid: srid)
            }
            var lineStrings: [LineString] = []
            while let lineString = scanLineString() {
                lineStrings.append(lineString)
            }
            guard let exteriorRing = lineStrings.first else {
                throw WKTDecoder.Error.dataCorrupted
            }
            let interiorRings = Array(lineStrings.dropFirst())
            return Polygon(exteriorRing: exteriorRing, interiorRings: interiorRings, srid: srid)

        case .multiPoint:
            if empty {
                return MultiPoint(srid: srid)
            }
            var points: [Point] = []
            while scanner.scanString("(") != nil, let point = scanPoint() {
                points.append(point)
                if scanner.scanString(",") == nil {
                    break
                }
            }
            return MultiPoint(points: points, srid: srid)

        case .multiLineString:
            if empty {
                return MultiLineString(srid: srid)
            }
            var lineStrings: [LineString] = []
            while let lineString = scanLineString() {
                lineStrings.append(lineString)
            }
            return MultiLineString(lineStrings: lineStrings, srid: srid)

        case .multiPolygon:
            if empty {
                return MultiPolygon(srid: srid)
            }
            var polygons: [Polygon] = []
            while let polygon = scanPolygon() {
                polygons.append(polygon)
            }
            return MultiPolygon(polygons: polygons, srid: srid)

        case .geometryCollection:
            if empty {
                return GeometryCollection(srid: srid)
            }
            var geometries: [any Geometry] = []
            while let geometry = try scanGeometry() {
                geometries.append(geometry)
                if scanner.isAtEnd || scanner.scanString(")") != nil {
                    break
                }
            }
            return GeometryCollection(geometries: geometries, srid: srid)
        }
    }

    // MARK: - Scanning Helpers

    private mutating func scanType() -> WKTTypeCode? {
        let boundarySet = CharacterSet.whitespaces.union(CharacterSet(charactersIn: "("))

        guard let rawType = scanner.scanUpToCharacters(from: boundarySet) else {
            return nil
        }

        return WKTTypeCode(rawValue: rawType)
    }

    private mutating func scanEmpty() -> Bool {
        let savedIndex = scanner.currentIndex
        if scanner.scanString("EMPTY") != nil {
            return true
        }
        scanner.currentIndex = savedIndex
        if scanner.scanString("(") == nil {
            scanner.currentIndex = savedIndex
        }
        return false
    }

    private mutating func scanPoint() -> Point? {
        var vector: [Double] = []

        while scanner.scanString(")") == nil
                && scanner.scanString(",") == nil,
              let number = scanner.scanDouble() {
            vector.append(number)
        }

        if vector.count < 2 {
            return nil
        }

        return Point(vector: vector)
    }

    private mutating func scanLineString() -> LineString? {
        var points: [Point] = []

        _ = scanner.scanString("(")
        while let point = scanPoint() {
            points.append(point)
        }

        if points.isEmpty {
            return nil
        }

        return LineString(points: points)
    }

    private mutating func scanPolygon() -> Polygon? {
        var lineStrings: [LineString] = []

        _ = scanner.scanString("(")
        while let lineString = scanLineString() {
            lineStrings.append(lineString)
        }

        if lineStrings.isEmpty {
            return nil
        }

        guard let exteriorRing = lineStrings.first else {
            return nil
        }
        let interiorRings = Array(lineStrings.dropFirst())
        return Polygon(exteriorRing: exteriorRing, interiorRings: interiorRings)
    }
}
