import Byte
import IETF_RFC_3986
import IETF_RFC_6454
import IETF_RFC_9110
import Testing

@Suite
struct `Origin Tests` {
    @Test
    func `a serialized origin reads its scheme, host and port, scheme and host in lower case`() throws {
        let origin = try #require(IETF.RFC.`6454`.Origin.Triple(serialized: "HTTP://Example.COM:8080"))
        #expect(origin.scheme == .http)
        #expect(origin.host == .registeredName("example.com"))
        #expect(origin.port == 8080)
    }

    @Test
    func `a missing port is the scheme's default port`() throws {
        #expect(try #require(IETF.RFC.`6454`.Origin.Triple(serialized: "https://a.example")).port == 443)
        #expect(try #require(IETF.RFC.`6454`.Origin.Triple(serialized: "http://a.example")).port == 80)
        let implicit = IETF.RFC.`6454`.Origin(serialized: "https://a.example")
        #expect(implicit == IETF.RFC.`6454`.Origin(serialized: "https://a.example:443"))
        #expect(implicit != IETF.RFC.`6454`.Origin(serialized: "https://a.example:8443"))
    }

    @Test(arguments: [
        "rule.law", "https://rule.law/path", "https://rule.law/", "https://rule.law?q", "https://rule.law#f",
        "https://", "https://rule.law:99999", "://rule.law", "https://user@rule.law", "Null", "",
        "https:rule.law", "https:/rule.law", "ht/tps://rule.law", "https:x://rule.law",
        "https://[::1", "https://rule.law:port",
    ])
    func `text that serializes no origin is refused`(text: String) {
        #expect(IETF.RFC.`6454`.Origin(serialized: text) == nil)
    }

    @Test
    func `null reads as a unique origin`() {
        #expect(IETF.RFC.`6454`.Origin(serialized: "null") == .unique)
        #expect(IETF.RFC.`6454`.Origin.Triple(serialized: "null") == nil)
    }

    @Test
    func `an Origin field reads null, one origin and whitespace around it`() {
        #expect(IETF.RFC.`6454`.Origin(field: IETF.RFC.`9110`.Field.Value(unchecked: "null")) == .unique)
        let spaced = IETF.RFC.`9110`.Field.Value(unchecked: " \thttps://a.example\t ")
        #expect(IETF.RFC.`6454`.Origin(field: spaced) == IETF.RFC.`6454`.Origin(serialized: "https://a.example:443"))
    }

    @Test(arguments: ["", "  ", "https://a.example/path", "https://a.example https://b.example", "null null", "https://a.example\tx"])
    func `an Origin field that is no single origin is refused`(text: String) {
        #expect(IETF.RFC.`6454`.Origin(field: IETF.RFC.`9110`.Field.Value(unchecked: text)) == nil)
    }

    @Test
    func `an Origin field that is not UTF-8 is refused`() {
        let octets = Array("https://a.example".utf8) + [0xFF]
        let field = IETF.RFC.`9110`.Field.Value(received: octets.map(Byte.init(bitPattern:)))
        #expect(IETF.RFC.`6454`.Origin(field: field) == nil)
    }

    @Test
    func `same origin compares scheme, host and port, default ports resolved and host without case`() throws {
        let field = IETF.RFC.`9110`.Field.Value(unchecked: "https://A.Example")
        let host = try IETF.RFC.`3986`.URI.Host("a.example")
        let upper = try IETF.RFC.`3986`.URI.Host("A.EXAMPLE")
        let other = try IETF.RFC.`3986`.URI.Host("b.example")
        #expect(IETF.RFC.`6454`.Origin.isSame(field: field, scheme: .https, host: host))
        #expect(IETF.RFC.`6454`.Origin.isSame(field: field, scheme: .https, host: host, port: 443))
        #expect(IETF.RFC.`6454`.Origin.isSame(field: field, scheme: .https, host: upper))
        #expect(!IETF.RFC.`6454`.Origin.isSame(field: field, scheme: .https, host: host, port: 8443))
        #expect(!IETF.RFC.`6454`.Origin.isSame(field: field, scheme: .http, host: host))
        #expect(!IETF.RFC.`6454`.Origin.isSame(field: field, scheme: .https, host: other))
    }

    @Test
    func `a missing field, null, or a field with a path is not the same origin`() throws {
        let host = try IETF.RFC.`3986`.URI.Host("a.example")
        #expect(!IETF.RFC.`6454`.Origin.isSame(field: nil, scheme: .https, host: host))
        let null = IETF.RFC.`9110`.Field.Value(unchecked: "null")
        let path = IETF.RFC.`9110`.Field.Value(unchecked: "https://a.example/form")
        #expect(!IETF.RFC.`6454`.Origin.isSame(field: null, scheme: .https, host: host))
        #expect(!IETF.RFC.`6454`.Origin.isSame(field: path, scheme: .https, host: host))
    }

    @Test
    func `a unique origin is the same origin as nothing, itself included`() throws {
        let triple = try #require(IETF.RFC.`6454`.Origin(serialized: "https://a.example"))
        #expect(!IETF.RFC.`6454`.Origin.unique.isSame(as: .unique))
        #expect(!IETF.RFC.`6454`.Origin.unique.isSame(as: triple))
        #expect(!triple.isSame(as: .unique))
        #expect(triple.isSame(as: triple))
    }

    @Test
    func `the Origin field name is spelled as registered`() {
        #expect(IETF.RFC.`9110`.Field.Name.origin.rawValue == "Origin")
    }
}

extension `Origin Tests` {
    @Test(arguments: ["https://:80", "https://rule.law:65536"])
    func `an empty host and a port that Port cannot hold serialize no origin`(text: String) {
        #expect(IETF.RFC.`6454`.Origin.Triple(serialized: text) == nil)
    }
}
