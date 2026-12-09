import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:lifer/app/app.dart';
import 'package:lifer/app/providers.dart';
import 'package:lifer/app/router.dart';
import 'package:lifer/app/widgets/remote_photo.dart';
import 'package:lifer/data/db/database.dart';

import 'fakes.dart';

/// A widget test of the whole app, started at [location] once [seed] has
/// filled its database.
void testApp(
  String description,
  Future<void> Function(TestApp app) body, {
  String location = '/',
  Future<void> Function(LiferDatabase db)? seed,
}) {
  testWidgets(description, (tester) async {
    final app = await TestApp.start(tester, location: location, seed: seed);
    await body(app);
    // Inside the test, while fake time still runs: a failed test skips this,
    // and leaves the database for the garbage collector.
    await app.shutdown();
  });
}

/// The whole app on a phone-sized screen, with an in-memory database and
/// the network answered from the recorded fixtures.
class TestApp {
  new _(this.tester, this.container, this.db, this.adapter);

  final WidgetTester tester;
  final ProviderContainer container;
  final LiferDatabase db;
  final FakeAdapter adapter;

  GoRouter get router => container.read(routerProvider);

  static Future<TestApp> start(
    WidgetTester tester, {
    String location = '/',
    Future<void> Function(LiferDatabase db)? seed,
    List<String> fixtures = allFixtures,
  }) async {
    // An iPhone 15: 393 × 852 points.
    tester.view
      ..physicalSize = const Size(1179, 2556)
      ..devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final db = memoryDatabase();
    if (seed != null) await seed(db);

    final adapter = FakeAdapter.fixtures(fixtures);
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(db),
        httpClientProvider.overrideWithValue(fakeDio(adapter)),
        networkPhotosProvider.overrideWithValue(false),
      ],
      retry: (retryCount, error) => null,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const LiferApp()),
    );
    if (location != '/') container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
    return TestApp._(tester, container, db, adapter);
  }

  /// Unmounts the app, disposes its providers and closes the database.
  ///
  /// Call it from the test body: closing finishes on the test's fake clock,
  /// which stops when the test ends.
  Future<void> shutdown() async {
    await tester.pumpWidget(const SizedBox.shrink());
    container.dispose();
    var closed = false;
    unawaited(db.close().then((_) => closed = true));
    for (var tick = 0; !closed; tick++) {
      if (tick == 20) fail('The database did not close. Is a query stream still listened to?');
      await tester.pump();
    }
  }

  /// Goes to [location] and waits for the screen to settle.
  Future<void> go(String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  /// Scrolls the screen's main list until [finder] is in view.
  Future<void> scrollTo(Finder finder) async {
    await tester.scrollUntilVisible(finder, 200, scrollable: _mainList);
    await tester.pumpAndSettle();
  }

  /// Taps [finder], scrolling the screen's main list to it first.
  Future<void> tap(Finder finder) async {
    await scrollTo(finder);
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Types into the screen's [index]th text field and waits out any
  /// debounce.
  Future<void> type(String text, {int index = 0}) async {
    await tester.enterText(find.byType(EditableText).at(index), text);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  /// The outermost list on the screen that scrolls down.
  static Finder get _mainList =>
      find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;
}
