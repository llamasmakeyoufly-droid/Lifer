import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/format.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/routes.dart';
import 'package:lifer/app/theme/theme.dart';
import 'package:lifer/app/widgets/common.dart';
import 'package:lifer/app/widgets/field_guide.dart';
import 'package:lifer/app/widgets/map.dart';
import 'package:lifer/core/config.dart';
import 'package:lifer/data/repositories/backup_service.dart';
import 'package:lifer/data/sources/inaturalist/inat_client.dart';
import 'package:lifer/domain/settings.dart';
import 'package:lifer/features/taxonomy_updates/taxonomy_updates_providers.dart';
import 'package:material_ui/material_ui.dart';

/// The Profile tab: your settings and your data. There are no accounts yet,
/// so everything here belongs to this phone.
class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = context.textStyles;
    final colors = context.colors;
    final settings = ref.watch(settingsProvider);
    final rules = settings.rules;

    void save(AppSettings next) => unawaited(ref.read(settingsRepositoryProvider).save(next));
    void count(CountingRules next) => save(settings.copyWith(rules: next));

    return Scaffold(
      body: CoverPage(
        band: TitleBand(
          title: 'Profile',
          scene: FieldScene.coast,
          below: [
            Text(
              'Your settings and your data, all kept on this phone.',
              style: text.bodyMedium?.copyWith(color: colors.ink2),
            ),
          ],
        ),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.only(top: Insets.lg),
            sliver: SliverList.list(
              children: [
                _Section(
                  title: 'Names',
                  footer:
                      'Common names follow your region and language. Names already on your '
                      'list update in the background.',
                  children: [
                    _ChoiceTile(
                      title: 'Region',
                      value: settings.region.name,
                      onTap: () => unawaited(_chooseRegion(context, ref, settings)),
                    ),
                    _ChoiceTile(
                      title: 'Language of common names',
                      value: settings.language.name,
                      onTap: () => unawaited(_chooseLanguage(context, ref, settings)),
                    ),
                    SwitchListTile(
                      title: const Text('Scientific names first'),
                      subtitle: const _WithName('Turdus merula', after: ' above Blackbird'),
                      value: settings.scientificNamesFirst,
                      onChanged: (on) => save(settings.copyWith(scientificNamesFirst: on)),
                    ),
                  ],
                ),
                _Section(
                  title: 'What counts',
                  footer:
                      'Every sighting is kept either way. These only change which ones add '
                      'species to your list.',
                  children: [
                    SwitchListTile(
                      title: const Text('Heard-only sightings'),
                      subtitle: const Text("Species you heard but didn't see"),
                      value: rules.countHeardOnly,
                      onChanged: (on) => count(
                        CountingRules(
                          countHeardOnly: on,
                          countCaptive: rules.countCaptive,
                          countHybrids: rules.countHybrids,
                        ),
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Captive and cultivated'),
                      subtitle: const Text('Pets, zoo animals, and planted or garden plants'),
                      value: rules.countCaptive,
                      onChanged: (on) => count(
                        CountingRules(
                          countHeardOnly: rules.countHeardOnly,
                          countCaptive: on,
                          countHybrids: rules.countHybrids,
                        ),
                      ),
                    ),
                    SwitchListTile(
                      title: const Text('Hybrids'),
                      subtitle: const _WithName(
                        'Mentha × piperita',
                        before: 'A hybrid such as ',
                        after: ' as a species',
                      ),
                      value: rules.countHybrids,
                      onChanged: (on) => count(
                        CountingRules(
                          countHeardOnly: rules.countHeardOnly,
                          countCaptive: rules.countCaptive,
                          countHybrids: on,
                        ),
                      ),
                    ),
                  ],
                ),
                _Section(
                  title: 'Theme',
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: Insets.screen,
                        vertical: Insets.sm,
                      ),
                      child: SegmentedButton<ThemePreference>(
                        segments: const [
                          ButtonSegment(value: ThemePreference.system, label: Text('System')),
                          ButtonSegment(value: ThemePreference.light, label: Text('Light')),
                          ButtonSegment(value: ThemePreference.dark, label: Text('Dark')),
                        ],
                        selected: {settings.theme},
                        showSelectedIcon: false,
                        onSelectionChanged: (choice) =>
                            save(settings.copyWith(theme: choice.single)),
                      ),
                    ),
                  ],
                ),
                _Section(
                  title: 'Your data',
                  footer:
                      'Lifer keeps everything on this phone. Back up now and then, and before '
                      'you change phones.',
                  children: [
                    _ActionTile(
                      title: 'Export a spreadsheet',
                      subtitle: 'Every sighting as CSV, with Darwin Core columns',
                      onTap: () => unawaited(_exportCsv(context, ref)),
                    ),
                    _ActionTile(
                      title: 'Back up',
                      subtitle: 'Everything in one file, to restore on any phone',
                      onTap: () => unawaited(_backUp(context, ref)),
                    ),
                    _ActionTile(
                      title: 'Restore a backup',
                      subtitle: 'Adds the sightings from a Lifer backup',
                      onTap: () => unawaited(_restore(context, ref)),
                    ),
                  ],
                ),
                const _Section(title: 'Taxonomy', children: [_TaxonomyTile()]),
                _Section(
                  title: 'About',
                  children: [
                    _ActionTile(
                      title: 'Sources and credits',
                      opensPage: true,
                      onTap: () => unawaited(context.push(Routes.credits)),
                    ),
                    const ListTile(title: Text('Version'), trailing: Text(AppConfig.version)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------- names

Future<void> _chooseRegion(BuildContext context, WidgetRef ref, AppSettings settings) async {
  final region = await _choose(
    context,
    title: 'Region',
    options: regions,
    current: settings.region,
    label: (r) => r.name,
  );
  if (region == null || region.placeId == settings.regionPlaceId || !context.mounted) return;
  await _changeNames(ref, settings.copyWith(regionPlaceId: () => region.placeId));
}

Future<void> _chooseLanguage(BuildContext context, WidgetRef ref, AppSettings settings) async {
  final language = await _choose(
    context,
    title: 'Language of common names',
    options: nameLanguages,
    current: settings.language,
    label: (l) => l.name,
  );
  if (language == null || language.locale == settings.nameLocale || !context.mounted) return;
  await _changeNames(ref, settings.copyWith(nameLocale: language.locale));
}

/// Saves new name settings, then refreshes the names of everything on your
/// list; other species catch up as you next open them.
Future<void> _changeNames(WidgetRef ref, AppSettings next) async {
  final settings = ref.read(settingsRepositoryProvider);
  final taxa = ref.read(taxonRepositoryProvider);
  final sync = ref.read(taxonomySyncProvider.notifier);
  await settings.save(next);
  await taxa.markNamesStale();
  unawaited(
    sync.run(
      names: NamePreferences(locale: next.nameLocale, placeId: next.regionPlaceId),
    ),
  );
}

/// One choice from [options] in a dialog, or null if you close it.
Future<T?> _choose<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required T current,
  required String Function(T) label,
}) {
  return showDialog<T>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(title),
      children: [
        RadioGroup<T>(
          groupValue: current,
          onChanged: (choice) => Navigator.of(context).pop(choice),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final option in options)
                RadioListTile<T>(value: option, title: Text(label(option))),
            ],
          ),
        ),
      ],
    ),
  );
}

// -------------------------------------------------------------------- data

String _today(WidgetRef ref) {
  final now = ref.read(clockProvider)();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${now.year}-${two(now.month)}-${two(now.day)}';
}

Future<void> _exportCsv(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final backup = ref.read(backupServiceProvider);
  final files = ref.read(filesProvider);
  final name = 'lifer-sightings-${_today(ref)}.csv';
  try {
    await files.share(name: name, mimeType: 'text/csv', contents: await backup.exportCsv());
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text("Couldn't export your sightings: $error")));
  }
}

Future<void> _backUp(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final backup = ref.read(backupServiceProvider);
  final files = ref.read(filesProvider);
  final name = 'lifer-backup-${_today(ref)}.json';
  try {
    final json = jsonEncode(await backup.exportJson());
    await files.share(name: name, mimeType: 'application/json', contents: json);
  } on Object catch (error) {
    messenger.showSnackBar(SnackBar(content: Text("Couldn't make the backup: $error")));
  }
}

Future<void> _restore(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final backup = ref.read(backupServiceProvider);
  final files = ref.read(filesProvider);
  void say(String message) => messenger.showSnackBar(SnackBar(content: Text(message)));

  final List<int>? bytes;
  try {
    bytes = await files.pick(title: 'Choose a Lifer backup');
  } on Object catch (error) {
    say("Couldn't open the file: $error");
    return;
  }
  if (bytes == null || !context.mounted) return;

  final Map<String, dynamic> json;
  final BackupSummary summary;
  try {
    final decoded = jsonDecode(utf8.decode(bytes));
    summary = BackupService.describe(decoded);
    json = decoded as Map<String, dynamic>;
  } on BackupFormatException catch (problem) {
    say(problem.message);
    return;
  } on Object {
    say("This file isn't a Lifer backup.");
    return;
  }

  final saved = summary.exportedAt;
  final lists = summary.checklists;
  final holds = [
    _count(summary.sightings, 'sighting'),
    if (lists > 0) _count(lists, 'checklist'),
  ].join(' and ');
  final when = saved == null ? '' : ', saved on ${Format.date(saved)}';
  final relist = lists == 0
      ? ''
      : 'Checklists come back without their species: open each one to download them again. ';
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Restore this backup?'),
      content: Text(
        'It holds $holds$when. They join the sightings on this phone, keeping the newer '
        'copy of any that are in both. $relist'
        'Your settings are replaced by the ones in the backup.',
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
        TextButton(onPressed: () => Navigator.of(context).pop(true), child: const Text('Restore')),
      ],
    ),
  );
  if (confirmed != true) return;

  try {
    final result = await backup.importJson(json);
    final restored = [
      if (result.sightings > 0) _count(result.sightings, 'sighting'),
      if (result.checklists > 0) _count(result.checklists, 'checklist'),
    ];
    say(
      restored.isEmpty
          ? 'Nothing new to restore: this phone already has everything in it.'
          : 'Restored ${restored.join(' and ')}.',
    );
  } on Object catch (error) {
    say("Couldn't restore the backup: $error");
  }
}

// ----------------------------------------------------------------- widgets

/// A titled group of settings: ruled rows, then a note on what they do.
class _Section extends StatelessWidget {
  const new({required this.title, required this.children, this.footer});

  final String title;
  final List<Widget> children;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final text = context.textStyles;
    final colors = context.colors;
    return Padding(
      padding: const EdgeInsets.only(bottom: Insets.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Insets.screen, 0, Insets.screen, Insets.xs),
            child: Semantics(header: true, child: Text(title, style: text.titleLarge)),
          ),
          RuledList(top: true, bottom: true, children: children),
          if (footer case final footer?)
            Padding(
              padding: const EdgeInsets.fromLTRB(Insets.screen, Insets.xs, Insets.screen, 0),
              child: Text(footer, style: text.bodySmall?.copyWith(color: colors.muted)),
            ),
        ],
      ),
    );
  }
}

/// A line with a scientific name in it, set in italics as everywhere else.
class _WithName extends StatelessWidget {
  const new(this.name, {this.before = '', this.after = ''});

  final String name;
  final String before;
  final String after;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: before),
          TextSpan(
            text: name,
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
          TextSpan(text: after),
        ],
      ),
    );
  }
}

/// A setting with its current value on the right; tapping offers the others.
class _ChoiceTile extends StatelessWidget {
  const new({required this.title, required this.value, required this.onTap});

  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    if (!context.isAndroid) {
      return ListTile(title: Text(title), trailing: Text(value), onTap: onTap);
    }
    // Keep a long region or language readable at larger text sizes.
    return ListTile(
      onTap: onTap,
      title: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: Insets.sm,
        children: [
          Text(title),
          Text(value, style: Theme.of(context).listTileTheme.leadingAndTrailingTextStyle),
        ],
      ),
    );
  }
}

/// Something to do, such as an export, or another page to open.
class _ActionTile extends StatelessWidget {
  const new({required this.title, required this.onTap, this.subtitle, this.opensPage = false});

  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  /// Adds a chevron, for rows that lead to another screen.
  final bool opensPage;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: opensPage ? Icon(Icons.chevron_right, color: context.colors.muted) : null,
      onTap: onTap,
    );
  }
}

/// When your list was last checked for renames and splits, and how many
/// changes wait for you.
class _TaxonomyTile extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sync = ref.watch(taxonomySyncProvider);
    final last = ref.watch(lastTaxonomyCheckProvider).value;
    final open = ref.watch(openReviewCountProvider).value ?? 0;
    final now = ref.watch(clockProvider)();
    final status = switch ((sync, last)) {
      (TaxonomySyncState(running: true), _) => 'Checking now…',
      (TaxonomySyncState(error: _?), _) => "Couldn't check just now",
      (_, null) => 'Not checked yet',
      (_, final at?) => 'Checked ${Format.relativeDay(at, now: now)}',
    };
    final colors = context.colors;
    return ListTile(
      title: const Text('Taxonomy updates'),
      subtitle: Text.rich(
        TextSpan(
          text: status,
          children: [
            if (open > 0)
              TextSpan(
                text: ', $open waiting for you',
                style: TextStyle(color: colors.ink, fontWeight: FontWeight.w600),
              ),
          ],
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: colors.muted),
      onTap: () => unawaited(context.push(Routes.updates)),
    );
  }
}

/// "1 sighting", "1,204 sightings".
String _count(int n, String noun) => '${Format.count(n)} $noun${n == 1 ? '' : 's'}';
