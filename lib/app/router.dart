import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/shell.dart';
import 'package:lifer/features/add_sighting/find_species_screen.dart';
import 'package:lifer/features/add_sighting/log_sighting_screen.dart';
import 'package:lifer/features/home/home_screen.dart';
import 'package:lifer/features/life_list/full_list_screen.dart';
import 'package:lifer/features/lists/checklist_screen.dart';
import 'package:lifer/features/lists/lists_screen.dart';
import 'package:lifer/features/lists/new_checklist_screen.dart';
import 'package:lifer/features/settings/credits_screen.dart';
import 'package:lifer/features/settings/settings_screen.dart';
import 'package:lifer/features/sighting/sighting_detail_screen.dart';
import 'package:lifer/features/species/species_screen.dart';
import 'package:lifer/features/taxonomy_updates/taxonomy_updates_screen.dart';
import 'package:lifer/features/tree/tree_screen.dart';
import 'package:lifer/l10n/l10n.dart';
import 'package:material_ui/material_ui.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

/// Routes. Tabs keep their own stacks; the species page, the add flow,
/// sighting screens and a new checklist open above the tab bar.
///
/// Deep links map onto these paths: `lifer://taxon/{id}` → `/taxon/inat:{id}`.
final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/',
    errorBuilder: (context, state) => const _NotFoundScreen(),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                builder: (context, state) => const HomeScreen(),
                routes: [
                  GoRoute(
                    path: 'list',
                    builder: (context, state) =>
                        FullLifeListScreen(initialQuery: state.uri.queryParameters),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/tree',
                builder: (context, state) => const TreeScreen(),
                routes: [
                  GoRoute(
                    path: ':taxonId',
                    builder: (context, state) =>
                        TreeScreen(taxonId: state.pathParameters['taxonId']),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/lists',
                builder: (context, state) => const ListsScreen(),
                routes: [
                  // Before ':id', which would match it too.
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    pageBuilder: (context, state) => MaterialPage<void>(
                      key: state.pageKey,
                      fullscreenDialog: true,
                      child: const NewChecklistScreen(),
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    builder: (context, state) => ChecklistScreen(
                      key: ValueKey(state.pathParameters['id']),
                      id: state.pathParameters['id']!,
                    ),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const SettingsScreen(),
                routes: [
                  GoRoute(path: 'credits', builder: (context, state) => const CreditsScreen()),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/taxon/:taxonId',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => SpeciesScreen(
          key: ValueKey(state.uri.toString()),
          taxonId: state.pathParameters['taxonId']!,
          placeId: int.tryParse(state.uri.queryParameters['place'] ?? ''),
        ),
      ),
      GoRoute(
        path: '/add',
        parentNavigatorKey: rootNavigatorKey,
        pageBuilder: (context, state) => MaterialPage<void>(
          key: state.pageKey,
          fullscreenDialog: true,
          child: FindSpeciesScreen(mode: FindMode.parse(state.uri.queryParameters['mode'])),
        ),
        routes: [
          GoRoute(
            path: 'log',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => LogSightingScreen(
              taxonId: state.uri.queryParameters['taxon'],
              unidentifiedName: state.uri.queryParameters['name'],
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/sighting/:id',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => SightingDetailScreen(sightingId: state.pathParameters['id']!),
        routes: [
          GoRoute(
            path: 'edit',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => LogSightingScreen(sightingId: state.pathParameters['id']),
          ),
        ],
      ),
      GoRoute(
        path: '/updates',
        parentNavigatorKey: rootNavigatorKey,
        builder: (context, state) => const TaxonomyUpdatesScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

class _NotFoundScreen extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.pageNotFound, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            TextButton(onPressed: () => context.go('/'), child: Text(l10n.goHome)),
          ],
        ),
      ),
    );
  }
}
