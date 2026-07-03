import 'package:flutter/foundation.dart';
import 'package:novel_translator_mobile/core/constants/api_endpoints.dart';

const Map<String, String> networkImageHeaders = {
  'User-Agent':
      'Mozilla/5.0 (Linux; Android 10) AppleWebKit/537.36 Chrome/120 Mobile Safari/537.36',
};

String? resolveNetworkImageUrl(String? value) {
  final raw = value?.trim();
  if (raw == null || raw.isEmpty) return null;

  final uri = Uri.tryParse(raw);
  if (uri == null) return Uri.encodeFull(raw);

  Uri resolved;
  if (uri.hasScheme) {
    resolved = uri;
  } else if (raw.startsWith('//')) {
    resolved = Uri.parse('https:$raw');
  } else {
    resolved = Uri.parse(
      ApiEndpoints.baseUrl,
    ).resolve(raw.startsWith('/') ? raw : '/$raw');
  }

  if (!kIsWeb &&
      defaultTargetPlatform == TargetPlatform.android &&
      (resolved.host == 'localhost' || resolved.host == '127.0.0.1')) {
    resolved = resolved.replace(host: '10.0.2.2');
  }

  return resolved.toString();
}
