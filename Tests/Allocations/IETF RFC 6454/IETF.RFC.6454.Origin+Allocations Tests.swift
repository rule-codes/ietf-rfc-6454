#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3986
    import IETF_RFC_6454
    import IETF_RFC_9110
    import Testing

    extension Allocations {
        @Test
        func `An origin triple from its parts`() throws {
            let host = try IETF.RFC.`3986`.URI.Host("a.example")
            Self.record("IETF.RFC.`6454`.Origin.Triple.init(scheme:host:port:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`6454`.Origin.Triple(scheme: .https, host: host, port: 443))
            }
        }

        @Test
        func `An origin compared with its parts`() throws {
            let host = try IETF.RFC.`3986`.URI.Host("a.example")
            let origin = try #require(IETF.RFC.`6454`.Origin(serialized: "https://a.example"))
            Self.record("IETF.RFC.`6454`.Origin.isSame(scheme:host:port:)", expected: 0) {
                Benchmark.consume(origin.isSame(scheme: .https, host: host, port: 443))
            }
        }

        @Test
        func `An origin from a field`() {
            let field = IETF.RFC.`9110`.Field.Value(unchecked: " https://a.example\t")
            Self.record("IETF.RFC.`6454`.Origin.init(field:)", expected: 12) {
                Benchmark.consume(IETF.RFC.`6454`.Origin(field: field))
            }
        }

        @Test
        func `A field compared with an origin's parts`() throws {
            let field = IETF.RFC.`9110`.Field.Value(unchecked: "https://a.example")
            let host = try IETF.RFC.`3986`.URI.Host("a.example")
            Self.record("IETF.RFC.`6454`.Origin.isSame(field:scheme:host:port:)", expected: 12) {
                Benchmark.consume(IETF.RFC.`6454`.Origin.isSame(field: field, scheme: .https, host: host))
            }
        }

        @Test
        func `An origin from its serialization`() {
            let text = "https://a.example:8443"
            Self.record("IETF.RFC.`6454`.Origin.Triple.init(serialized:)", expected: 11) {
                Benchmark.consume(IETF.RFC.`6454`.Origin.Triple(serialized: text))
            }
            Self.record("IETF.RFC.`6454`.Origin.init(serialized:)", expected: 11) {
                Benchmark.consume(IETF.RFC.`6454`.Origin(serialized: text))
            }
        }
    }
#endif
