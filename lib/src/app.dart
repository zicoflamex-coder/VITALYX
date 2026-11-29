import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'features/home/home_screen.dart';
import 'features/profile/onboarding_screen.dart';
import 'features/profile/profile_providers.dart';
import 'features/profile/profile_repository.dart';

final themeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);
final localeProvider = StateProvider<Locale>((ref) => const Locale('fa'));

class VitalyxApp extends ConsumerWidget {
  const VitalyxApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      title: 'VITALYX',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('fa'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const _AppGate(),
    );
  }
}

class _AppGate extends ConsumerWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    return Directionality(
      textDirection: ref.watch(localeProvider).languageCode == 'fa' ? TextDirection.rtl : TextDirection.ltr,
      child: profile.when(
        loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (error, stack) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.cloud_off_outlined, size: 42, color: AppTheme.blue),
                  const SizedBox(height: 12),
                  const Text('بارگذاری اطلاعات انجام نشد.'),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: () => ref.invalidate(profileProvider), child: const Text('تلاش دوباره')),
                ],
              ),
            ),
          ),
        ),
        data: (value) => value.onboardingComplete
            ? const HomeScreen()
            : OnboardingScreen(
                onComplete: (_) => ref.invalidate(profileProvider),
              ),
      ),
    );
  }
}
