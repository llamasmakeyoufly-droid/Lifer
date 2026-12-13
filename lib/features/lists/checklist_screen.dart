import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:lifer/app/format.dart';
import 'package:lifer/app/links.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/map.dart';
import 'package:lifer/app/widgets/taxon_widgets.dart';
import 'package:lifer/data/db/database.dart';
import 'package:lifer/data/repositories/checklist_repository.dart';
import 'package:lifer/data/repositories/sighting_repository.dart';
import 'package:lifer/domain/credits.dart';
import 'package:lifer/domain/search_ranking.dart';
import 'package:lifer/domain/taxonomy.dart';
import 'package:lifer/features/lists/checklist_text.dart';
import 'package:lifer/features/lists/lists_providers.dart';
import 'package:lifer/features/lists/lists_screen.dart';
import 'package:material_ui/material_ui.dart';

/// Which species a checklist shows.
enum _Show {
  all('All'),
  toFind('To find'),
  seen('Seen here'),
  lifers('Lifers'),
  inSeason('In season');

  new(this.label);

  final String label;

  bool includes(ChecklistEntry entry, {required bool seen}) => switch (this) {
    _Show.all => true,
    _Show.toFind => !seen,
    _Show.seen => seen,
    // Species you have never seen anywhere: each would be a lifer.
    _Show.lifers => !seen && !entry.onLifeList,
    _Show.inSeason => entry.inSeason,
  };
}

enum _Sort {
  records('Most recorded'),
  name('A to Z'),
  family('By family');

  new(this.label);

  final String label;
}

enum _Action { tickDate, hideIntroduced, update, rename, delete }

enum _DateChoice { today, day, year }

/// When new ticks are dated: today, unless you are catching up on a day or
/// a year gone by.
@immutable
class _TickDate {
  const new _(this.date, this.precision);

  /// Midday, clear of the day's edges in any time zone.
  factory day(DateTime date) =>
      _TickDate._(DateTime(date.year, date.month, date.day, 12), DatePrecision.day);

  factory year(int year) => _TickDate._(DateTime(year), DatePrecision.year);

  static const today = _TickDate._(null, DatePrecision.day);

  /// Null for today.
  final DateTime? date;
  final DatePrecision precision;
}

/// A checklist: every species recorded in its place, commonest first, with
/// a box to tick off each one you see. A tick logs a sighting in the place,
/// so the species joins your life list.
class ChecklistScreen extends ConsumerStatefulWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  ConsumerState<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends ConsumerState<ChecklistScreen> {
  String _query = '';
  _Show _show = _Show.all;
  _Sort _sort = _Sort.records;
  bool _hideIntroduced = false;
  _TickDate _tickDate = _TickDate.today;

  /// Boxes you have just ticked or unticked, shown at once until the list
  /// catches up.
  final _pending = <String, bool>{};

  /// Species whose tick is being saved; taps on them wait.
  final _saving = <String>{};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(ref.read(checklistDownloadsProvider.notifier).freshen(widget.id));
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(checklistViewProvider(widget.id), (previous, next) {
      final view = next.value;
      if (view == null || _pending.isEmpty) return;
      final caughtUp = {
        for (final entry in view.entries)
          if (_pending[entry.id] == entry.seenHere) entry.id,
      };
      if (caughtUp.isEmpty) return;
      setState(() => _pending.removeWhere((id, _) => caughtUp.contains(id)));
    });
    return Scaffold(
      body: switch (ref.watch(checklistViewProvider(widget.id))) {
        AsyncData(value: final view?) => _page(context, view),
        AsyncData() => const SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BackButton(),
              Expanded(
                child: Center(child: MessageView(title: 'This checklist has been deleted')),
              ),
            ],
          ),
        ),
        AsyncError() => const SafeArea(
          child: Center(child: MessageView(title: "Couldn't open this checklist")),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Widget _page(BuildContext context, ChecklistView view) {
    final text = context.textStyles;
    final colors = context.colors;
    final checklist = view.checklist;
    final download = ref.watch(checklistDownloadsProvider.select((d) => d[checklist.id]));
    final scientificFirst = ref.watch(settingsProvider.select((s) => s.scientificNamesFirst));
    bool seen(ChecklistEntry entry) => _pending[entry.id] ?? entry.seenHere;

    final built = checklist.builtAt != null;
    final updating = download != null && download.running;
    final scope = [
      for (final entry in view.entries)
        if (!_hideIntroduced || !entry.introduced) entry,
    ];
    final query = normaliseForSearch(_query.trim());
    final sort = _sort == _Sort.family && !view.hasFamilies ? _Sort.records : _sort;
    final shown = [
      for (final entry in scope)
        if (_show.includes(entry, seen: seen(entry)) && (query.isEmpty || _matches(entry, query)))
          entry,
    ]..sort(_comparator(sort, scientificFirst));
    final items = sort == _Sort.family ? _byFamily(shown, scope, seen) : shown;
    final seenHere = view.entries.where(seen).length;
    final month = checklist.seasonMonth;
    final monthName = month == null
        ? null
        : DateFormat('MMMM', Format.locale).format(DateTime(2000, month));

    final band = TitleBand(
      back: true,
      title: checklist.name,
      maxLines: 4,
      actions: [
        PopupMenuButton<_Action>(
          tooltip: 'More',
          icon: const Icon(Icons.more_vert),
          onSelected: (action) => unawaited(_act(action, checklist)),
          itemBuilder: (context) => [
            if (built) ...[
              const PopupMenuItem(value: _Action.tickDate, child: Text('Date new ticks')),
              if (view.entries.any((entry) => entry.introduced))
                PopupMenuItem(
                  value: _Action.hideIntroduced,
                  child: Text(
                    _hideIntroduced ? 'Show introduced species' : 'Hide introduced species',
                  ),
                ),
            ],
            PopupMenuItem(
              value: _Action.update,
              enabled: !updating,
              child: const Text('Update from iNaturalist'),
            ),
            const PopupMenuItem(value: _Action.rename, child: Text('Rename')),
            const PopupMenuItem(value: _Action.delete, child: Text('Delete')),
          ],
        ),
      ],
      below: [
        Text(checklist.placeLabel, style: text.bodyMedium?.copyWith(color: colors.ink2)),
        if (built) ...[
          const SizedBox(height: Insets.sm),
          Text(ChecklistText.seenHere(seenHere, view.total), style: text.titleMedium),
          const SizedBox(height: Insets.xs),
          SeenBar(seen: seenHere, total: view.total),
          const SizedBox(height: Insets.xs),
          Text(
            [
              '${Format.count(view.onLifeList)} on your life list',
              if (monthName != null) '${Format.count(view.inSeason)} in season in $monthName',
            ].join(' · '),
            style: text.bodySmall?.copyWith(color: colors.muted),
          ),
        ],
        if (built && download != null && download.running) ...[
          const SizedBox(height: Insets.sm),
          _Progress(download: download),
        ],
      ],
    );

    if (!built) {
      return CoverPage(
        band: band,
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                Insets.screen,
                Insets.md,
                Insets.screen,
                Insets.xl,
              ),
              child: download != null && download.running
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _Progress(download: download),
                        const SizedBox(height: Insets.md),
                        Text(
                          'You can leave this screen. The download carries on, and the list '
                          'fills in when it is done.',
                          style: text.bodyMedium?.copyWith(color: colors.muted),
                        ),
                      ],
                    )
                  : MessageView(
                      icon: Icons.cloud_off_outlined,
                      title: download?.error != null
                          ? "Couldn't download this checklist"
                          : 'Not downloaded yet',
                      message: 'Check your connection and try again.',
                      actionLabel: 'Try again',
                      onAction: () => unawaited(
                        ref.read(checklistDownloadsProvider.notifier).download(checklist.id),
                      ),
                    ),
            ),
          ),
        ],
      );
    }

    final hidden = view.entries.length - scope.length;
    final summary = [
      if (shown.length == scope.length)
        '${Format.count(scope.length)} species'
      else
        'Showing ${Format.count(shown.length)} of ${Format.count(scope.length)}',
      if (hidden > 0) '${Format.count(hidden)} introduced hidden',
    ].join(' · ');

    return CoverPage(
      band: band,
      slivers: [
        SliverFloatingHeader(
          child: _Filters(
            show: _show,
            counts: {
              for (final show in _Show.values)
                show: scope.where((e) => show.includes(e, seen: seen(e))).length,
            },
            onQuery: (value) => setState(() => _query = value),
            onShow: (show) => setState(() => _show = show),
            below: [
              if (_tickDate.date case final date?)
                _TickDateNote(
                  label: 'New ticks are dated ${Format.longDate(date, _tickDate.precision)}',
                  onUseToday: () => setState(() => _tickDate = _TickDate.today),
                ),
              _Summary(
                summary: summary,
                sort: sort,
                sorts: [
                  for (final sort in _Sort.values)
                    if (sort != _Sort.family || view.hasFamilies) sort,
                ],
                onSort: (sort) => setState(() => _sort = sort),
              ),
            ],
          ),
        ),
        if (shown.isEmpty)
          SliverToBoxAdapter(
            child: MessageView(
              title: _show == _Show.toFind && query.isEmpty ? 'All seen' : 'No matches',
              message: _show == _Show.toFind && query.isEmpty
                  ? "You've seen every species on this list here."
                  : 'Try another name or filter.',
            ),
          )
        else
          SliverList.separated(
            itemCount: items.length,
            itemBuilder: (context, i) => switch (items[i]) {
              final ChecklistEntry entry => _EntryRow(
                entry: entry,
                placeId: checklist.placeId,
                seen: seen(entry),
                scientificFirst: scientificFirst,
                onToggle: (name) => unawaited(_toggle(checklist, entry, name: name)),
              ),
              final _Family family => _FamilyHeader(family: family),
              _ => const SizedBox.shrink(),
            },
            separatorBuilder: (context, i) =>
                items[i] is ChecklistEntry && items[i + 1] is ChecklistEntry
                ? const Divider(indent: Insets.screen, endIndent: Insets.screen)
                : const SizedBox.shrink(),
          ),
        SliverToBoxAdapter(child: _Source(checklist: checklist)),
      ],
    );
  }

  bool _matches(ChecklistEntry entry, String query) {
    final taxon = entry.taxon;
    return normaliseForSearch(taxon.scientificName).contains(query) ||
        normaliseForSearch(taxon.commonName ?? '').contains(query) ||
        normaliseForSearch(entry.family?.commonName ?? '').contains(query) ||
        normaliseForSearch(entry.family?.scientificName ?? '').contains(query);
  }

  static int Function(ChecklistEntry, ChecklistEntry) _comparator(
    _Sort sort,
    bool scientificFirst,
  ) {
    String name(ChecklistEntry e) =>
        (scientificFirst ? e.taxon.scientificName : e.taxon.displayName).toLowerCase();
    int byName(ChecklistEntry a, ChecklistEntry b) => name(a).compareTo(name(b));
    int byRecords(ChecklistEntry a, ChecklistEntry b) {
      final more = b.records.compareTo(a.records);
      return more != 0 ? more : byName(a, b);
    }

    return switch (sort) {
      _Sort.records => byRecords,
      _Sort.name => byName,
      _Sort.family => (a, b) {
        final family = _familyKey(a).compareTo(_familyKey(b));
        return family != 0 ? family : byRecords(a, b);
      },
    };
  }

  /// Families in scientific order, with those of unknown family last.
  static String _familyKey(ChecklistEntry entry) => entry.family?.scientificName ?? '~';

  /// [shown], already in family order, with a header before each family:
  /// how many of the family you have seen here, out of [scope].
  static List<Object> _byFamily(
    List<ChecklistEntry> shown,
    List<ChecklistEntry> scope,
    bool Function(ChecklistEntry) seen,
  ) {
    final totals = <String, ({int seen, int total})>{};
    for (final entry in scope) {
      final key = _familyKey(entry);
      final count = totals[key] ?? (seen: 0, total: 0);
      totals[key] = (seen: count.seen + (seen(entry) ? 1 : 0), total: count.total + 1);
    }
    final items = <Object>[];
    String? current;
    for (final entry in shown) {
      final key = _familyKey(entry);
      if (key != current) {
        current = key;
        final count = totals[key]!;
        items.add(_Family(entry.family, seen: count.seen, total: count.total));
      }
      items.add(entry);
    }
    return items;
  }

  Future<void> _toggle(ChecklistRow checklist, ChecklistEntry entry, {required String name}) async {
    if (!_saving.add(entry.id)) return;
    final wasSeen = _pending[entry.id] ?? entry.seenHere;
    final checklists = ref.read(checklistRepositoryProvider);
    final sightings = ref.read(sightingRepositoryProvider);
    final rules = ref.read(countingRulesProvider);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    void settle() {
      if (mounted) setState(() => _pending.remove(entry.id));
    }

    void say(String message, {SnackBarAction? action}) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message), action: action));
    }

    setState(() => _pending[entry.id] = !wasSeen);
    try {
      if (!wasSeen) {
        final date = _tickDate;
        final sightingId = await checklists.tick(
          checklist,
          entry.id,
          observedAt: date.date,
          precision: date.precision,
        );
        say(
          entry.onLifeList ? 'Ticked off $name' : '$name is new to your life list',
          action: SnackBarAction(
            label: 'Edit',
            onPressed: () => unawaited(router.push(Routes.editSighting(sightingId))),
          ),
        );
      } else {
        final result = await checklists.untick(checklist, entry.id, rules);
        // A sighting logged inside the boundary keeps it ticked.
        if (result.remaining.isNotEmpty || result.removed.isEmpty) settle();
        if (result.removed.isNotEmpty) {
          say(
            result.remaining.isEmpty
                ? 'Unticked $name'
                : 'Removed your tick. A sighting you logged here still counts.',
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () async {
                for (final id in result.removed) {
                  await sightings.restore(id);
                }
              },
            ),
          );
        } else if (result.remaining.isNotEmpty) {
          say(
            'You logged $name here, so it stays ticked.',
            action: SnackBarAction(
              label: 'Open',
              onPressed: () => unawaited(router.push(Routes.sighting(result.remaining.first))),
            ),
          );
        }
      }
    } on Object {
      settle();
      say("Couldn't save that. Try again.");
    } finally {
      _saving.remove(entry.id);
    }
  }

  Future<void> _act(_Action action, ChecklistRow checklist) async {
    switch (action) {
      case _Action.tickDate:
        await _chooseTickDate();
      case _Action.hideIntroduced:
        setState(() => _hideIntroduced = !_hideIntroduced);
      case _Action.update:
        await ref.read(checklistDownloadsProvider.notifier).download(checklist.id);
      case _Action.rename:
        final name = await showDialog<String>(
          context: context,
          builder: (context) => _RenameDialog(name: checklist.name),
        );
        if (name != null) await ref.read(checklistRepositoryProvider).rename(checklist.id, name);
      case _Action.delete:
        await _delete(checklist);
    }
  }

  Future<void> _chooseTickDate() async {
    final now = ref.read(clockProvider)();
    final choice = await showModalBottomSheet<_DateChoice>(
      context: context,
      showDragHandle: true,
      builder: (context) => const _TickDateSheet(),
    );
    if (choice == null || !mounted) return;
    switch (choice) {
      case _DateChoice.today:
        setState(() => _tickDate = _TickDate.today);
      case _DateChoice.day:
        final current = _tickDate.date;
        final date = await showDatePicker(
          context: context,
          initialDate: current == null || current.isAfter(now) ? now : current,
          firstDate: DateTime(1900),
          lastDate: now,
          helpText: 'When did you see them?',
        );
        if (date != null && mounted) setState(() => _tickDate = _TickDate.day(date));
      case _DateChoice.year:
        final year = await showDialog<int>(
          context: context,
          builder: (context) => _YearDialog(selected: _tickDate.date?.year ?? now.year, now: now),
        );
        if (year != null && mounted) setState(() => _tickDate = _TickDate.year(year));
    }
  }

  Future<void> _delete(ChecklistRow checklist) async {
    final colors = context.colors;
    final delete = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this checklist?'),
        content: Text(
          'Species you ticked off stay on your life list, as sightings in '
          '${checklist.placeName}.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: colors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (delete != true || !mounted) return;
    final checklists = ref.read(checklistRepositoryProvider);
    ref.read(checklistDownloadsProvider.notifier).dismiss(checklist.id);
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.lists);
    }
    await checklists.delete(checklist.id);
  }
}

/// A family's header in the list sorted by family.
@immutable
class _Family {
  const new(this.taxon, {required this.seen, required this.total});

  /// Null for species whose family Lifer doesn't know.
  final TaxonRow? taxon;
  final int seen;
  final int total;
}

/// The search, the chips that choose which species to show, and [below]
/// them, over a rule. They float back into view as soon as you scroll up.
class _Filters extends StatelessWidget {
  const new({
    required this.show,
    required this.counts,
    required this.onQuery,
    required this.onShow,
    this.below = const [],
  });

  final _Show show;
  final Map<_Show, int> counts;
  final ValueChanged<String> onQuery;
  final ValueChanged<_Show> onShow;
  final List<Widget> below;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ColoredBox(
      color: colors.sheet,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, 0),
            child: TextField(
              onChanged: onQuery,
              decoration: const InputDecoration(
                hintText: 'Find a species',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, Insets.xxs),
            child: Row(
              spacing: Insets.xs,
              children: [
                for (final choice in _Show.values)
                  ChoiceChip(
                    label: Text.rich(
                      TextSpan(
                        text: choice.label,
                        children: [
                          TextSpan(
                            text: ' ${Format.count(counts[choice] ?? 0)}',
                            style: TextStyle(color: colors.muted),
                          ),
                        ],
                      ),
                    ),
                    selected: choice == show,
                    showCheckmark: false,
                    onSelected: (_) => onShow(choice),
                  ),
              ],
            ),
          ),
          ...below,
          const Divider(height: 1, indent: Insets.screen, endIndent: Insets.screen),
        ],
      ),
    );
  }
}

/// A reminder, while new ticks are dated in the past, with a way back to
/// today.
class _TickDateNote extends StatelessWidget {
  const new({required this.label, required this.onUseToday});

  final String label;
  final VoidCallback onUseToday;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, 0),
      child: Well(
        padding: const EdgeInsetsDirectional.fromSTEB(Insets.md, Insets.xxs, Insets.xs, Insets.xxs),
        child: Row(
          children: [
            Icon(Icons.event, size: 20, color: context.colors.link),
            const SizedBox(width: Insets.sm),
            Expanded(child: Text(label, style: context.textStyles.bodyMedium)),
            TextButton(onPressed: onUseToday, child: const Text('Use today')),
          ],
        ),
      ),
    );
  }
}

/// How many species are shown, and the order they are in, which can be
/// changed here.
class _Summary extends StatelessWidget {
  const new({required this.summary, required this.sort, required this.sorts, required this.onSort});

  final String summary;
  final _Sort sort;

  /// The orders on offer.
  final List<_Sort> sorts;
  final ValueChanged<_Sort> onSort;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    // The order goes under the count when the two will not fit side by side.
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(Insets.screen, 0, Insets.xxs, 0),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Insets.sm),
            child: Text(summary, style: text.bodyMedium?.copyWith(color: colors.muted)),
          ),
          PopupMenuButton<_Sort>(
            tooltip: 'Sort',
            initialValue: sort,
            onSelected: onSort,
            itemBuilder: (context) => [
              for (final sort in sorts) PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: Insets.touch),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: Insets.sm),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: Insets.xs,
                  children: [
                    Icon(Icons.sort, size: 20, color: colors.link),
                    Text(sort.label, style: text.labelLarge?.copyWith(color: colors.link)),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// One species: its photo and names, how often it is recorded here and
/// its status, and a box to tick it off.
class _EntryRow extends StatelessWidget {
  const new({
    required this.entry,
    required this.placeId,
    required this.seen,
    required this.scientificFirst,
    required this.onToggle,
  });

  final ChecklistEntry entry;

  /// The checklist's place, which the species page then describes it in.
  final int placeId;
  final bool seen;
  final bool scientificFirst;

  /// Called with the name to use in messages.
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final text = context.textStyles;
    final taxon = entry.taxon;
    final name = NamesForDisplay.of(taxon, scientificFirst: scientificFirst).primary;
    final notes = [
      if (entry.onLifeList && !seen) 'On your life list',
      if (entry.records == 1) '1 record' else '${Format.count(entry.records)} records',
      if (entry.inSeason) 'In season',
      if (entry.endemic) 'Endemic',
      if (entry.introduced) 'Introduced',
      if (Credits.iucnLevelLabel(entry.statusLevel) case final status?)
        switch (entry.statusPlace) {
          final place? => '$status in $place',
          null => status,
        },
    ];
    return Row(
      children: [
        Expanded(
          child: PressableSurface(
            onTap: () => unawaited(context.push(Routes.taxon(taxon.id, placeId: placeId))),
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                Insets.screen,
                Insets.sm,
                Insets.xxs,
                Insets.sm,
              ),
              child: Row(
                children: [
                  TaxonThumb(photo: entry.photo, group: taxon.group, size: 48),
                  const SizedBox(width: Insets.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TaxonNameText(taxon: taxon, showRank: false),
                        const SizedBox(height: 2),
                        Text(
                          notes.join(' · '),
                          style: text.bodySmall?.copyWith(color: colors.muted),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsetsDirectional.only(end: Insets.xxs),
          child: Checkbox(
            value: seen,
            onChanged: (_) => onToggle(name),
            semanticLabel: 'Seen $name here',
          ),
        ),
      ],
    );
  }
}

class _FamilyHeader extends StatelessWidget {
  const new({required this.family});

  final _Family family;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final taxon = family.taxon;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.lg, Insets.screen, Insets.xxs),
      child: Semantics(
        header: true,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: taxon == null
                  ? Text('Other species', style: text.titleMedium)
                  : TaxonNameText(taxon: taxon, showRank: false),
            ),
            const SizedBox(width: Insets.sm),
            Text(
              '${Format.count(family.seen)} of ${Format.count(family.total)}',
              style: text.bodyMedium?.copyWith(color: colors.muted),
            ),
          ],
        ),
      ),
    );
  }
}

/// How far a download has got.
class _Progress extends StatelessWidget {
  const new({required this.download});

  final ChecklistDownload download;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          ChecklistText.progress(download.progress),
          style: context.textStyles.bodyMedium?.copyWith(color: context.colors.ink2),
        ),
        const SizedBox(height: Insets.xs),
        LinearProgressIndicator(
          value: download.progress?.fraction,
          minHeight: 4,
          borderRadius: BorderRadius.circular(2),
        ),
      ],
    );
  }
}

/// Where the list comes from, and a link to the same records on iNaturalist.
class _Source extends StatelessWidget {
  const new({required this.checklist});

  final ChecklistRow checklist;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    final builtAt = checklist.builtAt;
    final updated = builtAt == null
        ? ''
        : ' Updated ${Format.date(DateTime.fromMillisecondsSinceEpoch(builtAt))}.';
    final taxonId = TaxonIds.inatIdOf(checklist.groupTaxonId);
    final without = switch (checklist.withoutTaxonId) {
      final id? => '&without_taxon_id=${TaxonIds.inatIdOf(id)}',
      null => '',
    };
    final url =
        'https://www.inaturalist.org/observations?place_id=${checklist.placeId}'
        '&taxon_id=$taxonId$without&quality_grade=research&view=species';
    return Padding(
      padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.lg, Insets.screen, Insets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: Insets.sm),
          Text(
            'From research-grade observations on iNaturalist in ${checklist.placeLabel}.'
            '$updated Introduced species are those mostly recorded as introduced, and '
            'statuses are on the IUCN scale, as iNaturalist gives them.',
            style: text.bodySmall?.copyWith(color: colors.muted),
          ),
          InlineLink(
            label: 'See these records on iNaturalist',
            onPressed: () => unawaited(openLink(context, url)),
          ),
        ],
      ),
    );
  }
}

/// Today, a day, or only a year, for ticks made from now on.
class _TickDateSheet extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.screen, 0, Insets.screen, Insets.xs),
            child: Text('Date new ticks', style: text.titleLarge),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.screen, 0, Insets.screen, Insets.sm),
            child: Text(
              'Each tick logs a sighting in this place. Catching up on species you saw '
              'before? Date them here, and change any of them later.',
              style: text.bodyMedium?.copyWith(color: context.colors.ink2),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.today),
            title: const Text('Today'),
            onTap: () => Navigator.pop(context, _DateChoice.today),
          ),
          ListTile(
            leading: const Icon(Icons.event),
            title: const Text('On another day'),
            onTap: () => Navigator.pop(context, _DateChoice.day),
          ),
          ListTile(
            leading: const Icon(Icons.history),
            title: const Text('In a year'),
            subtitle: const Text("When you don't remember the day"),
            onTap: () => Navigator.pop(context, _DateChoice.year),
          ),
          const SizedBox(height: Insets.sm),
        ],
      ),
    );
  }
}

class _YearDialog extends StatelessWidget {
  const new({required this.selected, required this.now});

  final int selected;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Which year?'),
      content: SizedBox(
        width: 320,
        height: 320,
        child: YearPicker(
          firstDate: DateTime(1900),
          lastDate: now,
          currentDate: now,
          selectedDate: DateTime(selected),
          onChanged: (date) => Navigator.pop(context, date.year),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel'))],
    );
  }
}

/// Owns its text field, so the field outlives neither the dialog nor its
/// closing animation.
class _RenameDialog extends StatefulWidget {
  const new({required this.name});

  final String name;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final _controller = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename checklist'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.sentences,
        decoration: const InputDecoration(labelText: 'Name'),
        onSubmitted: (value) => Navigator.pop(context, value),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        TextButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
