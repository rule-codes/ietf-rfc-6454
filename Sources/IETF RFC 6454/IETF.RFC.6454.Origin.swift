public import IETF_RFC_3986
public import IETF_RFC_9110

extension IETF.RFC.`6454` {

    @frozen public enum Origin: Hashable {

        case triple(Triple)

        case unique
    }
}

extension IETF.RFC.`6454`.Origin {

    public init?(serialized text: some StringProtocol) {
        if text == "null" {
            self = .unique
        } else if let triple = Triple(serialized: text) {
            self = .triple(triple)
        } else {
            return nil
        }
    }

    public init?(field value: IETF.RFC.`9110`.Field.Value) {
        guard value.isText else { return nil }
        let isWhitespace: (UInt8) -> Bool = { $0 == 0x20 || $0 == 0x09 }
        let text = value.text.utf8.drop(while: isWhitespace)
        guard text.drop(while: { !isWhitespace($0) }).allSatisfy(isWhitespace) else { return nil }
        self.init(serialized: String(decoding: text.prefix { !isWhitespace($0) }, as: UTF8.self))
    }

    public func isSame(as other: Self) -> Bool {
        guard case .triple(let triple) = self, case .triple(let otherTriple) = other else { return false }
        return triple == otherTriple
    }

    public func isSame(
        scheme: IETF.RFC.`3986`.URI.Scheme,
        host: IETF.RFC.`3986`.URI.Host,
        port: IETF.RFC.`3986`.URI.Port? = nil
    ) -> Bool {
        isSame(as: .triple(Triple(scheme: scheme, host: host, port: port)))
    }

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
