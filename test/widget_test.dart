import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:viddroid/main.dart';
import 'package:viddroid/views/search_view.dart';
import 'package:viddroid/views/settings_view.dart';

void main() {
  testWidgets('main view opens search and settings', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.search_sharp));
    // The search view shimmers forever, so pumpAndSettle would time out.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SearchView), findsOneWidget);

    await tester.pageBack();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsView), findsOneWidget);
  }, variant: TargetPlatformVariant.all());

  testWidgets('the D-pad select key activates the app bar buttons', (tester) async {
    await tester.pumpWidget(const MyApp());

    Focus.of(tester.element(find.byIcon(Icons.settings))).requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.byType(SettingsView), findsOneWidget);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('only desktop shows the media type filter', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SearchView()));

    final bool desktop = debugDefaultTargetPlatformOverride == TargetPlatform.macOS;
    expect(find.byType(FilterChip), desktop ? findsNWidgets(3) : findsNothing);
  }, variant: const TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.android}));

  testWidgets('the D-pad can leave the search field', (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.tap(find.byIcon(Icons.search_sharp));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final EditableTextState field = tester.state(find.byType(EditableText));
    expect(field.widget.focusNode.hasFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pump();
    expect(field.widget.focusNode.hasFocus, isFalse);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
