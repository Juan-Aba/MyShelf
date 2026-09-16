#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
export PATH="$PWD/flutter-sdk/bin:$PATH"

flutter pub get
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 3000