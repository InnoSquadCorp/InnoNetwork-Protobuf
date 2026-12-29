#!/usr/bin/env python3
"""Verify the quick-start rules for a Draft and a Ready release.

The cases build their own quick starts, so they hold in either release state.
"""
import importlib.util
from pathlib import Path
import unittest

_spec = importlib.util.spec_from_file_location(
    'check_readme_parity', Path(__file__).resolve().parent / 'check_readme_parity.py')
parity = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(parity)

TRANSLATED_NOTICE = '7.0.0은 아직 공개되지 않은 릴리스 후보입니다.'


def quick_start(release_target, *notice):
    """Build a quick start whose release line links `release_target`."""
    lines = ['# InnoNetwork-Protobuf', '', '[English](README.md)', '',
             f'[7.0.0]({release_target})', '']
    for line in notice:
        lines += [line, '']
    return '\n'.join(lines + ['<!-- section:1 -->', '## Scope', ''])


class ReleaseStateTests(unittest.TestCase):
    def errors(self, text, draft):
        return parity.release_state_errors('README.ko.md', text, draft)

    def test_draft_links_the_candidate_record_and_carries_the_notice(self):
        text = quick_start(parity.RELEASE_RECORD, parity.CANDIDATE_MARKER, TRANSLATED_NOTICE)
        self.assertEqual(self.errors(text, draft=True), [])

    def test_draft_rejects_a_link_to_the_unpublished_release_page(self):
        text = quick_start(parity.ADAPTER_RELEASE, parity.CANDIDATE_MARKER, TRANSLATED_NOTICE)
        found = self.errors(text, draft=True)
        self.assertIn('README.ko.md: links the 7.0.0 release page before it exists', found)
        self.assertIn('README.ko.md: missing candidate release record link', found)

    def test_draft_rejects_a_missing_notice(self):
        for notice in ((), (parity.CANDIDATE_MARKER,), (TRANSLATED_NOTICE,)):
            with self.subTest(notice=notice):
                text = quick_start(parity.RELEASE_RECORD, *notice)
                self.assertEqual(len(self.errors(text, draft=True)), 1)

    def test_ready_links_the_release_page_and_has_no_notice(self):
        text = quick_start(parity.ADAPTER_RELEASE)
        self.assertEqual(self.errors(text, draft=False), [])

    def test_ready_rejects_a_translated_notice_left_without_its_marker(self):
        text = quick_start(parity.ADAPTER_RELEASE, TRANSLATED_NOTICE)
        self.assertEqual(
            self.errors(text, draft=False),
            ['README.ko.md: remove the whole candidate notice before Ready'])

    def test_ready_rejects_the_marker_and_the_candidate_record_link(self):
        text = quick_start(parity.RELEASE_RECORD, parity.CANDIDATE_MARKER, TRANSLATED_NOTICE)
        self.assertEqual(len(self.errors(text, draft=False)), 2)


if __name__ == '__main__':
    unittest.main()
