import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';
import 'package:novel_translator_mobile/features/auth/presentation/providers/auth_controller.dart';

class OnboardingAuthSheet extends ConsumerWidget {
  const OnboardingAuthSheet({required this.onStartReading, super.key});

  final VoidCallback onStartReading;

  static Future<void> show(
    BuildContext context, {
    required VoidCallback onStartReading,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => OnboardingAuthSheet(onStartReading: onStartReading),
    );
  }

  Future<void> _signIn(
    BuildContext context,
    WidgetRef ref,
    SocialProvider provider,
  ) async {
    // Capture before any await/pop so they survive the sheet closing.
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final rootNavigator = Navigator.of(context, rootNavigator: true);

    // Centered loading overlay on top of everything (incl. the sheet).
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black26,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );

    await ref.read(authControllerProvider.notifier).signIn(provider);
    rootNavigator.pop(); // dismiss the loading overlay

    final state = ref.read(authControllerProvider);
    if (state.hasError) {
      // User-cancel is not a real error — stay silent.
      if (state.error is CancelledByUserException) return;
      navigator.pop(); // close the sheet so the SnackBar is visible
      messenger.showSnackBar(
        SnackBar(content: Text('Sign-in failed: ${state.error}')),
      );
    } else if (state.value != null) {
      navigator.pop();
      onStartReading();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isBusy = ref.watch(authControllerProvider).isLoading;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.muted.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "You're all set",
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Start reading now — sign in later if you want to sync.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: isBusy
                    ? null
                    : () {
                        Navigator.of(context).pop();
                        onStartReading();
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.sage,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Start reading'),
                    SizedBox(width: 6),
                    Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                const Expanded(child: Divider()),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Text(
                    'or sign in to sync',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: AppColors.muted,
                    ),
                  ),
                ),
                const Expanded(child: Divider()),
              ],
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _SocialButton(
                  onTap: isBusy
                      ? null
                      : () => _signIn(context, ref, SocialProvider.line),
                  child: Image.asset(
                    'assets/images/line.png',
                    width: 32,
                    height: 32,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 20),
                _SocialButton(
                  onTap: isBusy
                      ? null
                      : () => _signIn(context, ref, SocialProvider.google),
                  child: Image.asset(
                    'assets/images/google.png',
                    width: 24,
                    height: 24,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 20),
                _SocialButton(
                  onTap: isBusy
                      ? null
                      : () => _signIn(context, ref, SocialProvider.facebook),
                  child: const Icon(
                    Icons.facebook,
                    color: Color(0xFF1877F2),
                    size: 28,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SocialButton extends StatelessWidget {
  const _SocialButton({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 56,
        height: 56,
        clipBehavior: Clip.antiAlias,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.muted.withValues(alpha: 0.3)),
        ),
        child: child,
      ),
    );
  }
}
