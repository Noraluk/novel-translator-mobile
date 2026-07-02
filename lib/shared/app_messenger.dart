import 'package:flutter/material.dart';

/// Lets non-widget code (e.g. Dio interceptors) surface app-wide messages.
final GlobalKey<ScaffoldMessengerState> scaffoldMessengerKey =
    GlobalKey<ScaffoldMessengerState>();

DateTime? _lastUnauthorizedAt;

void showAppMessage(
  String message, {
  IconData icon = Icons.info_outline_rounded,
  Color accentColor = const Color(0xFFE0A93B),
  Duration duration = const Duration(seconds: 3),
}) {
  final messenger = scaffoldMessengerKey.currentState;
  if (messenger == null) return;

  final mediaQuery = MediaQuery.maybeOf(messenger.context);
  final bottomInset = mediaQuery?.padding.bottom ?? 0;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2B2B30),
        elevation: 6,
        duration: duration,
        margin: EdgeInsets.only(left: 16, right: 16, bottom: 88 + bottomInset),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        content: Row(
          children: [
            Icon(icon, color: accentColor, size: 20),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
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

/// Shows a single, debounced "no access" snackbar when an API returns 401.
void showUnauthorizedMessage() {
  final now = DateTime.now();
  if (_lastUnauthorizedAt != null &&
      now.difference(_lastUnauthorizedAt!) < const Duration(seconds: 4)) {
    return;
  }
  _lastUnauthorizedAt = now;

  showAppMessage(
    "You don't have access to this",
    icon: Icons.lock_outline_rounded,
    duration: const Duration(seconds: 4),
  );
}
