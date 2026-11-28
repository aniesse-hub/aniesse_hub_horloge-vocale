import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aniesse_hub/app.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('affiche l’horloge vocale en français', (tester) async {
    await tester.pumpWidget(const AniesseHubApp(showAds: false));
    await tester.pumpAndSettle();

    expect(find.text('Votre temps, tout simplement'), findsOneWidget);
    expect(find.text('Écouter l’heure'), findsOneWidget);
    expect(find.byType(Switch), findsOneWidget);
  });

  testWidgets('permet de choisir et mémorise la langue anglaise', (
    tester,
  ) async {
    await tester.pumpWidget(const AniesseHubApp(showAds: false));
    await tester.pumpAndSettle();

    await tester.tap(find.text('EN'));
    await tester.pumpAndSettle();

    expect(find.text('Your time, simply'), findsOneWidget);
    expect(find.text('Speak the time'), findsOneWidget);
    expect(
      SharedPreferences.getInstance().then(
        (preferences) => preferences.getString('app_language'),
      ),
      completion('english'),
    );
  });

  testWidgets('permet d’activer l’annonce horaire', (tester) async {
    await tester.pumpWidget(const AniesseHubApp(showAds: false));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    expect(
      SharedPreferences.getInstance().then(
        (preferences) => preferences.getBool('hourly_announcement'),
      ),
      completion(true),
    );
  });
}
