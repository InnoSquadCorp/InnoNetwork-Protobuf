# Versions, products and migration

The recorded pair is adapter **7.0.0**, pre-publication candidate commit
`2fb7b6dfd207ace731a4328ad082c7be943d31ae`, and Core **7.0.0**, tag commit
`3b7418fdde13320318568f55f39c7c09133722ff`. The adapter manifest pins Core exactly,
including the compiler-host support contract. A broad Core 7.x declaration in
an application does not override that pin. If another dependency requires a
different Core version, inspect the graph and select a compatible released pair
under the user's dependency policy; do not replace dependencies with local paths.

Supported adapter line: `>=7.0.0 <7.1.0`, excluding prereleases. No adapter
7.0.0 tag existed when this record was written. A range does not invent
versions or validate future patches. For each new patch, verify the actual
tag/commit and inspect manifest/API/release-note changes, then test the consumer
with that patch. Preserve its version instead of copying the fixture pin.
Recheck 7.1+, prereleases and moving branches separately.

The candidate commit is not a release identity. A published 7.0.0 tag must be
checked with the release identity mode in the skill's validation helper, which
binds the real annotated tag and its commit. The support record and bundled
lock are refreshed to those identities after publication; until then they are
candidate inputs, not claims about a remote tag.

## Package and compiler surface

| Surface | 7.0.0 contract |
| --- | --- |
| Preferred product / Swift module | `InnoNetwork-Protobuf` / `InnoNetworkProtobuf` |
| Compatibility product | `InnoNetworkProtobuf`, same module and runtime |
| Core | Exactly 7.0.0; public `EncodedRequest` execution, `client.start(_:)` operations |
| SwiftProtobuf | 1.38.1+; fixture pins 1.38.1 |
| SwiftSyntax | 604.0.x; fixture pins 604.0.0 |
| Manifest / language | Swift tools 6.2, Swift 6 language mode |
| Declared platforms | iOS 16, macOS 14, tvOS 16, watchOS 9, visionOS 1 |

Adapter `Macros` is enabled by default. Core's JSON macro trait is independent;
enabling both supports a mixed consumer. `SwiftSyntax` and
`InnoNetworkMacroSupport` belong to compiler-host targets, not application runtime
imports/products. Apply the toolchain's normal macro trust process.

For intentional macro-free use, set `traits: []` on **both** Core and adapter
dependencies and use manual factories or `EncodedAPIDefinition`. Another
dependency enabling a trait can reactivate it. Disabling macros removes compiler
targets from the selected graph; it does not remove manifest resolution constraints.
Do not promise a smaller resolved dependency set without checking the graph.

## Migrate 6.1.1 code

Adapter 6.1.1 requires Core 6.1.1 exactly and adapter 7.0.0 requires Core 7.0.0
exactly, so change both requirements in one step. The adapter's own API is
unchanged; these call sites follow Core 7.0.

| 6.1.1 | 7.0.0 |
| --- | --- |
| `OperationNetworkClient(client: client).start(request)` | `client.start(request)` |
| `operation.value()` throws `NetworkFailure` | Throws `NetworkError`; `error.summary` is the payload-free value |
| `failure.kind == .cancelled` | `error.summary.category == .cancellation` |
| Response over the byte budget as `.underlying`, code `4003` | `.policyRejected(.responseBodyLimitExceeded(limitBytes:observedBytes:))` |
| Named-credential rejection as `.underlying`, domain `InnoNetwork.RequestSecurity` | `.authentication(.credential(.unsupportedExecution))` |

Core 7.0 changes more than this table; read Core's own
[7.0.0 migration guide](https://github.com/InnoSquadCorp/InnoNetwork/blob/7.0.0/docs/Migration-7.0.0.md)
for retry, configuration, download, WebSocket and cache changes.

## Migrate historical 3.x code

| Removed contract | Replacement since 6.1.1 |
| --- | --- |
| `ProtobufAPIDefinition` protocol | `@ProtobufAPIDefinition` macro, or Core `EncodedAPIDefinition` |
| `ProtobufNetworkClient`, `protobufRequest` | Core client `request` with encoded request/endpoint |
| `ProtobufEmptyResponse`, `HTTPEmptyResponseMessage`, `protobufEmptyCapable` | Generated `Google_Protobuf_Empty` or explicit Core `EmptyResponse`, according to wire semantics |
| `ProtobufCodingOptions` from an unpublished proposal | Directional `ProtobufCodecOptions(encoding:decoding:)` |
| `protobufNoContent` / `.noContent` from an unpublished proposal | `protobufEmptyResponse` / `.empty(statusCodes:)` |

Do not port historical SPI examples or use the macro name as a protocol
constraint. Preserve explicit auth, headers, limits, unknown-field behavior and
retry/cancellation ownership. For rollback, restore a known compatible lockfile
pair; never move release tags. Schema generation/gRPC are separate tools/tasks.

Candidate sources at the pre-publication commit: [manifest](https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/blob/2fb7b6dfd207ace731a4328ad082c7be943d31ae/Package.swift),
[API ledger](https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/blob/2fb7b6dfd207ace731a4328ad082c7be943d31ae/API_STABILITY.md),
[6.1.1 to 7.0.0 migration](https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/blob/2fb7b6dfd207ace731a4328ad082c7be943d31ae/docs/MIGRATION_7_0.md),
[3.x migration](https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/blob/2fb7b6dfd207ace731a4328ad082c7be943d31ae/docs/MIGRATION_6_0.md),
[manual consumer](https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/blob/2fb7b6dfd207ace731a4328ad082c7be943d31ae/Examples/ManualConsumerSmoke/Package.swift).
