import Foundation

public struct WKTEncoder: Sendable {
    public init() {}
}

extension WKTEncoder {
    
    // MARK: - Public
    public func encode(_ value: any Geometry) -> String {
        var state = EncoderState()
        state.encode(value, withSrid: true)
        return state.result
    }
}

private struct EncoderState {
    var result: String = ""
    
    private mutating func appendTypeCode(_ typeCode: String, srid: UInt?) {
        if let srid {
            append("SRID=\(srid);\(typeCode)")
        } else {
            append(typeCode)
        }
    }
    
    private mutating func append(_ value: String) {
        result += value
    }
    
    private func string(for value: Point) -> String {
        var coords = [String(value.x), String(value.y)]
        if let z = value.z { coords.append(String(z)) }
        if let m = value.m { coords.append(String(m)) }
        return coords.joined(separator: " ")
    }
    
    private func string(for value: LineString) -> String {
        "(" + value.points.map { string(for: $0) }.joined(separator: ", ") + ")"
    }
    
    private func string(for value: Polygon) -> String {
        "(" + value.lineStrings.map { string(for: $0) }.joined(separator: ", ") + ")"
    }
    
    mutating func encode(_ value: any Geometry, withSrid: Bool) {
        switch value {
        case let value as Point:
            encode(value, withSrid: withSrid)
        case let value as LineString:
            encode(value, withSrid: withSrid)
        case let value as Polygon:
            encode(value, withSrid: withSrid)
        case let value as MultiPoint:
            encode(value, withSrid: withSrid)
        case let value as MultiLineString:
            encode(value, withSrid: withSrid)
        case let value as MultiPolygon:
            encode(value, withSrid: withSrid)
        case let value as GeometryCollection:
            encode(value, withSrid: withSrid)
        default:
            assertionFailure("Unknown Geometry type: \(type(of: value))")
        }
    }
    
    private mutating func encode(_ value: Point, withSrid: Bool) {
        appendTypeCode(WKTTypeCode.point.rawValue, srid: withSrid ? value.srid : nil)
        append("(")
        append(string(for: value))
        append(")")
    }
    
    private mutating func encode(_ value: LineString, withSrid: Bool) {
        appendTypeCode(WKTTypeCode.lineString.rawValue, srid: withSrid ? value.srid : nil)
        if value.points.isEmpty {
            append(" EMPTY")
        } else {
            append(string(for: value))
        }
    }
    
    private mutating func encode(_ value: Polygon, withSrid: Bool) {
        appendTypeCode(WKTTypeCode.polygon.rawValue, srid: withSrid ? value.srid : nil)
        if value.exteriorRing.points.isEmpty {
            append(" EMPTY")
        } else {
            append("(")
            let components = value.lineStrings.map { string(for: $0) }
            append(components.joined(separator: ", "))
            append(")")
        }
    }
    
    private mutating func encode(_ value: MultiPoint, withSrid: Bool) {
        appendTypeCode(WKTTypeCode.multiPoint.rawValue, srid: withSrid ? value.srid : nil)
        if value.points.isEmpty {
            append(" EMPTY")
        } else {
            append("(")
            let components = value.points.map { "(" + string(for: $0) + ")" }
            append(components.joined(separator: ", "))
            append(")")
        }
    }
    
    private mutating func encode(_ value: MultiLineString, withSrid: Bool) {
        appendTypeCode(WKTTypeCode.multiLineString.rawValue, srid: withSrid ? value.srid : nil)
        if value.lineStrings.isEmpty {
            append(" EMPTY")
        } else {
            append("(")
            let components = value.lineStrings.map { string(for: $0) }
            append(components.joined(separator: ", "))
            append(")")
        }
    }
    
    private mutating func encode(_ value: MultiPolygon, withSrid: Bool) {
        appendTypeCode(WKTTypeCode.multiPolygon.rawValue, srid: withSrid ? value.srid : nil)
        if value.polygons.isEmpty {
            append(" EMPTY")
        } else {
            append("(")
            let components = value.polygons.map { string(for: $0) }
            append(components.joined(separator: ", "))
            append(")")
        }
    }
    
    private mutating func encode(_ value: GeometryCollection, withSrid: Bool) {
        appendTypeCode(WKTTypeCode.geometryCollection.rawValue, srid: withSrid ? value.srid : nil)
        if value.geometries.isEmpty {
            append(" EMPTY")
        } else {
            append("(")
            value.geometries.forEach { encode($0, withSrid: false) }
            append(")")
        }
    }
}
