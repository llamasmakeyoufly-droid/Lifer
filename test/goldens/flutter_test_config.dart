import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/goldens.dart';

/// Screenshot tests compare with [ShadeTolerantComparator].
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (goldenFileComparator case final LocalFileComparator local) {
    goldenFileComparator = ShadeTolerantComparator(local.basedir.resolve('screens_test.dart'));
  }
  await testMain();
}
