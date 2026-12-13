import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/data/repositories/checklist_repository.dart';
import 'package:lifer/data/sources/inaturalist/inat_models.dart';
import 'package:lifer/domain/checklist_groups.dart';
import 'package:meta/meta.dart';

/// Your checklists with their numbers, newest first.
final checklistSummariesProvider = StreamProvider<List<ChecklistSummary>>(
  (ref) => ref.watch(checklistRepositoryProvider).watchSummaries(ref.watch(countingRulesProvider)),
);

/// A checklist with its species and what you have seen of them; null once
/// it is deleted.
final StreamProviderFamily<ChecklistView?, String> checklistViewProvider = StreamProvider
    .autoDispose
    .family<ChecklistView?, String>(
      (ref, id) =>
          ref.watch(checklistRepositoryProvider).watchView(id, ref.watch(countingRulesProvider)),
    );

/// A checklist download that is running, or that failed.
@immutable
class ChecklistDownload {
  const new({this.progress, this.error});

  /// How far it has got; null before the first page or after a failure.
  final ChecklistProgress? progress;

  /// Why it failed.
  final Object? error;

  bool get running => error == null;
}

/// Downloads of checklists, by checklist ID. They carry on when you leave
/// the screen that started them.
class ChecklistDownloads extends Notifier<Map<String, ChecklistDownload>> {
  @override
  Map<String, ChecklistDownload> build() => const {};

  /// Saves a checklist of [group] in [place] once the place's boundary has
  /// arrived, starts downloading its species, and returns its ID.
  Future<String> create({
    required INatPlace place,
    required ChecklistGroup group,
    String? name,
  }) async {
    final id = await ref
        .read(checklistRepositoryProvider)
        .add(place: place, group: group, name: name);
    unawaited(download(id));
    return id;
  }

  /// Downloads the checklist's species, for a new list, one that failed, or
  /// to bring one up to date. Does nothing while it is already downloading.
  Future<void> download(String id) async {
    if (state[id]?.running ?? false) return;
    _set(id, const ChecklistDownload());
    try {
      await ref
          .read(checklistRepositoryProvider)
          .download(
            id,
            names: ref.read(namePreferencesProvider),
            onProgress: (progress) => _set(id, ChecklistDownload(progress: progress)),
          );
      _set(id, null);
    } on Object catch (error) {
      _set(id, ChecklistDownload(error: error));
    }
  }

  /// Brings this month's numbers up to date and looks for photos of species
  /// without one, when a checklist is opened. Quietly gives up offline.
  Future<void> freshen(String id) async {
    if (state.containsKey(id)) return;
    final checklists = ref.read(checklistRepositoryProvider);
    try {
      await checklists.refreshSeason(id);
      await checklists.findPhotos(id, limit: 90);
    } on Object {
      // Tried again next time the list is opened.
    }
  }

  /// Forgets a failed download, such as when its checklist is deleted.
  void dismiss(String id) {
    if (state[id]?.running ?? true) return;
    _set(id, null);
  }

  void _set(String id, ChecklistDownload? download) {
    if (!ref.mounted) return;
    state = {
      for (final MapEntry(:key, :value) in state.entries)
        if (key != id) key: value,
      id: ?download,
    };
  }
}

final checklistDownloadsProvider =
    NotifierProvider<ChecklistDownloads, Map<String, ChecklistDownload>>(ChecklistDownloads.new);
