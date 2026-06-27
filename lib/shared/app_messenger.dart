import 'package:flutter/material.dart';

/// Lets non-widget code (e.g. Dio interceptors) surface app-wide messages.
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

DateTime? _lastUnauthorizedAt;

/// Shows a single, debounced "no access" snackbar when an API returns 401.
void showUnauthorizedMessage() {
  final messenger = scaffoldMessengerKey.currentState;
  if (messenger == null) return;

  final now = DateTime.now();
  if (_lastUnauthorizedAt != null &&
      now.difference(_lastUnauthorizedAt!) < const Duration(seconds: 4)) {
    return;
  }
  _lastUnauthorizedAt = now;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2B2B30),
        elevation: 6,
        duration: const Duration(seconds: 4),
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        content: const Row(
          children: [
            Icon(Icons.lock_outline_rounded, color: Color(0xFFE0A93B), size: 20),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                "You don't have access to this",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
}
