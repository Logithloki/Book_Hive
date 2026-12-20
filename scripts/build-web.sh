#!/usr/bin/env bash
set -euo pipefail

readonly flutter_version='3.50.3'
readonly flutter_revision='493b58a7f990b9f69491a0116208c713946ece77'
sdk_directory="$(mktemp -d -t bookhive-flutter.XXXXXXXX)"
trap 'rm -rf -- "$sdk_directory"' EXIT

git clone --quiet --depth 1 --branch "$flutter_version" \
  https://github.com/flutter/flutter.git "$sdk_directory"
test "$(git -C "$sdk_directory" rev-parse HEAD)" = "$flutter_revision"
export CI=true FLUTTER_SUPPRESS_ANALYTICS=true DART_SUPPRESS_ANALYTICS=true
flutter="$sdk_directory/bin/flutter"

"$flutter" pub get --enforce-lockfile
build_flags=(--release --no-pub --no-wasm-dry-run --no-web-resources-cdn)
if [[ -n "${API_BASE_URL:-}" ]]; then
  build_flags+=("--dart-define=API_BASE_URL=$API_BASE_URL")
else
  build_flags+=(--dart-define=BOOKHIVE_PREVIEW=true)
fi
"$flutter" build web "${build_flags[@]}"
