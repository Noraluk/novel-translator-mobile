import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:novel_translator_mobile/core/constants/theme/app_colors.dart';

import 'core/constants/theme/app_fonts.dart';
import 'shared/app_messenger.dart';
import 'shared/router/app_router.dart';

class App extends ConsumerWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        systemNavigationBarColor: AppColors.deepgreen,
        systemNavigationBarDividerColor: AppColors.deepgreen,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: MaterialApp.router(
        title: 'Novel Translator',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: scaffoldMessengerKey,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.grey,
            brightness: Brightness.light,
          ),
          useMaterial3: true,
          fontFamily: AppFonts.plusJakartaSans,
          scaffoldBackgroundColor: AppColors.cream,
          cardTheme: const CardThemeData(surfaceTintColor: Colors.transparent),
          appBarTheme: const AppBarTheme(
            surfaceTintColor: Colors.transparent,
            backgroundColor: Colors.white,
          ),
          bottomSheetTheme: const BottomSheetThemeData(
            surfaceTintColor: Colors.transparent,
            backgroundColor: Colors.white,
          ),
          dialogTheme: const DialogThemeData(
            surfaceTintColor: Colors.transparent,
          ),
          navigationBarTheme: const NavigationBarThemeData(
            surfaceTintColor: Colors.transparent,
          ),
        ),
        routerConfig: router,
      ),
    );
  }
}
