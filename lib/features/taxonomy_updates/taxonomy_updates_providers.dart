import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/data/db/database.dart';

/// Taxonomy changes waiting for you to choose (splits and retirements).
final openReviewCountProvider = StreamProvider<int>(
  (ref) => ref.watch(taxonomyRefresherProvider).watchOpenReviewCount(),
);

/// Every taxonomy change, newest first.
final taxonomyChangesProvider = StreamProvider<List<TaxonomyChangeRow>>(
  (ref) => ref.watch(taxonomyRefresherProvider).watchChanges(),
);
