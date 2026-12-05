import 'package:chess/chess.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mosaic/src/api_client.dart';
import 'package:mosaic/src/app.dart';

void main() {
  test('chess engine accepts legal moves and rejects illegal moves', () {
    final game = Chess();
    expect(game.move({'from': 'e2', 'to': 'e4'}), isTrue);
    expect(game.move({'from': 'e7', 'to': 'e5'}), isTrue);
    expect(game.move({'from': 'e4', 'to': 'e6'}), isFalse);
    expect(game.getHistory(), ['e4', 'e5']);
  });

  testWidgets('sign-in screen presents MOSAIC auth options', (tester) async {
    await tester.pumpWidget(signInTestApp());

    expect(find.text('MOSAIC'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
  });
}

Widget signInTestApp() => MaterialApp(
      theme: ThemeData.dark(),
      home: SignInScreen(api: ApiClient(), onSignedIn: ({required guest}) {}),
    );
