#!/usr/bin/env python3
"""Fails when the tests cover fewer lines than wanted, like `--coverage --min`
of Pest.

    flutter test --coverage --coverage-package '^coolify_(mobile|sdk)$'
    python3 tool/check_coverage.py --min 100

Files that no test loads are missing from Flutter's report, which makes its
number too good. Their lines are unknown, so any such file fails the check.
"""

import argparse
import pathlib
import re
import sys

# The app and the SDK. The generated client in packages/coolify_api is not ours.
SOURCES = ["lib", "packages/coolify_sdk/lib"]

parser = argparse.ArgumentParser()
parser.add_argument("--min", type=float, default=0, help="percent of lines")
parser.add_argument("--file", default="coverage/lcov.info")
parser.add_argument("--worst", type=int, default=10, help="files to list")
args = parser.parse_args()

files = {}
for line in pathlib.Path(args.file).read_text().splitlines():
    if line.startswith("SF:"):
        lines = files.setdefault(line[3:], {})
    elif line.startswith("DA:"):
        number, hits = line[3:].split(",")[:2]
        lines[number] = lines.get(number, 0) + int(hits)

files = {name: lines for name, lines in files.items() if lines}
if not files:
    sys.exit(f"{args.file} has no covered files.")


def covered(lines):
    return sum(hits > 0 for hits in lines.values())


total = sum(map(len, files.values()))
hit = sum(map(covered, files.values()))
percent = 100 * hit / total

print("Most uncovered lines:")
missing = lambda item: len(item[1]) - covered(item[1])
for name, lines in sorted(files.items(), key=missing, reverse=True)[: args.worst]:
    print(f"  {missing((name, lines)):4}  {100 * covered(lines) / len(lines):5.1f} %  {name}")

# A file without a function, constructor or getter body has nothing to run.
unseen = [
    str(path)
    for source in SOURCES
    for path in sorted(pathlib.Path(source).rglob("*.dart"))
    if str(path) not in files and re.search(r"\)\s*(async\s*)?(\{|=>)", path.read_text())
]
if unseen:
    print("Loaded by no test:", *unseen, sep="\n  ")

print(f"\nLine coverage: {percent:.1f} % of {total} lines ({total - hit} missing), at least {args.min:g} % wanted")
sys.exit(percent < args.min or bool(unseen))
