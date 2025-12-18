#!/usr/bin/env python3

import gi, os, sys

gi.require_version('Json', '1.0')

from gi.repository import Json
from pathlib import Path

assert(len(sys.argv) == 4)

indir = Path(sys.argv[1])
outdir = Path(sys.argv[2])
infile = Path(sys.argv[3])
outfile = Path.cwd() / outdir / infile.relative_to(indir)

# Trim .in
outfile = outfile.with_suffix('')

# Bail if the target is up to date
if outfile.exists() and outfile.stat().st_mtime >= infile.stat().st_mtime:
    exit(0)

data = infile.read_text()

# json-glib will read json with comments
parser = Json.Parser()
parser.load_from_data(data, -1)
root = parser.get_root()

# but won't write them back
gen = Json.Generator()
gen.set_root(root)
gen.set_pretty(True)
data = gen.to_data()

outfile.parent.mkdir(parents=True, exist_ok=True)
outfile.write_text(data[0])
