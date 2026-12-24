#!/usr/bin/env python3
"""Writes what changed in Coolify's API from release to release.

Reads the published openapi.json of every release since OLDEST and writes
packages/coolify_sdk/lib/src/api_changes.g.dart, which the SDK uses to adapt
to the server. Run it when Coolify has a new release.

--check only tells whether there is one that the file does not know.
--specs only downloads the specs of the known releases, for the tests.
"""
import concurrent.futures
import json
import pathlib
import re
import shutil
import subprocess
import sys
import time
import urllib.error
import urllib.request

OLDEST = (4, 4, 0)
REPO = 'coollabsio/coolify'
ROOT = pathlib.Path(__file__).resolve().parent.parent
CACHE = ROOT / 'tool/.cache'
OUT = ROOT / 'packages/coolify_sdk/lib/src/api_changes.g.dart'
METHODS = ('get', 'post', 'put', 'patch', 'delete')

# Coolify took these before the spec had them; checked in its source.
ACCEPTED_EARLIER = {('PATCH /databases/{}', 'instant_deploy')}


def sort_key(tag):
    return tuple(map(int, tag[1:].split('.')))


def releases():
    out = subprocess.run(['git', 'ls-remote', '--tags', '--refs', f'https://github.com/{REPO}'],
                         check=True, capture_output=True, text=True).stdout
    # No release candidates: they branch off early, so 4.8.0-rc.1 lacks what
    # 4.7.13 has.
    tags = re.findall(r'refs/tags/(v\d+\.\d+\.\d+)$', out, re.M)
    return sorted((t for t in tags if sort_key(t) >= OLDEST), key=sort_key)


def download(url, tries=5):
    """GitHub is briefly overloaded now and then, which must not fail a build."""
    for attempt in range(1, tries + 1):
        try:
            with urllib.request.urlopen(url, timeout=60) as response:
                return response.read()
        except (urllib.error.URLError, TimeoutError, ConnectionError) as error:
            if attempt == tries or getattr(error, 'code', 500) < 500:
                raise
            print(f'{url}: {error}, trying again', file=sys.stderr)
            time.sleep(2 ** attempt)


def spec_of(tag):
    file = CACHE / f'openapi-{tag}.json'
    if not file.exists():
        CACHE.mkdir(parents=True, exist_ok=True)
        url = f'https://raw.githubusercontent.com/{REPO}/{tag}/openapi.json'
        file.write_bytes(download(url))
    return json.loads(file.read_text())


def operations(spec):
    """Each endpoint, such as `GET /servers/{}`: what it takes and what it needs.

    Query parameters are written `?name`, next to the fields of the body.
    """
    found = {}
    for path, item in spec['paths'].items():
        for method in METHODS:
            if method not in item:
                continue
            content = item[method].get('requestBody', {}).get('content', {})
            schema = content.get('application/json', {}).get('schema', {})
            if '$ref' in schema:
                schema = spec['components']['schemas'][schema['$ref'].split('/')[-1]]
            name = f"{method.upper()} {re.sub(r'{[^}]+}', '{}', path)}"
            query = {f"?{p['name']}" for p in item[method].get('parameters', [])
                     if p.get('in') == 'query'}
            found[name] = set(schema.get('properties', {})) | query, set(schema.get('required', []))
    return found


def span(present, tags, what):
    """(since, until) of something, None where it has no end in that direction."""
    first = present.index(True)
    last = len(present) - 1 - present[::-1].index(True)
    if not all(present[first:last + 1]):
        sys.exit(f'{what} came, went and came back. The table cannot say that.')
    return (tags[first][1:] if first else None,
            tags[last + 1][1:] if last + 1 < len(tags) else None)


def covers(pattern, name):
    one, two = pattern.split('/'), name.split('/')
    return len(one) == len(two) and all(a in ('{}', b) for a, b in zip(one, two))


def dart(value):
    return 'null' if value is None else f"'{value}'"


def main():
    if '--specs' in sys.argv:
        known = re.findall(r"^  '([\d.]+)',$", OUT.read_text(), re.M)
        with concurrent.futures.ThreadPoolExecutor(4) as pool:
            list(pool.map(lambda version: spec_of(f'v{version}'), known))
        print(f'{len(known)} specs')
        return
    tags = releases()
    if '--check' in sys.argv:
        known = OUT.read_text()
        new = [t for t in tags if f"'{t[1:]}'," not in known.split('];')[0]]
        if new:
            sys.exit(f"Not known yet: {', '.join(new)}. Run tool/update_api_versions.py")
        return
    versions = [operations(spec_of(tag)) for tag in tags]
    endpoints, fields, required = {}, {}, {}
    for name in sorted(set().union(*versions)):
        present = [name in v for v in versions]
        when = span(present, tags, name)
        if when != (None, None):
            endpoints[name] = when
        having = [(t, v[name]) for t, v in zip(tags, versions) if name in v]
        for index, table in enumerate((fields, required)):
            for field in sorted(set().union(*(v[index] for _, v in having))):
                if (name, field) in ACCEPTED_EARLIER:
                    continue
                when = span([field in v[index] for _, v in having], [t for t, _ in having],
                            f'{name} {field}')
                if when != (None, None):
                    table.setdefault(name, {})[field] = when

    # `/{}/{}/secret-manager` must not speak for `/services/{}/secret-manager`.
    for name in sorted(set().union(*versions)):
        for table, always in ((endpoints, (None, None)), (fields, {}), (required, {})):
            if name not in table and any(covers(other, name) for other in table):
                table[name] = always

    lines = ['// Written by tool/update_api_versions.py from the openapi.json of each release.',
             '// Do not edit by hand.', '',
             '/// Every Coolify release the SDK knows, oldest first.',
             'const knownReleases = <String>[']
    lines += [f"  '{t[1:]}'," for t in tags] + ['];', '']
    lines += ['/// Endpoints that not every known release has: the first release with it and',
              '/// the first without it again. Null: since or until any known release.',
              'const endpointChanges = <String, (String?, String?)>{']
    lines += [f"  '{k}': ({dart(a)}, {dart(b)})," for k, (a, b) in endpoints.items()] + ['};', '']
    for text, const, table in (
            ('The same for the fields of a request body and for query parameters (`?name`).',
             'fieldChanges', fields),
            ('Fields that only some releases require.', 'requiredChanges', required)):
        lines += [f'/// {text}', f'const {const} = <String, Map<String, (String?, String?)>>{{']
        for name, changed in table.items():
            lines.append(f"  '{name}': {{")
            lines += [f"    '{k}': ({dart(a)}, {dart(b)})," for k, (a, b) in changed.items()]
            lines.append('  },')
        lines += ['};', '']
    OUT.write_text('\n'.join(lines[:-1]) + '\n')
    if shutil.which('dart'):
        subprocess.run(['dart', 'format', OUT], check=True, stdout=subprocess.DEVNULL)
    print(f'{len(tags)} releases, {tags[0]} to {tags[-1]}: {len(endpoints)} endpoints and '
          f'{sum(map(len, fields.values()))} fields changed')


if __name__ == '__main__':
    main()
