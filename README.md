# ietf-rfc-6454

An independent implementation of IETF RFC 6454. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you need to read the Origin request header or check that a request comes from the origin it was sent to.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-6454", branch: "main")`
- `.product(name: "IETF RFC 6454", package: "ietf-rfc-6454")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 6454` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_6454

- `IETF.RFC.6454` (enum)
- `IETF.RFC.6454.Origin` (enum)
- `IETF.RFC.6454.Origin.Triple` (struct)
