#!/usr/bin/env python3
"""Boundary tests for tools/platform_targets.py (the override merge)."""
import os, sys, unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import platform_targets as pt

M = {'a': ['android', 'web'], 'b': ['android']}


def S(overrides, **kw):
    return {'schema': 1, 'overrides': overrides, **kw}


class MergeTest(unittest.TestCase):
    def test_empty_overrides_keep_manifest_targets(self):
        merged, errs = pt.merge(M, S({}))
        self.assertEqual(errs, [])
        self.assertEqual(merged, M)

    def test_override_adds_ios_and_desktop_in_canonical_order(self):
        merged, errs = pt.merge(M, S({'a': ['desktop', 'ios']}))
        self.assertEqual(errs, [])
        self.assertEqual(merged['a'], ['android', 'ios', 'web', 'desktop'])
        self.assertEqual(merged['b'], ['android'])

    def test_override_repeating_a_manifest_target_is_a_conflict(self):
        _, errs = pt.merge(M, S({'a': ['web']}))
        self.assertTrue(any('conflict' in e and 'web' in e for e in errs), errs)
        _, errs = pt.merge(M, S({'a': ['ios', 'web']}))
        self.assertTrue(any('conflict' in e for e in errs), errs)

    def test_override_cannot_add_android_or_web(self):
        _, errs = pt.merge(M, S({'b': ['web']}))
        self.assertTrue(any('may only add' in e for e in errs), errs)

    def test_unknown_feature_and_bad_shapes_fail(self):
        for bad in ({'zzz': ['ios']}, {'a': []}, {'a': 'ios'}, {'a': ['ios', 'ios']}, {'a': ['tv']}):
            _, errs = pt.merge(M, S(bad))
            self.assertTrue(errs, bad)

    def test_bad_file_shape_fails(self):
        for bad in ({}, {'schema': 2, 'overrides': {}}, {'schema': 1}, {'schema': 1, 'overrides': {}, 'zeta': 1}):
            _, errs = pt.merge(M, bad)
            self.assertTrue(errs, bad)

    def test_a_failed_override_does_not_change_the_feature(self):
        merged, errs = pt.merge(M, S({'a': ['ios', 'web']}))
        self.assertTrue(errs)
        self.assertEqual(merged['a'], ['android', 'web'])


if __name__ == '__main__':
    unittest.main(verbosity=1)
