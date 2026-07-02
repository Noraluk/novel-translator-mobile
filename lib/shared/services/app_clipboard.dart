import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

class AppClipboard {
  AppClipboard._();

  static const _channel = MethodChannel('novel_translator_mobile/clipboard');

  /// Android 13+ (API 33) shows its own system clipboard confirmation UI on
  /// every write, which cannot be disabled programmatically. Callers can use
  /// this to avoid stacking an in-app toast on top of the system one.
  static bool get showsSystemCopyConfirmation => !kIsWeb && Platform.isAndroid;

  static Future<void> setText(
    String text, {
    String label = 'Novel chapter',
    bool sensitive = true,
  }) async {
    if (!kIsWeb && Platform.isAndroid) {
      await _channel.invokeMethod<void>('setText', {
        'text': text,
        'label': label,
        'sensitive': sensitive,
      });
      return;
    }

    await Clipboard.setData(ClipboardData(text: text));
  }
}
