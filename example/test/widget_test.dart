import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:example/main.dart';

void main() {
  group('Widget Tests', () {
    testWidgets('App displays title correctly', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pump();

      expect(find.text('Mongol Autocomplete Demo'), findsOneWidget);
    });

    testWidgets('Shows loading indicator during initialization', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      expect(find.byType(CircularProgressIndicator), findsWidgets);
    });

    testWidgets('Benchmark button is present', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());
      await tester.pump();

      expect(find.text('Benchmark'), findsOneWidget);
      expect(find.byIcon(Icons.speed), findsOneWidget);
    });

    testWidgets('TextField is present with correct label', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Wait for initialization
      await tester.pumpAndSettle(const Duration(seconds: 5));

      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Enter Latin text'), findsOneWidget);
    });

    testWidgets('Generate button is present', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Wait for initialization
      await tester.pumpAndSettle(const Duration(seconds: 5));

      expect(find.text('Generate'), findsOneWidget);
      expect(find.byIcon(Icons.search), findsOneWidget);
    });

    testWidgets('Empty state message is shown initially', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Wait for initialization
      await tester.pumpAndSettle(const Duration(seconds: 5));

      expect(
        find.text('No suggestions yet. Enter text and press Generate.'),
        findsOneWidget,
      );
    });

    testWidgets('User can enter text in TextField', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Wait for initialization
      await tester.pumpAndSettle(const Duration(seconds: 5));

      final textField = find.byType(TextField);
      expect(textField, findsOneWidget);

      await tester.enterText(textField, 'test');
      await tester.pump();

      expect(find.text('test'), findsOneWidget);
    });

    testWidgets('Card shows suggestion count', (WidgetTester tester) async {
      await tester.pumpWidget(const MyApp());

      // Wait for initialization
      await tester.pumpAndSettle(const Duration(seconds: 5));

      expect(find.textContaining('Suggestions:'), findsOneWidget);
    });
  });
}
