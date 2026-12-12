import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/map.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/life_list/life_list_providers.dart';
import 'package:lifer/features/species/species_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The ranks a route through the tree stops at, above the taxon itself.
const routeRanks = {'kingdom', 'class', 'order', 'family', 'genus'};

/// A taxon's route through the tree, from its kingdom down to the taxon,
/// with the ground it breaks for you softly highlighted and a line naming the
/// highest of it.
///
/// For a sighting, the new ground is what that sighting broke. Without
/// one, it is what logging the taxon would break, which is none for a
/// species already on your list.
///
/// Each waymark opens its group in the tree; the last opens the taxon's
/// own page, unless this is on it.
class TaxonRoute extends ConsumerWidget {
  const new({required this.taxon, super.key, this.sightingId, this.onOwnPage = false});

  final TaxonRow taxon;

  /// The sighting the route is for.
  final String? sightingId;

  /// Whether this sits on the taxon's own page, where its waymark leads
  /// nowhere new.
  final bool onOwnPage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ancestors = ref.watch(taxonAncestorsProvider(taxon.id)).value;
    // Until the classification is cached there is no route to draw.
    if (ancestors == null || ancestors.isEmpty) return const SizedBox.shrink();
    final seen = ref.watch(seenCountsProvider).value ?? const {};
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));
    final stops = [
      for (final ancestor in ancestors)
        if (routeRanks.contains(ancestor.rank)) ancestor,
      taxon,
    ];
    // A kingdom has no route to walk.
    if (stops.length < 2) return const SizedBox.shrink();
    final along = seenAlong([...ancestors, taxon], seen);
    final seenAt = {
      for (final (i, t) in [...ancestors, taxon].indexed) t.id: along[i],
    };

    final sightingId = this.sightingId;
    int? newFrom;
    if (sightingId != null) {
      final lifer = ref.watch(sightingOrdinalsProvider).value?[sightingId] == 1;
      final group = ref.watch(newGroupProvider(sightingId)).value;
      final at = group == null ? -1 : stops.indexWhere((t) => t.id == group.id);
      if (at >= 0) {
        newFrom = at;
      } else if (lifer) {
        // The main ranks hold nothing new; the genus may, if this is the only
        // species of yours in it.
        final genus = stops.lastIndexWhere((t) => t.rank == 'genus');
        newFrom = genus >= 0 && (seenAt[stops[genus].id] ?? 0) <= 1 ? genus : stops.length - 1;
      }
    } else {
      final at = stops.indexWhere((t) => (seenAt[t.id] ?? 0) == 0);
      if (at >= 0) newFrom = at;
    }

    String name(TaxonRow t) => scientificFirst ? t.scientificName : t.displayName;
    final waypoints = [
      for (final t in stops)
        Waypoint(
          id: t.id,
          label: name(t),
          rank: rankLabel(t.rank),
          italic: t.isItalic && (scientificFirst || !t.hasCommonName),
        ),
    ];

    final first = newFrom == null ? null : stops[newFrom];
    final caption = switch ((first, sightingId)) {
      (final first?, _) when first.id == taxon.id => null,
      (final first?, _?) => 'New ${rankLabel(first.rank).toLowerCase()} for you: ${name(first)}.',
      (final first?, null) =>
        'Nothing of yours in its ${rankLabel(first.rank).toLowerCase()} yet: ${name(first)}.',
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        RouteLine(
          waypoints: waypoints,
          newFrom: newFrom,
          onOpen: (waypoint) {
            if (waypoint.id == taxon.id) {
              if (!onOwnPage) unawaited(context.push(Routes.taxon(taxon.id)));
            } else {
              context.go(Routes.treeAt(waypoint.id));
            }
          },
        ),
        if (caption != null) ...[
          const SizedBox(height: Insets.xxs),
          Text(caption, style: context.textStyles.bodyMedium?.copyWith(color: context.colors.ink2)),
        ],
      ],
    );
  }
}
