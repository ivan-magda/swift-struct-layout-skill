#!/bin/sh
# Usage: sh tests/offline-probe.sh <installed skill directory>
set -eu
root=$(CDPATH='' cd "$(dirname "$0")/.." && pwd)
skill=${1:?Pass the directory containing the installed SKILL.md}
tmp=$(mktemp -d "${TMPDIR:-/tmp}/swift-struct-layout-test.XXXXXX")
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/skill"
cp -R "$skill/." "$tmp/skill/"
cd "$tmp/skill"
for file in SKILL.md examples/layout-probe.swift references/triage.md \
    references/compatibility.md references/layout.md references/measurement.md
do
    if [ ! -f "$file" ] || [ -L "$file" ]; then
        echo "Missing standalone file: $file" >&2
        exit 1
    fi
done
grep -q '^//' "$root/examples/layout-probe.swift"
grep -q '^//' examples/layout-probe.swift
tail -n +2 "$root/examples/layout-probe.swift" > "$tmp/checkout.swift"
tail -n +2 examples/layout-probe.swift > "$tmp/bundled.swift"
cmp "$tmp/checkout.swift" "$tmp/bundled.swift"
grep -Fq '](examples/layout-probe.swift)' SKILL.md
grep -Fq '](../examples/layout-probe.swift)' references/measurement.md
grep -Fq 'swiftc -swift-version 6 -O examples/layout-probe.swift' references/measurement.md
swiftc -module-cache-path "$tmp/modules" -swift-version 6 -O examples/layout-probe.swift -o "$tmp/probe"
"$tmp/probe" > "$tmp/output"
grep '^OriginalEvent: size=' "$tmp/output"
grep '^ReorderedEvent: size=' "$tmp/output"
grep '^Original minus reordered stride:' "$tmp/output"
