import 'package:book_store/main.dart';
import 'package:book_store/themes/theme_manager.dart';
import 'package:book_store/view/screens/get_started.dart';
import 'package:book_store/view/screens/home.dart';
import 'package:book_store/view/screens/login.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  Future<void> startApp(WidgetTester tester, Size size) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ChangeNotifierProvider(
      create: (_) => ThemeManager(),
      child: const MyApp(),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('readers can finish onboarding on a narrow phone',
      (tester) async {
    await startApp(tester, const Size(360, 700));
    expect(find.text('Discover your next favourite book.'), findsOneWidget);

    final next = find.widgetWithText(FilledButton, 'Continue');
    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Buy, sell and rent books.'), findsOneWidget);

    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Exchange books with your community.'), findsOneWidget);

    await tester.ensureVisible(next);
    await tester.tap(next);
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('readers can skip onboarding and open sign in', (tester) async {
    await startApp(tester, const Size(1100, 800));
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginPage), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the marketplace home renders on desktop and phone',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
    for (final size in [const Size(1280, 800), const Size(360, 700)]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(
        MaterialApp(theme: ThemeManager.lightTheme, home: const Home()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Find your next read'), findsOneWidget);
    }
  });

  testWidgets('public preview finishes without collecting sign-in information',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeManager.lightTheme,
        home: const GetStarted(preview: true),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.text('BookHive web preview'), findsOneWidget);
    expect(find.text('Create account'), findsNothing);
    expect(find.text('Sign in'), findsNothing);
    await tester.tap(find.text('Restart onboarding'));
    await tester.pumpAndSettle();
    expect(find.text('Discover your next favourite book.'), findsOneWidget);
  });
}
