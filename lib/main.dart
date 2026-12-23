import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'core/constants/app_scaffold.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/system_ui.dart';
import 'l10n/app_localizations.dart';
import 'providers/app_providers.dart';
import 'services/local_notification_service.dart';
import 'services/push_notification_service.dart';
import 'services/rest_sound_service.dart';
import 'services/supabase_service.dart';
import 'widgets/billing_bootstrap.dart';
import 'widgets/ios_dismiss_keyboard.dart';
import 'widgets/push_notification_bootstrap.dart';
import 'widgets/offline_sync_bootstrap.dart';
import 'widgets/offline_status_banner.dart';
import 'widgets/tutorial_spotlight_overlay.dart';
import 'widgets/food_xp_notice_host.dart';
import 'widgets/voice_assistant_host.dart';

class FitForgeApp extends ConsumerWidget {
  const FitForgeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(appLocaleProvider);
    final accent = ref.watch(accentProvider);

    return OfflineSyncBootstrap(
      child: BillingBootstrap(
        child: PushNotificationBootstrap(
        router: router,
        child: MaterialApp.router(
          scaffoldMessengerKey: rootScaffoldMessengerKey,
          title: 'FORGEN',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.dark(accent: accent),
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          routerConfig: router,
          builder: (context, child) {
            return IosDismissKeyboard(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Column(
                    children: [
                      const OfflineStatusBanner(),
                      Expanded(child: child ?? const SizedBox.shrink()),
                    ],
                  ),
                  const VoiceAssistantHost(),
                  const FoodXpNoticeHost(),
                  const TutorialSpotlightOverlay(),
                ],
              ),
            );
          },
        ),
        ),
      ),
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final imagePicker = ImagePickerPlatform.instance;
  if (imagePicker is ImagePickerAndroid) {
    imagePicker.useAndroidPhotoPicker = true;
  }
  await ForgenSystemUi.enableEdgeToEdge();
  await initializeDateFormatting('es');
  await initializeDateFormatting('en');
  await SupabaseService.initialize();
  if (LocalNotificationService.isSupported) {
    await LocalNotificationService.instance.initialize();
  }
  await PushNotificationService.prepare();
  unawaited(RestSoundService.warmUp());

  runApp(
    const ProviderScope(
      child: FitForgeApp(),
    ),
  );
}
