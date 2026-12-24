#!/usr/bin/env bash
# Regenerates lib/api/generated from openapi.yaml.
# Needs Java 11+, python3 and PyYAML (pip install pyyaml). The generator jar is cached in tool/.cache.
set -euo pipefail

cd "$(dirname "$0")/.."

GENERATOR_VERSION=7.10.0
JAR="tool/.cache/openapi-generator-cli-$GENERATOR_VERSION.jar"
OUT=lib/api/generated
BUILD=tool/.cache/client

mkdir -p tool/.cache
if [ ! -f "$JAR" ]; then
  curl -fsSL -o "$JAR" \
    "https://repo1.maven.org/maven2/org/openapitools/openapi-generator-cli/$GENERATOR_VERSION/openapi-generator-cli-$GENERATOR_VERSION.jar"
fi

python3 tool/prepare_spec.py openapi.yaml tool/.cache/openapi.generator.json

rm -rf "$BUILD"
java -jar "$JAR" generate \
  -i tool/.cache/openapi.generator.json \
  -g dart \
  -o "$BUILD" \
  --skip-validate-spec \
  -p pubName=coolify_api,pubVersion=0.1.0,pubDescription="Generated Coolify API client" \
  --global-property apiTests=false,modelTests=false,apiDocs=false,modelDocs=false

# The generator makes a package. The app only takes its code.
rm -rf "$OUT"
cp -r "$BUILD/lib" "$OUT"
rm -rf "$BUILD"
# Generated multipart endpoints check required (non-null) parameters for null,
# which the analyzer reports as warnings and `flutter analyze` would fail on.
cat > "$OUT/analysis_options.yaml" <<'EOF2'
analyzer:
  errors:
    unnecessary_null_comparison: ignore
EOF2
echo "Generated $OUT"
