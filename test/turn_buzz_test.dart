import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:undercoverleague/screens/round_screen.dart';
import 'package:undercoverleague/services/turn_buzz.dart';
import 'package:undercoverleague/theme/app_theme.dart';

const _order = ['Ahri', 'Braum', 'Caitlyn'];

Widget _round(String me, int index) => MaterialApp(
      theme: hextechTheme(),
      home: Scaffold(
        body: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: RoundScreen(
            currentPlayer: _order[index],
            currentPlayerIndex: index,
            isCurrentPlayer: _order[index] == me,
            roundOrder: _order,
            playerName: me,
            round: 1,
          ),
        ),
      ),
    );

void main() {
  late int buzzes;

  setUp(() {
    buzzes = 0;
    TurnBuzz.debugOnBuzz = () => buzzes++;
  });
  tearDown(() => TurnBuzz.debugOnBuzz = null);

  testWidgets('the first speaker of a round is buzzed when the round opens', (tester) async {
    await tester.pumpWidget(_round('Ahri', 0));
    await tester.pump();
    expect(buzzes, 1);
  });

  testWidgets('buzzes once when the turn passes to you, not for others', (tester) async {
    await tester.pumpWidget(_round('Braum', 0));
    await tester.pump();
    expect(buzzes, 0);

    await tester.pumpWidget(_round('Braum', 1));
    await tester.pump();
    expect(buzzes, 1);

    // A rebuild during your own turn is not news.
    await tester.pumpWidget(_round('Braum', 1));
    await tester.pump();
    expect(buzzes, 1);

    await tester.pumpWidget(_round('Braum', 2));
    await tester.pump();
    expect(buzzes, 1);
  });
}
