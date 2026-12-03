#!/usr/bin/env bash
# Runs every tests/test_*.crush as a crush-test suite. `-L src` finds
# config.crush, the next two find toml.crush and schema.crush, and
# CRUSH_TEST_DIR (default ../crush-test/src) finds crush_test.crush.
set -uo pipefail
cd "$(dirname "$0")"

TOML_DIR="${TOML_DIR:-../toml-crush}"
SCHEMA_DIR="${SCHEMA_DIR:-../schema-crush}"
CRUSH_TEST_DIR="${CRUSH_TEST_DIR:-../crush-test/src}"
for f in "$TOML_DIR/src/toml.crush" "$SCHEMA_DIR/src/schema.crush" "$CRUSH_TEST_DIR/crush_test.crush"; do
    [ -f "$f" ] || { echo "run-tests: missing $f (set TOML_DIR=, SCHEMA_DIR=, CRUSH_TEST_DIR=)" >&2; exit 1; }
done

failed=0
for test in tests/test_*.crush; do
    if ! output=$(crush run -L src -L "$TOML_DIR/src" -L "$SCHEMA_DIR/src" -L "$CRUSH_TEST_DIR" \
        --max-steps "${TEST_MAX_STEPS:-50000000}" "$test" 2>&1); then
        printf '%s\n%s\n' "FAILED: $test" "$output"
        failed=1
    else
        printf '%s\n' "$output"
    fi
done

if [ "$failed" -ne 0 ]; then
    exit 1
fi
echo "all config.crush tests passed"
