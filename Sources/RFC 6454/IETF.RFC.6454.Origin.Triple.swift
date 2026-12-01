public import RFC_3986

extension IETF.RFC.`6454`.Origin {

    /// A scheme/host/port triple (section 3.2), its port resolved to the scheme's default when
    /// none is given (section 4), so `https://a.example` and `https://a.example:443` are one triple.
    public struct Triple: Sendable, Hashable {

        public let scheme: IETF.RFC.`3986`.URI.Scheme

        public let host: IETF.RFC.`3986`.URI.Host

        /// The port; `nil` only when none was given and the scheme has no default port.
        public let port: IETF.RFC.`3986`.URI.Port?

        public init(
            scheme: IETF.RFC.`3986`.URI.Scheme,
            host: IETF.RFC.`3986`.URI.Host,
            port: IETF.RFC.`3986`.URI.Port? = nil
        ) {
            self.scheme = scheme
            self.host = host
            self.port = port ?? scheme.defaultPort.map { IETF.RFC.`3986`.URI.Port($0) }
        }
    }
}

extension IETF.RFC.`6454`.Origin.Triple {

    /// Reads a serialized triple (section 6.2): an RFC 3986 scheme, `://` and an authority with no
    /// user information, and nothing more: no path, query or fragment.
    public init?(serialized text: some StringProtocol) {
        guard let mark = text.firstRange(of: "://") else { return nil }
        let rest = text[mark.upperBound...]
        guard !rest.isEmpty, !rest.contains("/"), !rest.contains("?"), !rest.contains("#") else { return nil }
        let scheme: IETF.RFC.`3986`.URI.Scheme
        let authority: IETF.RFC.`3986`.URI.Authority
        do throws(IETF.RFC.`3986`.URI.Scheme.Error) {
            scheme = try IETF.RFC.`3986`.URI.Scheme(text[..<mark.lowerBound])
        } catch {
            return nil
        }
        do throws(IETF.RFC.`3986`.URI.Authority.Error) {
            authority = try IETF.RFC.`3986`.URI.Authority(rest)
        } catch {
            return nil
        }
        guard authority.userinfo == nil else { return nil }
        self.init(scheme: scheme, host: authority.host, port: authority.port)
    }
}
