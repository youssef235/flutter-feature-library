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


class VariantsTest(unittest.TestCase):
    def v(self, variants):
        return pt.check_variants(M, S({}, variants=variants))

    def test_no_variants_is_fine(self):
        self.assertEqual(pt.check_variants(M, S({})), ({}, []))

    def test_platform_and_kind_variants_are_accepted(self):
        out, errs = self.v({'a': {'web': 'wide', 'kind:store': 'grid_first'}})
        self.assertEqual(errs, [])
        self.assertEqual(out['a']['web'], 'wide')

    def test_unknown_feature_bad_key_bad_name_and_empty_fail(self):
        for bad in ({'zzz': {'web': 'x'}}, {'a': {'tv': 'x'}}, {'a': {'kind:Store': 'x'}},
                    {'a': {'web': 'Wide'}}, {'a': {'web': 3}}, {'a': {}}, {'a': 'web'}):
            _, errs = self.v(bad)
            self.assertTrue(errs, bad)

    def test_variants_must_be_an_object(self):
        _, errs = pt.check_variants(M, S({}, variants=[]))
        self.assertTrue(errs)

    def test_variants_key_is_not_an_unknown_key_of_the_file(self):
        _, errs = pt.merge(M, S({}, variants={}))
        self.assertEqual(errs, [])


if __name__ == '__main__':
    unittest.main(verbosity=1)
