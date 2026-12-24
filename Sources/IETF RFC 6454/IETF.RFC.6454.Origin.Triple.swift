public import IETF_RFC_3986
import Standard_Library_Extensions

extension IETF.RFC.`6454`.Origin {

    @frozen public struct Triple: Hashable {

        public let scheme: IETF.RFC.`3986`.URI.Scheme

        public let host: IETF.RFC.`3986`.URI.Host

        public let port: IETF.RFC.`3986`.URI.Port?

        public init(
            scheme: IETF.RFC.`3986`.URI.Scheme,
            host: IETF.RFC.`3986`.URI.Host,
            port: IETF.RFC.`3986`.URI.Port? = nil
        ) {
            self.scheme = scheme
            self.host = host
            self.port = port ?? scheme.defaultPort
        }
    }
}

extension IETF.RFC.`6454`.Origin.Triple {

    public init?(serialized text: some StringProtocol) {
        guard let mark = text.range(of: "://") else { return nil }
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
        guard authority.userinfo == nil, authority.host != .registeredName(""), authority.unheldPort == nil else { return nil }
        self.init(scheme: scheme, host: authority.host, port: authority.port)
    }
}
