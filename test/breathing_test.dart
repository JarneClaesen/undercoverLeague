import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:undercoverleague/theme/app_theme.dart';
import 'package:undercoverleague/widgets/breathing.dart';
import 'package:undercoverleague/widgets/lobby_open_seat.dart';
import 'package:undercoverleague/widgets/status_notice.dart';

Widget _host(Widget child, {bool reduced = false}) => MaterialApp(
      theme: hextechTheme(),
      home: Scaffold(
        body: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: reduced),
            child: Column(children: [child]),
          ),
        ),
      ),
    );

double _opacity(WidgetTester tester) => tester
    .widget<FadeTransition>(find.descendant(of: find.byType(Breathing), matching: find.byType(FadeTransition)).first)
    .opacity
    .value;

void main() {
  late DateTime start;

  setUp(() => start = DateTime.now());
  tearDown(() => AmbientClock.instance.debugElapsedMs = null);

  void useFakeClock(WidgetTester tester) => AmbientClock.instance.debugElapsedMs =
      () => tester.binding.clock.now().difference(start).inMilliseconds;

  testWidgets('loops at the ambient rate instead of every vsync', (tester) async {
    start = tester.binding.clock.now();
    useFakeClock(tester);
    await tester.pumpWidget(_host(const StatusNotice(message: 'Waiting…', pulse: true)));

    // Two seconds of 60 Hz vsyncs.
    var changes = 0;
    var vsyncRequests = 0;
    var last = _opacity(tester);
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(microseconds: 16667));
      if (tester.binding.hasScheduledFrame) vsyncRequests++;
      final now = _opacity(tester);
      if (now != last) changes++;
      last = now;
    }

    // It keeps breathing (a 20 Hz clock over 2 s is ~40 updates) ...
    expect(changes, inInclusiveRange(35, 41));
    // ... and nothing asks for the next vsync in between, unlike a controller.
    expect(vsyncRequests, 0);
    expect(AmbientClock.instance.isTicking, isTrue);
  });

  testWidgets('the clock stops once nothing breathes', (tester) async {
    await tester.pumpWidget(_host(const LobbyOpenSeat()));
    expect(AmbientClock.instance.isTicking, isTrue);

    await tester.pumpWidget(_host(const SizedBox()));
    expect(AmbientClock.instance.isTicking, isFalse);
  });

  testWidgets('sits still under reduced motion', (tester) async {
    await tester.pumpWidget(_host(const LobbyOpenSeat(), reduced: true));
    expect(_opacity(tester), 0.7);
    expect(AmbientClock.instance.isTicking, isFalse);
  });

  testWidgets('pauses while a dialog covers its screen', (tester) async {
    await tester.pumpWidget(_host(const StatusNotice(message: 'Waiting…', pulse: true)));
    expect(AmbientClock.instance.isTicking, isTrue);

    final context = tester.element(find.byType(Breathing));
    unawaited(showGeneralDialog<void>(
      context: context,
      pageBuilder: (_, _, _) => const SizedBox(),
      transitionDuration: Duration.zero,
    ));
    await tester.pump();
    expect(AmbientClock.instance.isTicking, isFalse);
    expect(_opacity(tester), 1);

    Navigator.of(context).pop();
    await tester.pump();
    expect(AmbientClock.instance.isTicking, isTrue);
  });
}
