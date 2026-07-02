import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';
import 'package:novel_translator_mobile/core/errors/app_exception.dart';
import 'package:novel_translator_mobile/features/auth/domain/entities/social_provider.dart';
import 'package:novel_translator_mobile/features/auth/presentation/providers/auth_controller.dart';
import 'package:novel_translator_mobile/features/profile/domain/entities/profile_user.dart';
import 'package:novel_translator_mobile/features/profile/presentation/providers/profile_providers.dart';
import 'package:novel_translator_mobile/shared/app_messenger.dart';
import 'package:novel_translator_mobile/shared/widgets/app_bottom_nav.dart';
import 'package:novel_translator_mobile/shared/widgets/app_screen.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);

    return AppScreen(
      padding: EdgeInsets.zero,
      scrollable: true,
      child: auth.when(
        loading: () => const _ProfileLoading(),
        error: (_, _) => const _GuestProfile(),
        data: (user) => user == null
            ? const _GuestProfile()
            : ref
                  .watch(profileProvider)
                  .when(
                    loading: () => const _ProfileLoading(),
                    error: (error, _) => _ProfileError(
                      message: '$error',
                      onRetry: () => ref.invalidate(profileProvider),
                    ),
                    data: (profile) => _SignedInProfile(profile: profile),
                  ),
      ),
    );
  }
}

class _SignedInProfile extends ConsumerStatefulWidget {
  const _SignedInProfile({required this.profile});

  final ProfileUser profile;

  @override
  ConsumerState<_SignedInProfile> createState() => _SignedInProfileState();
}

class _SignedInProfileState extends ConsumerState<_SignedInProfile> {
  bool _isSigningOut = false;

  Future<void> _signOut() async {
    if (_isSigningOut) return;
    setState(() => _isSigningOut = true);
    await ref.read(authControllerProvider.notifier).signOut();
    ref.invalidate(profileProvider);
    if (mounted) setState(() => _isSigningOut = false);
  }

  @override
  Widget build(BuildContext context) {
    final profile = widget.profile;
    final memberSince = _formatMonthYear(profile.memberSince);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 22),
          child: Row(
            children: [
              _CompactProfileAvatar(profile: profile),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.bestDisplayName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 20,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2F3B32),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      profile.handle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const _ListSectionHeader(label: 'ACCOUNT'),
        _ProfileInfoRow(
          label: 'Email',
          value: profile.email.isEmpty ? '-' : profile.email,
          maxValueLines: 2,
        ),
        _ProfileInfoRow(label: 'Member since', value: memberSince),
        const _ListSectionHeader(label: 'SETTINGS'),
        const _ProfileSettingsList(
          rows: [
            _ProfileSettingsRowData(
              icon: Icons.translate_rounded,
              label: 'Language',
              value: 'English',
            ),
            _ProfileSettingsRowData(
              icon: Icons.text_fields_rounded,
              label: 'Reading font',
              value: 'Fraunces · Serif',
            ),
            _ProfileSettingsRowData(
              icon: Icons.wb_sunny_outlined,
              label: 'Theme',
              value: 'System',
            ),
            _ProfileSettingsRowData(
              icon: Icons.notifications_none_rounded,
              label: 'Notifications',
              value: 'New chapters · Weekly',
            ),
          ],
        ),
        const SizedBox(height: 24),
        TextButton(
          onPressed: _isSigningOut ? null : _signOut,
          style: TextButton.styleFrom(
            foregroundColor: const Color(0xFFC86E65),
            textStyle: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          child: _isSigningOut
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Sign out'),
        ),
        const SizedBox(height: AppBottomNav.clearance),
      ],
    );
  }
}

class _GuestProfile extends ConsumerWidget {
  const _GuestProfile();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(16, 18, 16, 22),
          child: Row(
            children: [
              _GuestCompactAvatar(),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guest reader',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 20,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF2F3B32),
                      ),
                    ),
                    SizedBox(height: 5),
                    Text(
                      'Sign in to access your account',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.muted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const _ListSectionHeader(label: 'ACCOUNT'),
        const _ProfileInfoRow(label: 'Status', value: 'Guest'),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 22),
          child: SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: () => _ProfileAuthSheet.show(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.sage,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                textStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              child: const Text('Sign in'),
            ),
          ),
        ),
        const _ListSectionHeader(label: 'SETTINGS'),
        const _ProfileSettingsList(
          rows: [
            _ProfileSettingsRowData(
              icon: Icons.translate_rounded,
              label: 'Language',
              value: 'English',
            ),
            _ProfileSettingsRowData(
              icon: Icons.text_fields_rounded,
              label: 'Reading font',
              value: 'Fraunces · Serif',
            ),
            _ProfileSettingsRowData(
              icon: Icons.wb_sunny_outlined,
              label: 'Theme',
              value: 'System',
            ),
          ],
        ),
        const SizedBox(height: AppBottomNav.clearance),
      ],
    );
  }
}

class _GuestCompactAvatar extends StatelessWidget {
  const _GuestCompactAvatar();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 64,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: 0.5),
          border: Border.all(
            color: AppColors.muted.withValues(alpha: 0.48),
            width: 1.4,
          ),
        ),
        child: const Icon(
          Icons.person_outline_rounded,
          size: 28,
          color: AppColors.muted,
        ),
      ),
    );
  }
}

class _ProfileAuthSheet extends ConsumerWidget {
  const _ProfileAuthSheet();

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _ProfileAuthSheet(),
    );
  }

  Future<void> _signIn(
    BuildContext context,
    WidgetRef ref,
    SocialProvider provider,
  ) async {
    final navigator = Navigator.of(context);

    await ref.read(authControllerProvider.notifier).signIn(provider);

    final state = ref.read(authControllerProvider);
    if (state.hasError) {
      if (state.error is CancelledByUserException) return;
      navigator.pop();
      showAppMessage(
        'Sign-in failed: ${state.error}',
        icon: Icons.error_outline_rounded,
        accentColor: const Color(0xFFE38B98),
      );
      return;
    }

    if (state.value != null) {
      ref.invalidate(profileProvider);
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isBusy = ref.watch(authControllerProvider).isLoading;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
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
              'Sign in',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2F3B32),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to continue with your account.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: AppColors.muted,
              ),
            ),
            const SizedBox(height: 24),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 160),
              child: isBusy
                  ? const Padding(
                      padding: EdgeInsets.only(bottom: 18),
                      child: SizedBox.square(
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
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

class _CompactProfileAvatar extends StatelessWidget {
  const _CompactProfileAvatar({required this.profile});

  final ProfileUser profile;

  @override
  Widget build(BuildContext context) {
    final hasPhoto = profile.photoUrl.trim().isNotEmpty;

    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipOval(
        child: hasPhoto
            ? Image.network(profile.photoUrl, fit: BoxFit.cover)
            : Container(
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFBFE0DC), Color(0xFFF1D06A)],
                  ),
                ),
                child: Text(
                  profile.initial,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
      ),
    );
  }
}

class _ListSectionHeader extends StatelessWidget {
  const _ListSectionHeader({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.cream,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          letterSpacing: 1.4,
          color: AppColors.muted,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({
    required this.label,
    required this.value,
    this.maxValueLines = 1,
  });

  final String label;
  final String value;
  final int maxValueLines;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFE6DFC9), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 126,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF2F3B32),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                value,
                maxLines: maxValueLines,
                overflow: maxValueLines == 1
                    ? TextOverflow.ellipsis
                    : TextOverflow.visible,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ProfileSettingsList extends StatelessWidget {
  const _ProfileSettingsList({required this.rows});

  final List<_ProfileSettingsRowData> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [for (final row in rows) _ProfileSettingsRow(row: row)],
    );
  }
}

class _ProfileSettingsRow extends StatelessWidget {
  const _ProfileSettingsRow({required this.row});

  final _ProfileSettingsRowData row;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.72),
        border: const Border(
          bottom: BorderSide(color: Color(0xFFE6DFC9), width: 1),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(row.icon, size: 19, color: const Color(0xFF627167)),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              row.label,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF2F3B32),
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerRight,
              child: Text(
                row.value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.muted,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          const Icon(
            Icons.chevron_right_rounded,
            size: 20,
            color: Color(0xFFC0C8B9),
          ),
        ],
      ),
    );
  }
}

class _ProfileSettingsRowData {
  const _ProfileSettingsRowData({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;
}

class _ProfileLoading extends StatelessWidget {
  const _ProfileLoading();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      height: 420,
      child: Center(child: CircularProgressIndicator()),
    );
  }
}

class _ProfileError extends StatelessWidget {
  const _ProfileError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 420,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 42, color: AppColors.muted),
          const SizedBox(height: 12),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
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

String _formatMonthYear(DateTime? date) {
  if (date == null) return '-';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.year}';
}
