#!/usr/bin/env bash
set -euo pipefail
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$repo_root"
for path in README.md API_STABILITY.md SECURITY.md CHANGELOG.md docs/MIGRATION_6_0.md docs/MIGRATION_7_0.md \
  docs/IMPLEMENTATION_6_0.md docs/releases/6.1.1.md docs/releases/7.0.0.md docs/COMPATIBILITY_6_0.md; do
  [[ -f "$path" ]] || { echo "Missing $path" >&2; exit 1; }
done
for section in Stable 'Provisionally Stable' Internal/Operational; do
  grep -Fxq "## $section" API_STABILITY.md
done
expected_stable=(
  'ProtobufMediaType'
  'ProtobufEncodingOptions'
  'ProtobufDecodingOptions'
  'ProtobufCodecOptions'
  'ProtobufDecodingFailure'
  'EncodedRequest.protobuf(method:path:auth:body:codec:options:)'
  'EncodedRequest.protobuf(method:path:auth:codec:options:)'
  'EncodedRequest.protobufEmptyResponse(method:path:auth:body:encoding:statusCodes:options:)'
  'EncodedRequest.protobufEmptyResponse(method:path:auth:encoding:statusCodes:options:)'
  'EncodedRequestBody.protobuf(_:options:)'
  'AnyResponseDecoder.protobuf(options:)'
)
documented_stable="$(awk '/^## Stable$/ { active=1; next } /^## / { active=0 } active && /^- `/ { sub(/^- `/, ""); sub(/`$/, ""); print }' API_STABILITY.md | sort)"
[[ "$documented_stable" == "$(printf '%s\n' "${expected_stable[@]}" | sort)" ]] \
  || { echo 'Stable ledger differs from reviewed codec surface' >&2; exit 1; }
[[ "$(grep -c 'static func protobuf' Sources/InnoNetworkProtobuf/ProtobufCodec.swift)" == 7 ]] \
  || { echo 'Expected five request factories, body encoder and response decoder' >&2; exit 1; }
for manifest in Package.swift Examples/ConsumerSmoke/Package.swift Examples/ManualConsumerSmoke/Package.swift Examples/ValidationApp/Package.swift; do
  grep -Fq 'exact: "7.0.0"' "$manifest" || { echo "$manifest must pin InnoNetwork exactly to 7.0.0" >&2; exit 1; }
done
grep -Fxq '3b7418fdde13320318568f55f39c7c09133722ff' .github/core-candidate.sha \
  || { echo 'The paired Core candidate must be the published 7.0.0 commit' >&2; exit 1; }
grep -Fq 'InnoNetwork.git", exact: "7.0.0"' README.md
grep -Fq 'InnoNetwork-Protobuf.git", from: "7.0.0"' README.md
grep -Fq 'from: "1.38.1"' Package.swift
grep -Fq 'traits: []' Package.swift
grep -Fq 'traits: []' Examples/ManualConsumerSmoke/Package.swift
grep -Fq '.default(enabledTraits: ["Macros"])' Package.swift
grep -Fq 'public macro ProtobufAPIDefinition' Sources/InnoNetworkProtobuf/ProtobufAPIDefinition+Macro.swift
grep -Fq '@ProtobufAPIDefinition' Examples/ConsumerSmoke/Sources/ConsumerSmoke/main.swift
grep -Fq '@APIDefinition' Examples/ConsumerSmoke/Sources/ConsumerSmoke/main.swift
grep -Fq 'import InnoNetworkProtobuf' README.md
grep -Fq 'https://github.com/InnoSquadCorp/InnoNetwork-Protobuf.git' README.md
grep -Fq 'Release-Status:' docs/releases/6.1.1.md
grep -Fq '**breaking 7.0.0 release line**' README.md
grep -Fq '](docs/MIGRATION_7_0.md)' README.md
grep -Fq '](docs/releases/7.0.0.md)' README.md
grep -Fq 'InnoNetwork/blob/7.0.0/docs/Migration-7.0.0.md' docs/MIGRATION_7_0.md
[[ "$(grep -c '^Release-Status:' docs/releases/7.0.0.md)" == 1 ]] \
  || { echo 'docs/releases/7.0.0.md needs exactly one Release-Status line' >&2; exit 1; }
# Draft notes and candidate wording go together. A Ready commit is the one that is
# tagged, so it must not still tell readers that 7.0.0 is unpublished. The marker
# and the English wording are checked here; check_readme_parity.py checks the
# notice's shape and the release link in all seven languages, without wording.
quick_starts=(README.md README.ko.md README.es.md README.de.md README.zh-Hans.md README.ja.md README.ru.md)
if grep -Fxq 'Release-Status: Draft' docs/releases/7.0.0.md; then
  for readme in "${quick_starts[@]}"; do
    grep -Fxq '<!-- release-candidate -->' "$readme" \
      || { echo "$readme: the release-candidate notice is required while 7.0.0 is Draft" >&2; exit 1; }
    grep -Fq '/releases/tag/6.1.1' "$readme" \
      || { echo "$readme: the candidate notice must name the latest published adapter" >&2; exit 1; }
  done
  grep -Fq 'unpublished release candidate' README.md
else
  grep -Fxq 'Release-Status: Ready' docs/releases/7.0.0.md \
    || { echo 'docs/releases/7.0.0.md must be Draft or Ready' >&2; exit 1; }
  for readme in "${quick_starts[@]}"; do
    ! grep -Fq '<!-- release-candidate -->' "$readme" \
      || { echo "$readme: remove the release-candidate notice before Ready" >&2; exit 1; }
  done
  if grep -n -E 'unpublished release candidate|is not published|\((Draft; )?not published\)|once the 7\.0\.0 tag is published' \
    README.md docs/GUIDE.md docs/README.md docs/ROADMAP.md docs/MIGRATION_7_0.md SECURITY.md CHANGELOG.md; then
    echo 'Candidate wording remains in a Ready release' >&2; exit 1
  fi
fi
grep -Fq 'Historical evidence for the superseded SPI adapter' docs/COMPATIBILITY_6_0.md
if grep -ERn '@_spi|protocol ProtobufAPIDefinition|ProtobufNetworkClient|ProtobufEmptyResponse|HTTPEmptyResponseMessage|protobufEmptyCapable' Sources SmokeTests Examples/ConsumerSmoke/Sources; then
  echo 'Removed runtime surface or SPI reintroduced' >&2; exit 1
fi
for symbol in ProtobufEncodingOptions ProtobufDecodingOptions ProtobufCodecOptions ProtobufDecodingFailure ProtobufMediaType; do
  grep -Fq "public $(if [[ "$symbol" == ProtobufMediaType || "$symbol" == ProtobufDecodingFailure ]]; then echo enum; else echo struct; fi) $symbol" Sources/InnoNetworkProtobuf/ProtobufCodec.swift
  grep -Fq "\`$symbol\`" API_STABILITY.md
done
ruby -e '
  source = File.read("Examples/ConsumerSmoke/Sources/ConsumerSmoke/CacheRecovery.swift")
  examples = source.scan(/^\/\/ BEGIN CACHE_RECOVERY_EXAMPLE\n(.*?)^\/\/ END CACHE_RECOVERY_EXAMPLE$/m)
  documented = File.read("docs/CACHE_RECOVERY.md").scan(/```swift\n(.*?)```/m)
  abort "Cache recovery documentation differs from the executable consumer" unless examples.length == 1 && documented == examples
'
python3 Scripts/check_readme_parity.py
python3 Scripts/test_readme_parity_encoding.py
python3 Scripts/test_readme_release_state.py
echo 'docs-contract-sync: OK'

# One shared fixture implementation is used only by validation packages.
[[ "$(find Examples -name LoopbackFixture.swift | wc -l | tr -d ' ')" == 1 ]]
[[ -f Examples/ValidationSupport/Sources/ProtobufValidationSupport/LoopbackFixture.swift ]]
for manifest in Examples/ManualConsumerSmoke/Package.swift Examples/ValidationApp/Package.swift; do
  grep -Fq '.package(name: "ProtobufValidationSupport", path: "../ValidationSupport")' "$manifest"
done
