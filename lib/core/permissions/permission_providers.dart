import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/network/api_client.dart';
import 'package:novel_translator_mobile/core/permissions/app_capability.dart';
import 'package:novel_translator_mobile/core/permissions/permission_policy.dart';
import 'package:novel_translator_mobile/features/auth/presentation/providers/auth_controller.dart';

final appRoleProvider = Provider<AppRole>((ref) {
  final authState = ref.watch(authControllerProvider);
  final user = authState.value;
  final token = ref.watch(authTokenProvider);
  return authState.hasValue && user != null && token != null && token.isNotEmpty
      ? AppRole.user
      : AppRole.guest;
});

final permissionPolicyProvider = Provider<PermissionPolicy>((ref) {
  return PermissionPolicy(ref.watch(appRoleProvider));
});
