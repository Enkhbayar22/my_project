import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'models/call_record.dart';
import 'providers/auth_provider.dart';
import 'providers/call_provider.dart';
import 'providers/location_provider.dart';
import 'providers/profile_provider.dart';
import 'providers/settings_provider.dart';
import 'screens/auth/onboarding_screen.dart';
import 'screens/main_shell.dart';
import 'services/location_service.dart';
import 'services/phone_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

/// Аппын эх: provider-ууд, theme, "Том үсэг" томруулалт.
class DergedApp extends StatelessWidget {
  const DergedApp({super.key, required this.storage, this.clock});

  final StorageService storage;

  /// Тестэд цагийг удирдахад ашиглана.
  final DateTime Function()? clock;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => SettingsProvider(storage)),
        ChangeNotifierProvider(create: (_) => AuthProvider(storage)),
        ChangeNotifierProvider(create: (_) => ProfileProvider(storage)),
        ChangeNotifierProvider(
          create: (_) => LocationProvider(storage, const LocationService()),
        ),
        ChangeNotifierProvider(
          create: (context) {
            final calls = CallProvider(storage, clock: clock);
            calls.onStatusChanged = (call, status) {
              final settings = context.read<SettingsProvider>();
              if (!settings.notifications) return;
              _notify(call, status, calls.now);
            };
            return calls;
          },
          lazy: false,
        ),
      ],
      child: const _AppView(),
    );
  }

  static void _notify(CallRecord call, CallStatus status, DateTime now) {
    final String message;
    switch (status) {
      case CallStatus.received:
        return;
      case CallStatus.assigning:
        message = 'Дуудлага № ${call.id}: тусламжийн багийг хуваарилж байна.';
      case CallStatus.enRoute:
        message =
            '${call.teamName} замд гарлаа. Ирэх хугацаа ${call.etaLabel(now)} минут.';
      case CallStatus.completed:
        message = '${call.teamName} таны хаягт ирлээ.';
    }
    HapticFeedback.lightImpact();
    PhoneService.messengerKey.currentState
      ?..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(seconds: 4),
        ),
      );
  }
}

class _AppView extends StatelessWidget {
  const _AppView();

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsProvider>();
    return MaterialApp(
      title: 'Tuslamj+',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: PhoneService.messengerKey,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: settings.themeMode,
      locale: const Locale('mn'),
      supportedLocales: const [Locale('mn'), Locale('en')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        // Системийн томруулалт дээр "Том үсэг"-ийн нэмэлт хүчин зүйлийг үржүүлнэ.
        final system = mq.textScaler.scale(16) / 16;
        final scale = (system * settings.textScale).clamp(0.8, 2.2);
        final brightness = Theme.of(context).brightness;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: AppTheme.overlayFor(brightness),
          child: MediaQuery(
            data: mq.copyWith(textScaler: TextScaler.linear(scale)),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
      home: const _RootGate(),
    );
  }
}

/// Танилцуулга дууссан эсэхээс хамаарч эхлэх дэлгэцийг сонгоно.
class _RootGate extends StatelessWidget {
  const _RootGate();

  @override
  Widget build(BuildContext context) {
    final done = context.select<AuthProvider, bool>((a) => a.onboardingDone);
    // AnimatedSwitcher ашиглахгүй: нэг route дотор хоёр root Scaffold зэрэг
    // байвал SnackBar-ын Hero давхардана. Шилжилтийг дээрх route-ийн
    // хаагдах анимаци өөрөө хангана.
    return done ? const MainShell() : const OnboardingScreen();
  }
}
