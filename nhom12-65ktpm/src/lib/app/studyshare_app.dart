import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/preferences/app_preferences.dart';
import '../core/preferences/preferences_feedback.dart';
import '../design_system/theme/studyshare_theme.dart';
import '../design_system/widgets/study_feedback.dart';
import '../l10n/app_localizations.dart';
import 'app_router.dart';
import '../core/auth/auth_session_providers.dart';

class StudyShareApp extends ConsumerWidget {
  const StudyShareApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Tạo profile sau khi có session thật; lỗi có retry trong trang Cá nhân.
    ref.watch(currentProfileProvider);
    final preferences = ref.watch(appPreferencesProvider);
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'StudyShare',
      // Scaffold trong suốt: giữ màu canvas phía sau Navigator làm nền dự phòng.
      builder: (context, child) => ColoredBox(
        color: StudyShareTheme.canvasOf(Theme.of(context)),
        child: StudyFeedbackHost(child: PreferencesFeedback(child: child!)),
      ),
      theme: StudyShareTheme.build(
        Brightness.light,
        seed: preferences.palette.seed,
      ),
      darkTheme: StudyShareTheme.build(
        Brightness.dark,
        seed: preferences.palette.seed,
      ),
      themeMode: preferences.themeMode,
      locale: Locale(preferences.localeCode),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(appRouterProvider),
    );
  }
}
