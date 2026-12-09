import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifer/app/router.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

class LiferApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      routerConfig: ref.watch(routerProvider),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
