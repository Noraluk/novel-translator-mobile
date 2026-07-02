import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';

class AppClipboard {
  AppClipboard._();

  static const _channel = MethodChannel('novel_translator_mobile/clipboard');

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
