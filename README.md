# WKCodable

Well-Known [Binary](http://edndoc.esri.com/arcsde/8.3/sql_interface/concepts/the_well_known_binary_representation.htm) & [Text](https://en.wikipedia.org/wiki/Well-known_text) Encoding/Decoding for Swift

## Requirements

- Swift 6.0+
- Platforms: Linux, macOS, iOS, tvOS, watchOS, visionOS

## Installation

### Swift Package Manager

```swift
.package(url: "https://github.com/bwdmr/WKCodable.git", from: "2.0.0")
```

## Usage

### Encoding

```swift
import WKCodable

let point = Point(vector: [1.0, 2.0], srid: 4326)

// Well-Known Binary
let encoder = WKBEncoder(byteOrder: .littleEndian)
let data: Data = encoder.encode(point)

// Well-Known Text
let wktEncoder = WKTEncoder()
let string: String = wktEncoder.encode(point)
// "SRID=4326;Point(1.0 2.0)"
```

### Decoding

```swift
// Well-Known Binary
let decoder = WKBDecoder()
let decoded: Point = try decoder.decode(from: data)

// Well-Known Text
let wktDecoder = WKTDecoder()
let decoded: Point = try wktDecoder.decode(from: "SRID=4326;Point(1.0 2.0)")
```

### Supported Geometry Types

- `Point` (2D, 3D, 4D)
- `LineString`
- `Polygon` (with interior rings)
- `MultiPoint`
- `MultiLineString`
- `MultiPolygon`
- `GeometryCollection`

All geometry types conform to `Sendable` and `Equatable`.

## Migration from 1.x

Version 2.0 targets Swift 6 language mode with full concurrency safety. Key changes:

- All encoder/decoder types are now structs, not classes. If you stored references and relied on shared mutation, update to treat them as values.
- The `Geometry` protocol now inherits from `Sendable`.
- Existential usage requires `any Geometry` (e.g. `[any Geometry]` instead of `[Geometry]`).
- SRID values are now correctly propagated through encode/decode round trips.
- Deprecated `Scanner` APIs have been replaced with modern equivalents.

## Contributing

Please create an issue with a description of your problem or open a pull request with a fix.

## License

MIT
