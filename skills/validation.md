# Current release validation

The skill targets adapter 7.0.x. Adapter 7.0.0 is an unpublished release
candidate, so the support record names candidate commit
`2fb7b6dfd207ace731a4328ad082c7be943d31ae` with `baseline_kind`
`pre_publication_candidate_commit` and no tag object, and the fixture lock
carries the same commit. The validation helper has produced no evidence for
7.0.0. The 6.1.1 evidence at the end of this page is historical and unchanged.

For the published annotated tag, pass the reviewed commit and tag object:

```bash
python3 skills/innonetwork-protobuf/scripts/validate_consumer.py \
  --release-tag 7.0.0 --expected-adapter-revision "$REVIEWED_ADAPTER_SHA" \
  --expected-tag-object "$REVIEWED_ANNOTATED_TAG_OBJECT" \
  --scratch-path /tmp/protobuf-skill-release
```

The helper verifies official remote tag and peeled commit identities before
SwiftPM resolution and after testing. It seeds only the isolated adapter lock
revision, retaining all other exact dependencies, then verifies the real resolved
lock, workspace, active graph, clean checkouts and strict Swift tests. Source
hashes and release-validation input hashes are recorded separately.

The Release workflow runs this mode after publication, using its previously
validated release tag object and commit outputs. Runtime results for a newly
issued tag exist only after that job succeeds; local Python fixtures exercise
orchestration/identity rejection and never count as Swift execution.

Without release arguments the helper checks the recorded pins as they are. That
cannot pass for 7.0.0 yet: before publication the adapter requirement does not
resolve, and afterwards the tag commit differs from the candidate commit. After
publication, refresh `revision`, `tag_object` and `baseline_kind` in
[support.json](innonetwork-protobuf/references/support.json), and set
`resolved_dependencies.innonetwork-protobuf.revision` in the same file to the
tag commit that the top-level `revision` names. The helper stops with
`Library support and dependency record disagree` while the two differ. Refresh
the adapter pin in the fixture lock and the candidate source links to the
published identities as well, and record the release evidence.

## Local candidate check — 2026-12-28

This is not validator evidence. The fixture was copied outside the repository,
its adapter requirement was replaced with a local path to the candidate
checkout, and Core stayed the remote `exact: "7.0.0"` requirement.

- Resolution left the seven remote pins of the fixture lock unchanged: Core
  7.0.0 at `3b7418fdde13320318568f55f39c7c09133722ff`, SwiftProtobuf 1.38.1,
  SwiftSyntax 604.0.0 and the four transitive pins.
- `swift test --no-parallel -Xswiftc -strict-concurrency=complete -Xswiftc
  -warnings-as-errors` passed **14 Swift tests in 1 suite** on macOS 15.8.3
  x86_64 with Xcode 26.3 / Swift 6.2.4.

It does not show remote resolution of the adapter, a tag identity, clean remote
checkout identities for all eight packages, or Xcode 27. Those belong to the
release mode above.

## Validator command limits

Each external command has a recorded timeout: 60 seconds for toolchain and Git
checks, 600 seconds for resolution, 120 seconds for the dependency graph and
1,800 seconds for the Swift test/build command. A timeout stops validation with
exit status 1, preserves the command's partial log and records failed
`evidence.json` with `timeout_seconds`, `timed_out: true` and no fabricated
process exit code.

Run the host-independent regression tests with:

```bash
python3 -B -m unittest discover -s Scripts/automation-tests -p test_skill_consumer.py -v
```

These tests simulate successful commands, nonzero exits and timeouts during
toolchain checks, resolution, graph inspection, Git inspection and Swift tests.
They verify that evidence is written and no later command runs after a timeout;
they do not compile Swift or replace macOS consumer evidence.

## Historical evidence — 6.1.1 (unchanged)

The rest of this page records the 6.1.1 skill validation of 2026-10-08. The
machine-readable [consumer evidence](validation/consumer-evidence.json) belongs
to it and says nothing about 7.0.0.

### Protobuf skill validation — 2026-10-08

The skill is based on remote main and annotated **6.1.1** tag commit
`5e5f8316c94358235c3997e70e5e97aadc11df3a`. The annotated tag object is
`e37446078ad3e3e87e565ca2f1ce539ed75bb39e`. No adapter GitHub Release page was
found at the recorded check. Core 6.1.1 is published at
`44e4ca28c50c03f817231a077c0f3bdfdbc859c8`; the adapter requires that version
exactly. Source skill additions do not change or become part of an existing tag.

Stable support is `>=6.1.0 <6.2.0`, excluding prereleases. The first observed
adapter tag in this range is 6.1.1. Other patches keep their actual resolved
version and need their own manifest/API and consumer checks. This range is not
a claim that every patch exists, passed, or accepts an arbitrary Core 6.1.x.

### Exact remote consumer

```bash
python3 skills/innonetwork-protobuf/scripts/validate_consumer.py --scratch-path /tmp/protobuf-skill-validation
```

The helper copied the fixture outside the skill and passed **14 Swift tests**
on macOS arm64 with Xcode 27 / Swift 6.4, complete strict concurrency and warnings
as errors. It compared all eight remote pins with support metadata, the active
graph/workspace, clean Git checkout identities and SwiftSyntax prebuilt selection.
Manifest/lock and source hashes remained unchanged through validation. The
fixture pins SwiftProtobuf 1.38.1 and SwiftSyntax 604.0.0.

The tests cover macro POST/GET/path/query, wire headers/body and returned values,
HTTP no-content status/body rejection, optional nil versus zero-byte messages,
directional legacy/standard media, strict response media and missing-header opt-in,
request/response quota failures with passing boundaries, retry byte reuse and
encoding per invocation, auth before codec/transport, payload-free decode errors,
unknown-field round-trip and expired operation/closed-client rejection.
Parameterized invocations are not counted as additional test declarations.

A diagnostic copy with an incorrect library SHA was rejected before any Swift
resolve/build command. Skill frontmatter, relative links, Python syntax and
whitespace validation passed. The Python helper uses only the standard library;
the authoring validator's YAML dependency was installed in an external temporary
virtual environment, not bundled into the skill.

### Source repository checks

- `Scripts/check_static_contracts.sh`: passed, including documentation contracts
  and dependency/candidate/release/workflow guard fixtures.
- Root `swift test --no-parallel`: **68 runtime tests + 2 macro tests** passed.
- `InnoNetworkProtobufDocSmoke`: passed.
- `Examples/ConsumerSmoke` preferred and compatibility-product executables:
  passed, including mixed JSON/protobuf macros, operation and cache recovery.
- Dependency integrity passed for the root and sample graph. The sample uses
  the changed local adapter plus seven remote checkouts; that evidence is distinct
  from the skill fixture's eight remote-only checkouts.

Runtime source, package manifest and production tests are unchanged by this skill.
The machine-readable [consumer evidence](validation/consumer-evidence.json)
records immutable pins, source and log hashes, toolchains and test counts.

These checks do not rerun the complete library release matrix, TSAN, real-socket
loopback, alternate toolchains, mobile/device behavior or later patches. Actual
Codex/Claude selection and code generation are recorded separately in the central
plugin repository. Local checks, remote CI, source merge, library release and
public plugin publication remain separate states.
