// Testy klikają wersję demo, więc nie potrzebują Supabase:
// flutter test --dart-define=DEMO=true
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nav_bars/config.dart';
import 'package:nav_bars/demo/demo_service.dart';
import 'package:nav_bars/main.dart';
import 'package:nav_bars/screens/routes.dart';
import 'package:shared_preferences/shared_preferences.dart';

final demo = DemoService.instance;

Future<void> openApp(WidgetTester tester, {bool loggedIn = true}) async {
  tester.view.physicalSize = const Size(430, 1000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({});
  DemoService.reactionDelay = Duration.zero;
  await demo.load();
  if (loggedIn) await demo.signIn(DemoService.email, DemoService.password);
  await tester.pumpWidget(MainApp(initialRoute: loggedIn ? AppRoutes.home : AppRoutes.login));
  final app = tester.element(find.byType(Navigator).first);
  MainApp.setLocale(app, const Locale('pl'));
  await settle(tester);
}

/// pumpAndSettle nie nadaje się do ekranów z animowanym wskaźnikiem ładowania.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Finder card(String title) => find.ancestor(of: find.text(title), matching: find.byType(Dismissible));

void main() {
  setUpAll(() => expect(AppConfig.isDemo, isTrue, reason: 'Dodaj --dart-define=DEMO=true'));

  testWidgets('logowanie: puste pola, złe hasło, wejście do aplikacji', (tester) async {
    await openApp(tester, loggedIn: false);
    await tester.tap(find.widgetWithText(FilledButton, 'Zaloguj'));
    await settle(tester);
    expect(find.text('Email jest wymagany'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, DemoService.email);
    await tester.enterText(find.byType(TextFormField).last, 'zle-haslo');
    await tester.tap(find.widgetWithText(FilledButton, 'Zaloguj'));
    await settle(tester);
    expect(find.text('Nieprawidłowy email lub hasło'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).last, DemoService.password);
    await tester.tap(find.widgetWithText(FilledButton, 'Zaloguj'));
    await settle(tester);
    expect(find.text('Ekran główny'), findsOneWidget);
  });

  testWidgets('motyw i język działają przed zalogowaniem', (tester) async {
    await openApp(tester, loggedIn: false);

    Future<void> check() async {
      await tester.tap(find.byIcon(Icons.light_mode));
      await settle(tester);
      expect(find.byIcon(Icons.dark_mode), findsOneWidget);
      await tester.tap(find.byIcon(Icons.dark_mode));
      await settle(tester);

      await tester.tap(find.text('EN'));
      await settle(tester);
      expect(find.textContaining('Zaloguj'), findsNothing);
      await tester.tap(find.text('PL'));
      await settle(tester);
    }

    void expectNoOverlap() {
      final logo = tester.getRect(find.byIcon(Icons.rocket_launch_rounded));
      final toggle = tester.getRect(find.widgetWithIcon(IconButton, Icons.light_mode));
      expect(toggle.bottom, lessThan(logo.top));
    }

    // Niski ekran telefonu, na którym logo wchodziło pod przełączniki.
    tester.view.physicalSize = const Size(390, 760);
    await settle(tester);
    expectNoOverlap();

    await check();
    Navigator.pushNamed(tester.element(find.byType(Scaffold).first), AppRoutes.register);
    await settle(tester);
    await check();
  });

  testWidgets('nowy post pojawia się na górze i dostaje polubienie', (tester) async {
    await openApp(tester);
    await tester.tap(find.byType(FloatingActionButton));
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Lądowanie udane');
    await tester.tap(find.widgetWithText(FilledButton, 'Dodaj'));
    await settle(tester);
    expect(find.text('Lądowanie udane'), findsOneWidget);
    expect(find.descendant(of: card('Lądowanie udane'), matching: find.text('1')), findsOneWidget);
  });

  testWidgets('anulowane usunięcie zostawia post, potwierdzone go usuwa', (tester) async {
    await openApp(tester);
    const title = 'Pierwszy post z orbity';
    await tester.ensureVisible(find.text(title, skipOffstage: false));
    await settle(tester);

    await tester.drag(card(title), const Offset(-420, 0));
    await settle(tester);
    await tester.tap(find.text('Anuluj'));
    await settle(tester);
    expect(find.text(title), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.drag(card(title), const Offset(-420, 0));
    await settle(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Usuń'));
    await settle(tester);
    expect(find.text(title), findsNothing);
  });

  testWidgets('cudzego posta nie da się usunąć', (tester) async {
    await openApp(tester);
    final other = tester.widget<Dismissible>(card('Mgławica nad miastem'));
    expect(other.direction, DismissDirection.none);
  });

  testWidgets('polubienie można cofnąć', (tester) async {
    await openApp(tester);
    final heart = find.descendant(
      of: card('Mgławica nad miastem'),
      matching: find.byIcon(Icons.favorite_rounded),
    );
    expect(heart, findsOneWidget);
    await tester.tap(heart);
    await settle(tester);
    expect(heart, findsNothing);
  });

  testWidgets('ustawienia: język, hasło i wylogowanie', (tester) async {
    await openApp(tester);
    await tester.tap(find.byIcon(Icons.settings_rounded));
    await settle(tester);

    await tester.tap(find.text('Hasło i zabezpieczenia'));
    await settle(tester);
    await tester.enterText(find.byType(TextField), '123');
    await tester.tap(find.text('OK'));
    await settle(tester);
    expect(find.text('Hasło musi mieć co najmniej 6 znaków'), findsOneWidget);
    await tester.tap(find.text('Anuluj'));
    await settle(tester);

    await tester.tap(find.text('Język'));
    await settle(tester);
    await tester.tap(find.text('English'));
    await settle(tester);
    expect(find.text('Account settings'), findsOneWidget);

    await tester.tap(find.text('Log out'));
    await settle(tester);
    expect(find.widgetWithText(FilledButton, 'Login'), findsOneWidget);
    expect(demo.currentUser, isNull);
  });

  test('dane demo przetrwają ponowne uruchomienie', () async {
    SharedPreferences.setMockInitialValues({});
    await demo.load();
    await demo.signIn(DemoService.email, DemoService.password);
    await demo.updateProfile(displayName: 'Ksenon');
    await demo.load();
    expect(demo.currentUser?.userMetadata?['display_name'], 'Ksenon');
  });
}
