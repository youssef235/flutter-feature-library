#!/usr/bin/env python3
"""The feature list of a mixed build: the matrix template's own features plus
another template's, for tools/composition_matrix.sh.

Prints an empty line when there is no other template to mix with, which the
matrix reads as "no mixed case".
"""
import json
import os

deps = json.load(open('docs/feature-dependencies.json'))
presets = deps['template_presets']
own = os.environ.get('MATRIX_TEMPLATE', 'store')
other = next((p for p in ('bookings', 'restaurant', 'store') if p != own), None)
if other is None:
    print('')
else:
    extra = [f for f in presets[other] if f not in ('auth', 'profile')]
    print(','.join(list(presets[own]) + extra))
