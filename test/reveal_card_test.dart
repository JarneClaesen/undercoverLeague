import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:undercoverleague/theme/app_theme.dart';
import 'package:undercoverleague/widgets/reveal_card.dart';

Widget _host(Widget child) => MaterialApp(
      theme: hextechTheme(),
      home: Scaffold(body: Center(child: child)),
    );

void main() {
  testWidgets('the card starts face-down, showing nothing but the invitation', (tester) async {
    await tester.pumpWidget(_host(
      const RevealCard(
        role: 'Civilian',
        word: 'Ahri',
        icon: 'assets/default_icon.jpg',
        isChampion: true,
      ),
    ));
    await tester.pump();

    expect(find.text('HOLD TO REVEAL'), findsOneWidget);
    expect(find.text('Ahri'), findsNothing);

    // Let the one-shot "press me" shimmer finish so no timer outlives the test.
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('pressing flips it up and reports the reveal; releasing hides it again',
      (tester) async {
    var revealed = 0;
    await tester.pumpWidget(_host(
      RevealCard(
        role: 'Civilian',
        word: 'Ahri',
        icon: 'assets/default_icon.jpg',
        isChampion: true,
        onRevealed: () => revealed++,
      ),
    ));
    await tester.pump();

    final gesture = await tester.startGesture(tester.getCenter(find.byType(RevealCard)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(revealed, 1);
    expect(find.text('Ahri'), findsOneWidget);
    expect(find.text('HOLD TO REVEAL'), findsNothing);

    await gesture.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Ahri'), findsNothing);
    expect(find.text('HOLD TO REVEAL'), findsOneWidget);
    // The invitation only fires once, however many times the card is peeked.
    expect(revealed, 1);
  });

  testWidgets('a non-peekable card that starts revealed shows the word immediately',
      (tester) async {
    await tester.pumpWidget(_host(
      const RevealCard(
        role: 'Civilian',
        word: 'Ahri',
        icon: 'assets/default_icon.jpg',
        isChampion: true,
        peekable: false,
        initiallyRevealed: true,
      ),
    ));
    await tester.pump();

    expect(find.text('Ahri'), findsOneWidget);
    expect(find.text('YOUR CHAMPION'), findsOneWidget);
    expect(find.text('HOLD TO REVEAL'), findsNothing);
  });

  testWidgets('the eyebrow names the pack the word came from', (tester) async {
    await tester.pumpWidget(_host(
      const RevealCard(
        role: 'Civilian',
        word: 'Charm (Ahri)',
        icon: 'assets/default_icon.jpg',
        isChampion: false,
        pack: 'abilities',
        peekable: false,
        initiallyRevealed: true,
      ),
    ));
    await tester.pump();

    expect(find.text('YOUR ABILITY'), findsOneWidget);
    expect(find.text('YOUR ITEM'), findsNothing);
  });

  testWidgets('the Undercover face never names a word', (tester) async {
    await tester.pumpWidget(_host(
      const RevealCard(
        role: 'Undercover',
        word: '',
        icon: 'assets/default_icon.jpg',
        isChampion: true,
        peekable: false,
        initiallyRevealed: true,
      ),
    ));
    await tester.pump();

    expect(find.text('UNDERCOVER'), findsOneWidget);
    expect(find.text('You have no word.'), findsOneWidget);
  });

  testWidgets('an Undercover holding a decoy sees it as a card, marked as theirs', (tester) async {
    await tester.pumpWidget(_host(
      const RevealCard(
        role: 'Undercover',
        word: 'Sona',
        icon: 'assets/default_icon.jpg',
        isChampion: true,
        peekable: false,
        initiallyRevealed: true,
      ),
    ));
    await tester.pump();

    expect(find.text('Sona'), findsOneWidget);
    expect(find.text('UNDERCOVER'), findsOneWidget);
    expect(find.text('CIVILIAN'), findsNothing);
  });

  testWidgets('Mr. White has a face of his own', (tester) async {
    await tester.pumpWidget(_host(
      const RevealCard(
        role: 'MrWhite',
        word: '',
        icon: 'assets/default_icon.jpg',
        isChampion: true,
        peekable: false,
        initiallyRevealed: true,
      ),
    ));
    await tester.pump();

    expect(find.text('MR. WHITE'), findsOneWidget);
    expect(find.text('SPECTATING'), findsNothing);
  });

  testWidgets('draws both faces once, nearly invisible, before the first press', (tester) async {
    await tester.pumpWidget(_host(
      const RevealCard(role: 'Undercover', word: '', icon: '', isChampion: false),
    ));
    await tester.pump();
    expect(find.text('UNDERCOVER'), findsNothing);

    // The warm-up waits for the phase transition to finish.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('UNDERCOVER'), findsNothing);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('UNDERCOVER'), findsOneWidget);
    expect(find.text('HOLD TO REVEAL'), findsNWidgets(2));

    // One frame only.
    await tester.pump();
    expect(find.text('UNDERCOVER'), findsNothing);
    expect(find.text('HOLD TO REVEAL'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('reports the reveal once the flip settles, not halfway through it', (tester) async {
    var revealed = 0;
    await tester.pumpWidget(_host(
      RevealCard(role: 'Undercover', word: '', icon: '', isChampion: false, onRevealed: () => revealed++),
    ));
    await tester.pump();

    final gesture = await tester.startGesture(tester.getCenter(find.byType(RevealCard)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('UNDERCOVER'), findsOneWidget, reason: 'past halfway, the front is up');
    expect(revealed, 0);

    await tester.pump(const Duration(milliseconds: 300));
    expect(revealed, 1);

    await gesture.up();
    await tester.pump(const Duration(seconds: 2));
    expect(revealed, 1);
  });
}
