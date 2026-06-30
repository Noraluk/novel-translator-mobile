#!/usr/bin/env bash
set -euo pipefail

if [[ "${CI:-}" != "true" && "${ALLOW_LOCAL_CI_STUBS:-}" != "1" ]]; then
  echo "Refusing to write CI stubs outside CI."
  echo "Set ALLOW_LOCAL_CI_STUBS=1 only if you intentionally want local stubs."
  exit 1
fi

mkdir -p android/app/src/main/res/values lib

cat > lib/firebase_options.dart <<'DART'
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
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

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'ci-api-key',
    appId: '1:540080619544:web:ci',
    messagingSenderId: '540080619544',
    projectId: 'novel-translator-a555c',
    authDomain: 'novel-translator-a555c.firebaseapp.com',
    storageBucket: 'novel-translator-a555c.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'ci-api-key',
    appId: '1:540080619544:android:5d7f35c974aaa84189c36d',
    messagingSenderId: '540080619544',
    projectId: 'novel-translator-a555c',
    storageBucket: 'novel-translator-a555c.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'ci-api-key',
    appId: '1:540080619544:ios:ci',
    messagingSenderId: '540080619544',
    projectId: 'novel-translator-a555c',
    storageBucket: 'novel-translator-a555c.firebasestorage.app',
    iosBundleId: 'com.example.novelTranslatorMobile',
  );

  static const FirebaseOptions macos = ios;

  static const FirebaseOptions windows = web;
}
DART

cat > android/app/google-services.json <<'JSON'
{
  "project_info": {
    "project_number": "540080619544",
    "project_id": "novel-translator-a555c",
    "storage_bucket": "novel-translator-a555c.firebasestorage.app"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:540080619544:android:5d7f35c974aaa84189c36d",
        "android_client_info": {
          "package_name": "com.example.novel_translator_mobile"
        }
      },
      "oauth_client": [],
      "api_key": [
        {
          "current_key": "ci-api-key"
        }
      ],
      "services": {
        "appinvite_service": {
          "other_platform_oauth_client": []
        }
      }
    }
  ],
  "configuration_version": "1"
}
JSON

cat > android/app/src/main/res/values/secrets.xml <<'XML'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="facebook_app_id">000000000000000</string>
    <string name="fb_login_protocol_scheme">fb000000000000000</string>
    <string name="facebook_client_token">ci-client-token</string>
</resources>
XML
