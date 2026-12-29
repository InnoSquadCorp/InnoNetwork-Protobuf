# Roadmap

## 7.0.0 Release Boundary

Adapter 7.0.0 moves the exact Core pin to the published InnoNetwork 7.0.0 and
leaves the adapter's own public API unchanged. Core 7.0 starts operation handles
on the client, throws one error type, and reports response-limit and
named-credential failures in new `NetworkError` cases. See the
[6.1.1 to 7.0.0 migration](MIGRATION_7_0.md).

## 6.1.1 Release Boundary

The approved breaking redesign includes public core encoded requests, shared
operations/cancellation, explicit HTTP empty semantics, configurable binary codec,
standard media negotiation, resource budgets and hardened release validation.
It supersedes the earlier SPI-only compatibility reset and absorbs the former
encoding/decoding/media/generated-client candidates. Core 6.1.1 is published and is the exact dependency pin of adapter 6.1.1.

## Release qualification

Adapter [7.0.0](https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/releases/tag/7.0.0)
is the current release. The [7.0.0 qualification record](releases/7.0.0.md)
preserves its reviewed gates and evidence.

Adapter [6.1.1](https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/releases/tag/6.1.1)
is published. The [6.1.1 qualification record](releases/6.1.1.md) preserves
the reviewed gates and evidence; it is not a request to publish the same tag again.
Future releases must repeat the applicable exact-revision, consumer, platform
and release gates. Historical local-pair results do not certify later changes.

## Optional follow-ups

- Upstream-supported pre-allocation encoder cap if a concrete consumer needs one.
- Dedicated protobuf throughput/peak-memory performance baselines with realistic schemas.
- Application-specific exporters consuming core's payload-free codec measurements.

## Out of scope

gRPC, streaming RPC, schema registries, generator ownership and canonical
serialization are separate contracts, not implicit features of this HTTP adapter.
