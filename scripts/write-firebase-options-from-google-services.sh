#!/usr/bin/env bash
set -euo pipefail

input="${1:-android/app/google-services.json}"
output="${2:-lib/firebase_options.dart}"

if [[ ! -f "$input" ]]; then
  echo "Missing $input"
  exit 1
fi

mkdir -p "$(dirname "$output")"

ruby -rjson -e '
input = ARGV.fetch(0)
output = ARGV.fetch(1)
data = JSON.parse(File.read(input))
project = data.fetch("project_info")
client = data.fetch("client").fetch(0)
info = client.fetch("client_info")
api_key = client.fetch("api_key").fetch(0).fetch("current_key")

project_number = project.fetch("project_number")
project_id = project.fetch("project_id")
storage_bucket = project.fetch("storage_bucket")
app_id = info.fetch("mobilesdk_app_id")

File.write(output, <<~DART)
  import '\''package:firebase_core/firebase_core.dart'\'' show FirebaseOptions;
  import '\''package:flutter/foundation.dart'\''
      show TargetPlatform, defaultTargetPlatform, kIsWeb;

  class DefaultFirebaseOptions {
    static FirebaseOptions get currentPlatform {
      if (kIsWeb) {
        return web;
      }

      switch (defaultTargetPlatform) {
        case TargetPlatform.android:
          return android;
        case TargetPlatform.iOS:
          return ios;
        case TargetPlatform.macOS:
          return macos;
        case TargetPlatform.windows:
          return windows;
        case TargetPlatform.linux:
          return web;
        default:
          return web;
      }
    }

    static const FirebaseOptions android = FirebaseOptions(
      apiKey: '\''#{api_key}'\'',
      appId: '\''#{app_id}'\'',
      messagingSenderId: '\''#{project_number}'\'',
      projectId: '\''#{project_id}'\'',
      storageBucket: '\''#{storage_bucket}'\'',
    );

    static const FirebaseOptions web = FirebaseOptions(
      apiKey: '\''#{api_key}'\'',
      appId: '\''#{app_id}'\'',
      messagingSenderId: '\''#{project_number}'\'',
      projectId: '\''#{project_id}'\'',
      storageBucket: '\''#{storage_bucket}'\'',
    );

    static const FirebaseOptions ios = android;

    static const FirebaseOptions macos = android;

    static const FirebaseOptions windows = web;
  }
DART
' "$input" "$output"

dart format "$output" >/dev/null
