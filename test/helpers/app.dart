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

import 'checklists.dart';
import 'fakes.dart';

/// A widget test of the whole app, started at [location] once [seed] has
/// filled its database.
void testApp(
  String description,
  Future<void> Function(TestApp app) body, {
  String location = '/',
  Future<void> Function(LiferDatabase db)? seed,
  double pixelRatio = 3,
}) {
  testWidgets(description, (tester) async {
    final app = await TestApp.start(tester, location: location, seed: seed, pixelRatio: pixelRatio);
    await body(app);
    // Inside the test, while fake time still runs: a failed test skips this,
    // and leaves the database for the garbage collector.
    await app.shutdown();
  });
}

/// The whole app on a phone-sized screen, with an in-memory database, the
/// network answered from the recorded fixtures and the clock stopped at noon
/// on 9 December 2026.
class TestApp {
  new _(this.tester, this.container, this.db, this.adapter, this.clock, this.files, this.locator);

  final WidgetTester tester;
  final ProviderContainer container;
  final LiferDatabase db;
  final FakeAdapter adapter;

  /// What the app thinks the time is. Move it with [FakeClock.now].
  final FakeClock clock;

  /// What the app shared, and the file it gets when it asks for one.
  final FakeFiles files;

  /// Where the phone is: Norwich, until a test moves it.
  final FakeLocator locator;

  GoRouter get router => container.read(routerProvider);

  static Future<TestApp> start(
    WidgetTester tester, {
    String location = '/',
    Future<void> Function(LiferDatabase db)? seed,
    List<String> fixtures = allFixtures,
    bool enableCachedPhotos = false,
    double pixelRatio = 3,
  }) async {
    // An iPhone 15: 393 × 852 points.
    tester.view
      ..physicalSize = const Size(393, 852) * pixelRatio
      ..devicePixelRatio = pixelRatio;
    addTearDown(tester.view.reset);

    final db = memoryDatabase();
    // Seeding runs in real time: a seed may call the fake API, and Dio runs
    // each step of a request on a timer, which fake time never fires.
    if (seed != null) await tester.runAsync(() => seed(db));

    final adapter = FakeAdapter.fixtures(fixtures);
    final clock = FakeClock(DateTime(2026, 12, 9, 12));
    final files = FakeFiles();
    final locator = FakeLocator();
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(clock.call),
        databaseProvider.overrideWithValue(db),
        httpClientProvider.overrideWithValue(fakeDio(adapter)),
        networkPhotosProvider.overrideWithValue(enableCachedPhotos),
        autoTaxonomyRefreshProvider.overrideWithValue(false),
        filesProvider.overrideWithValue(files),
        locatorProvider.overrideWithValue(locator),
      ],
      retry: (retryCount, error) => null,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(container: container, child: const LiferApp()),
    );
    if (location != '/') container.read(routerProvider).go(location);
    await tester.pumpAndSettle();
    return TestApp._(tester, container, db, adapter, clock, files, locator);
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
