public import IETF_RFC_3986
public import IETF_RFC_9110

extension IETF.RFC.`6454` {

    /// An origin (RFC 6454 section 3.2): a scheme/host/port triple, or a globally unique identifier.
    ///
    /// `==` compares what was read. Whether two origins are the same origin (section 5) is
    /// ``isSame(as:)``: a unique origin read from `null` has lost its identity, so it is the same
    /// origin as nothing, itself included.
    public enum Origin: Sendable, Hashable {

        /// A scheme/host/port triple.
        case triple(Triple)

        /// A globally unique identifier, serialized as `null` (section 6).
        case unique
    }
}

extension IETF.RFC.`6454`.Origin {

    /// Reads a serialized origin (section 6.2): `null`, or a scheme/host/port triple.
    public init?(serialized text: some StringProtocol) {
        if text == "null" {
            self = .unique
        } else if let triple = Triple(serialized: text) {
            self = .triple(triple)
        } else {
            return nil
        }
    }

    /// Reads the value of an `Origin` header field (section 7): `null`, or one serialized origin,
    /// with optional whitespace around it. A list of more than one origin is no single origin.
    public init?(field value: IETF.RFC.`9110`.Field.Value) {
        let text = value.utf8
        let isWhitespace: (UInt8) -> Bool = { $0 == 0x20 || $0 == 0x09 }
        guard let start = text.firstIndex(where: { !isWhitespace($0) }),
            let end = text.lastIndex(where: { !isWhitespace($0) })
        else { return nil }
        let trimmed = text[start...end]
        guard !trimmed.contains(where: isWhitespace) else { return nil }
        self.init(serialized: String(decoding: trimmed, as: UTF8.self))
    }

    /// Whether the two are the same origin (section 5): two triples with the same scheme, host
    /// and port. A unique origin read from `null` is the same origin as nothing.
    public func isSame(as other: Self) -> Bool {
        guard case .triple(let triple) = self, case .triple(let otherTriple) = other else { return false }
        return triple == otherTriple
    }

    /// Whether this origin is the origin of a request sent over `scheme` to `host` and `port`;
    /// a missing port is the scheme's default port.
    public func isSame(
        scheme: IETF.RFC.`3986`.URI.Scheme,
        host: IETF.RFC.`3986`.URI.Host,
        port: IETF.RFC.`3986`.URI.Port? = nil
    ) -> Bool {
        isSame(as: .triple(Triple(scheme: scheme, host: host, port: port)))
    }

    /// Whether a request's `Origin` field names the origin the request was sent to (section 5).
    ///
    /// A missing field, `null`, or a field that is no serialized origin is not the same origin.
    public static func isSame(
        field value: IETF.RFC.`9110`.Field.Value?,
        scheme: IETF.RFC.`3986`.URI.Scheme,
        host: IETF.RFC.`3986`.URI.Host,
        port: IETF.RFC.`3986`.URI.Port? = nil
    ) -> Bool {
        guard let value, let origin = Self(field: value) else { return false }
        return origin.isSame(scheme: scheme, host: host, port: port)
    }
}
