#!/bin/sh

# SPDX-License-Identifier: MIT

set -e -u

cd "${0%/*}/.."
python3 - <<'PY'
import contextlib
import io
import os
import sys

from lib import cli

def send_query(options):
    options.output.print('{t.bold}{t.yellow}match{t.off}')

cli.send_query = send_query
os.environ['PAGER'] = 'cat'

def output(no_color, *args):
    os.environ['NO_COLOR'] = no_color
    sys.argv = ['dcs-cli', *args, 'match']
    out = io.StringIO()
    out.isatty = lambda: True
    with contextlib.redirect_stdout(out):
        cli.xmain()
    return out.getvalue()

print('1..4')
assert '\33[33m' in output('')
print('ok 1 - empty NO_COLOR')
assert output('0') == '\33[1mmatch\33[0m\n'
print('ok 2 - nonempty NO_COLOR keeps bold but disables color')
assert '\33[33m' in output('1', '--color=always')
print('ok 3 - explicit color overrides NO_COLOR')
assert output('', '--color=never') == 'match\n'
print('ok 4 - explicit plain text')
PY

# vim:ts=4 sts=4 sw=4 et ft=sh
