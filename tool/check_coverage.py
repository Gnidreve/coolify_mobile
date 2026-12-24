#!/usr/bin/env python3
"""Fails when the tests cover fewer lines than wanted, like `--coverage --min`
of Pest.

    flutter test --coverage --coverage-package '^coolify_mobile$'
    python3 tool/check_coverage.py --min 100

Files that no test loads are missing from Flutter's report, which makes its
number too good. Their lines are unknown, so any such file fails the check.
"""

import argparse
import pathlib
import re
import sys

SOURCE = "lib"
# The client that tool/generate_api.sh makes is not ours to test.
GENERATED = "lib/api/generated/"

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



def const_constructors(name):
    """Line numbers of the const constructors in a file.

    They have no body, and `const Page()` is made by the compiler. Whether
    Flutter then reports a hit differs from run to run.
    """
    text = pathlib.Path(name).read_text()
    classes = "|".join(re.findall(r"\b(?:class|enum|extension type)\s+(?:const\s+)?(\w+)", text))
    pattern = re.compile(rf"\s*const (?:{classes})(?:\.\w+)?\(") if classes else None
    return {
        str(number)
        for number, line in enumerate(text.splitlines(), 1)
        if pattern and pattern.match(line)
    }


for name, lines in files.items():
    for number in const_constructors(name):
        lines.pop(number, None)
files = {
    name: lines
    for name, lines in files.items()
    if lines and not name.startswith(GENERATED)
}
if not files:
    sys.exit(f"{args.file} has no covered files.")


def covered(lines):
    return sum(hits > 0 for hits in lines.values())


total = sum(map(len, files.values()))
hit = sum(map(covered, files.values()))
percent = 100 * hit / total

missing = lambda item: len(item[1]) - covered(item[1])
worst = sorted(filter(missing, files.items()), key=missing, reverse=True)
if worst:
    print("Most uncovered lines:")
for name, lines in worst[: args.worst]:
    numbers = [number for number, hits in lines.items() if not hits]
    shown = ", ".join(numbers[:10]) + (", …" if len(numbers) > 10 else "")
    print(f"  {len(numbers):4}  {100 * covered(lines) / len(lines):5.1f} %  {name}: {shown}")

# A file without a function, constructor or getter body has nothing to run.
unseen = [
    str(path)
    for path in sorted(pathlib.Path(SOURCE).rglob("*.dart"))
    if str(path) not in files
    and not str(path).startswith(GENERATED)
    and re.search(r"\)\s*(async\s*)?(\{|=>)", path.read_text())
]
if unseen:
    print("Loaded by no test:", *unseen, sep="\n  ")

print(f"\nLine coverage: {percent:.1f} % of {total} lines ({total - hit} missing), at least {args.min:g} % wanted")
sys.exit(percent < args.min or bool(unseen))
