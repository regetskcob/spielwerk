#!/usr/bin/env bash
# Checks the package and its example page; the same steps a CI would run.
set -euo pipefail
cd "$(dirname "$0")/.."
dart format --set-exit-if-changed lib test example/lib example/test
flutter analyze
flutter test
(cd example && flutter pub get >/dev/null && flutter test && flutter build web --no-web-resources-cdn >/dev/null)
echo "spielwerk: ok"
