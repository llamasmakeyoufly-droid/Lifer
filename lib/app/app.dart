import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/router.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/domain/settings.dart';
import 'package:lifer/features/taxonomy_updates/taxonomy_updates_providers.dart';
import 'package:lifer/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class LiferApp extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<LiferApp> createState() => _LiferAppState();
}

class _LiferAppState extends ConsumerState<LiferApp> {
  Timer? _startupCheck;
  AppLifecycleListener? _lifecycle;

  @override
  void initState() {
    super.initState();
    if (ref.read(autoTaxonomyRefreshProvider)) {
      // Weekly, when Lifer starts or comes back to the front. A few seconds
      // in, so the first screen's own requests go first.
      _startupCheck = Timer(const Duration(seconds: 5), _checkTaxonomy);
      _lifecycle = AppLifecycleListener(onResume: _checkTaxonomy);
    }
  }

  void _checkTaxonomy() => unawaited(ref.read(taxonomySyncProvider.notifier).runIfDue());

  @override
  void dispose() {
    _startupCheck?.cancel();
    _lifecycle?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ref.watch(settingsProvider.select((s) => s.theme));
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: switch (theme) {
        ThemePreference.system => ThemeMode.system,
        ThemePreference.light => ThemeMode.light,
        ThemePreference.dark => ThemeMode.dark,
      },
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
