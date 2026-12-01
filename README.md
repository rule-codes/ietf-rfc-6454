# ietf-rfc-6454

Use this package when you need to read the Origin request header or check that a request comes from the origin it was sent to. Start from `IETF.RFC.`6454`.Origin.isSame(field:scheme:host:port:)` for a request, from `IETF.RFC.`6454`.Origin(field:)` for the header's value, and name the header with `IETF.RFC.`9110`.Field.Name.origin`.

## Laws

- An origin is a scheme/host/port triple (`Origin.Triple`) or a globally unique identifier (`Origin.unique`), serialized as `null`.
- A serialized triple is an RFC 3986 scheme, `://` and an authority with no user information, and nothing more: no path, query or fragment.
- A triple's missing port is its scheme's default port, so `https://a.example` and `https://a.example:443` are one origin.
- The scheme and host are RFC 3986's, compared without case, so `HTTP://Example.COM` and `http://example.com` are one origin.
- An `Origin` field value is `null` or one serialized origin, with optional whitespace around it. A list of several origins is no single origin and reads as `nil`.
- `==` compares what was read. `isSame(as:)` is RFC 6454's same-origin test: a unique origin read from `null` has lost its identity, so it is the same origin as nothing, itself included.
- A request is same-origin only when its `Origin` field reads as a triple equal to the scheme, host and port the request was sent to. A missing field, `null`, or a field that is no serialized origin is not same-origin.
- `IETF.RFC.`9110`.Field.Name.origin` is the field name RFC 6454 registers, spelled `Origin`.
