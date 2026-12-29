# 6.1.1 to 7.0.0 migration

This page covers the move from the published
[6.1.1](https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/releases/tag/6.1.1)
pair to adapter
[7.0.0](https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/releases/tag/7.0.0)
with Core 7.0.0.

Adapter 7.0.0 pins InnoNetwork to exactly 7.0.0, and adapter 6.1.1 keeps
requiring InnoNetwork 6.1.1 exactly. No adapter version accepts both Core
lines, so the two packages move together.

The adapter's own public API is unchanged. Every `ProtobufCodecOptions` value,
`EncodedRequest.protobuf` factory and `@ProtobufAPIDefinition` declaration that
compiled against 6.1.1 compiles unchanged. What changes is the Core contract
the adapter executes on: two Core names are removed, and two failures arrive in
new `NetworkError` cases.

This page lists only the changes that this repository's tests and examples
exercise through the adapter. Core's
[7.0.0 migration guide](https://github.com/InnoSquadCorp/InnoNetwork/blob/7.0.0/docs/Migration-7.0.0.md)
is the complete list. It also covers retry classification, configuration
presets, streaming, download, WebSocket and cache changes, which this adapter
does not test.

## Dependencies

```swift
.package(url: "https://github.com/InnoSquadCorp/InnoNetwork.git", exact: "7.0.0"),
.package(url: "https://github.com/InnoSquadCorp/InnoNetwork-Protobuf.git", from: "7.0.0"),
```

Change both requirements in the same commit and regenerate `Package.resolved`.
A Core requirement that still allows only 6.1.x cannot resolve with adapter
7.0.0. SwiftProtobuf 1.38.1+ and SwiftSyntax 604.0.x are unchanged.

## Source changes

| 6.1.1 | 7.0.0 |
| --- | --- |
| `OperationNetworkClient(client: client).start(request)` | `client.start(request)` |
| `operation.value()` throws `NetworkFailure` | `operation.value()` throws `NetworkError`; `error.summary` is the payload-free value |
| `failure.kind == .cancelled` | `error.summary.category == .cancellation` |
| A response over the byte budget is `.underlying` with code `4003` | `.policyRejected(.responseBodyLimitExceeded(limitBytes:observedBytes:))` |
| A named-credential rejection is `.underlying` with domain `InnoNetwork.RequestSecurity` | `.authentication(.credential(.unsupportedExecution))` |

Core keeps `OperationNetworkClient` and `NetworkFailure` as `unavailable`
declarations, so 6.1.1 call sites fail to compile with a message that names the
replacement.

### Operation handles start on the client

`OperationNetworkClient` is removed. Call `start` on the client that already
executes the request. It accepts a protobuf `EncodedRequest` and a
`@ProtobufAPIDefinition` endpoint, with the same optional `deadline:`.

```swift
// 6.1.1
let operation = OperationNetworkClient(client: client).start(Echo(body: body))

// 7.0.0
let operation = client.start(Echo(body: body))
let reply = try await operation.value()
```

### One error type

`operation.value()` throws the same `NetworkError` as `client.request(_:)`.
`NetworkFailure` is removed; read the payload-free `NetworkErrorSummary` from
`error.summary`.

```swift
// 6.1.1
do { _ = try await operation.value() }
catch { if error.kind == .cancelled { return } }      // error: NetworkFailure

// 7.0.0
do { _ = try await operation.value() }
catch { if error.summary.category == .cancellation { return } }   // error: NetworkError
```

An operation whose `deadline:` has already expired fails before encoding and
transport with `summary.category == .timeout` and
`summary.deadlineStage == .requestPreparation`.

### A response over the byte budget is a policy rejection

Core 6.1.1 reported a response larger than the collection limit as
`.underlying` with `NetworkErrorCode.responseBodyLimitExceeded` (`4003`). Core
7.0.0 reports `.policyRejected(.responseBodyLimitExceeded(limitBytes:observedBytes:))`.

```swift
// 6.1.1
catch NetworkError.underlying(let failure, _)
where failure.code == NetworkErrorCode.responseBodyLimitExceeded.rawValue {
    showTooLarge()
}

// 7.0.0
catch NetworkError.policyRejected(.responseBodyLimitExceeded(let limit, let observed)) {
    showTooLarge(limit: limit, observed: observed)
}
```

This is the failure a request receives through the client in each of these
cases:

- `ProtobufDecodingOptions.maximumEncodedResponseBytes` is smaller than the
  response. The option still tightens Core's collection cap.
- A cached response is larger than the limit of the request that hits it.
- A response interceptor or a decoding interceptor expands the body past the
  limit.

Two neighbouring failures keep their 6.1.1 shape:

- A request over `maximumEncodedRequestBytes` is still
  `.configuration(reason: .invalidPayload(.requestBodyLimit))`.
- A decoder used on its own, `AnyResponseDecoder.protobuf(options:)` without a
  client, still reports its budget as `.decoding(stage: .responseBody, ...)`
  with `EncodedPayloadFailure.responseBodyLimit`.

### A named-credential request is an authentication failure

Encoded execution still does not support named credentials. An encoded
endpoint that declares `RequestSecurity` is rejected before the protobuf
factory, the credential provider and the transport run, through
`client.request(_:)` and through `client.start(_:)`.

Core 6.1.1 reported that rejection as `.underlying` with domain
`InnoNetwork.RequestSecurity`, and its summary kind was `.configuration`. Core
7.0.0 reports `.authentication(.credential(.unsupportedExecution))`. Its
summary has category `.authentication`, recovery `.doNotRetry` and code
`NetworkErrorCode.requestCredentialFailed`.

```swift
// 7.0.0
catch NetworkError.authentication(.credential(let failure)) {
    assert(failure == .unsupportedExecution)
}
```

## What stays the same

- Product names, the `InnoNetworkProtobuf` module, the `Macros` trait default
  and the platform floors.
- Media negotiation, empty-response rules, depth and unknown-field handling,
  and encoding once per invocation with retries reusing the bytes.
- Decode and media failures as `.decoding(stage: .responseBody, ...)` with
  `ProtobufDecodingFailure` codes.

## Rollback

Revert the whole upgrade, not only the lockfile:

1. In `Package.swift`, change both requirements back: InnoNetwork to
   `exact: "6.1.1"` and InnoNetwork-Protobuf to `from: "6.1.1"`. A lockfile
   that pins 6.1.1 does not satisfy requirements that still name 7.0.0.
2. Restore the call sites and `catch` patterns changed under
   [Source changes](#source-changes) to their 6.1.1 form. Core 6.1.1 has no
   `client.start(_:)`, and its `NetworkError` has neither `.policyRejected` nor
   `.authentication`, so the 7.0.0 forms do not compile against it.
3. Resolve again and confirm that `Package.resolved` pins both the adapter and
   Core at 6.1.1.

Do not move or reuse a release tag.

## Where each item is exercised

| Item | Test or example |
| --- | --- |
| `client.start(_:)` with requests and macro endpoints | `ProtobufCodecTests`, `ProtobufMacroTests`, `ProtobufMacroParityTests`, `Examples/ConsumerSmoke` |
| `value()` throws `NetworkError`; cancellation category | `ProtobufMacroParityTests`; `Examples/ValidationApp` cancels a Core JSON request in flight |
| Expired operation deadline | Skill consumer fixture, `expiredOperationAndShutdownRejectBeforeTransport` |
| Response budget through the client | `ProtobufLimitAndReuseTests` (`clientResponseBudgetAtExactSerializedSize`) |
| Cache hit and interceptor-expanded bodies | `ProtobufCoreBoundaryTests` (`cachedResponseLimit`, `transformedResponseLimit`) |
| Standalone decoder budget, request budget | `ProtobufLimitAndReuseTests` |
| Named-credential rejection, both routes | `ProtobufRequestSecurityBoundaryTests` |
