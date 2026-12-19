#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
work=$(mktemp -d "${TMPDIR:-/tmp}/lightproxy-real.XXXXXXXX")
trap 'rm -f "$work/smoke"; rmdir "$work" 2>/dev/null || true' EXIT
swiftc -parse-as-library -target arm64-apple-macos14.0 Sources/LightProxy/SparkleImport.swift Sources/LightProxy/ProfileStore.swift Sources/LightProxy/MihomoEngine.swift Sources/LightProxy/ServiceWire.swift scripts/tests/RealConfigSmoke.swift -o "$work/smoke"
"$work/smoke"
