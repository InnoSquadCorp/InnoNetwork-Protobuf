#!/usr/bin/env python3
"""Check seven-language quick-start structure, exact examples and local links.

This is a static guard, not a Swift compiler or a linguistic quality review.
"""
from pathlib import Path
import re
import sys

ADAPTER_RELEASE = 'https://github.com/InnoSquadCorp/InnoNetwork-Protobuf/releases/tag/7.0.0'
RELEASE_RECORD = 'docs/releases/7.0.0.md'
CANDIDATE_MARKER = '<!-- release-candidate -->'


def release_state_errors(name, text, draft):
    """Return what one quick start gets wrong for the release state.

    The lines above the first section are the title, the language links and
    the release line. A Draft adds the marker and a one-line notice, and its
    release line links the candidate record because the release page does not
    exist yet. A Ready release has only the three lines and links the release
    page. Counting lines needs no wording, so a translated notice that is left
    behind without its marker is rejected too.
    """
    preamble = [line for line in text.split('<!-- section:1 -->', 1)[0].splitlines() if line.strip()]
    errors = []
    if draft:
        if ADAPTER_RELEASE in text:
            errors.append(f'{name}: links the 7.0.0 release page before it exists')
        if f']({RELEASE_RECORD})' not in text:
            errors.append(f'{name}: missing candidate release record link')
        if len(preamble) != 5 or preamble[3] != CANDIDATE_MARKER:
            errors.append(f'{name}: expected the candidate marker and a one-line notice after the release line')
    else:
        if ADAPTER_RELEASE not in text:
            errors.append(f'{name}: missing stable release link')
        if CANDIDATE_MARKER in text or len(preamble) != 3:
            errors.append(f'{name}: remove the whole candidate notice before Ready')
    return errors


def main():
    root = Path(__file__).resolve().parents[1]
    files = [root / name for name in ('README.md', 'README.ko.md', 'README.es.md',
        'README.de.md', 'README.zh-Hans.md', 'README.ja.md', 'README.ru.md')]
    errors = []
    record = root / RELEASE_RECORD
    # check_docs_contract_sync.sh rejects a record that is neither Draft nor Ready.
    draft = record.exists() and re.search(
        r'^Release-Status: Draft$', record.read_text(encoding='utf-8'), re.M) is not None
    canonical = re.findall(r'```(?:swift|bash)\n(.*?)```', files[0].read_text(encoding='utf-8'), re.S)
    for path in files:
        if not path.exists():
            errors.append(f'Missing {path.name}')
            continue
        text = path.read_text(encoding='utf-8')
        if re.findall(r'<!-- section:(\d+) -->', text) != [str(i) for i in range(1, 8)]:
            errors.append(f'{path.name}: expected seven ordered sections')
        if re.findall(r'```(?:swift|bash)\n(.*?)```', text, re.S) != canonical:
            errors.append(f'{path.name}: examples differ from English baseline')
        for sibling in files:
            if f']({sibling.name})' not in text:
                errors.append(f'{path.name}: missing language link {sibling.name}')
        errors.extend(release_state_errors(path.name, text, draft))
    # Check all Markdown paths, including historical evidence. External reachability
    # and DocC symbol resolution are deliberately outside this no-network check.
    count = 0
    for path in list(root.glob('*.md')) + list((root / 'docs').rglob('*.md')):
        for target in re.findall(r'\]\(([^)\s]+)(?:\s+"[^"]*")?\)', path.read_text(encoding='utf-8')):
            if re.match(r'[a-zA-Z][\w+.-]*:', target) or target.startswith('#'):
                continue
            target = target.split('#', 1)[0]
            if not target:
                continue
            count += 1
            if not (path.parent / target).exists():
                errors.append(f'{path.relative_to(root)}: missing local target {target}')
    if errors:
        print('\n'.join(errors), file=sys.stderr)
        sys.exit(1)
    print(f'readme parity: OK (7 languages, {len(canonical)} shared code blocks, {count} local links)')


if __name__ == '__main__':
    main()
