import 'package:novel_translator_mobile/core/permissions/app_capability.dart';

class PermissionPolicy {
  const PermissionPolicy(this.role);

  final AppRole role;

  bool can(AppCapability capability) {
    switch (capability) {
      case AppCapability.readNovel:
      case AppCapability.viewEpisodes:
      case AppCapability.useReader:
        return true;
      case AppCapability.viewContinueReading:
      case AppCapability.saveReadingProgress:
      case AppCapability.viewFavourite:
      case AppCapability.toggleFavourite:
      case AppCapability.useTranslation:
      case AppCapability.viewGeminiUsage:
      case AppCapability.syncAcrossDevices:
        return role == AppRole.user;
    }
  }
}
