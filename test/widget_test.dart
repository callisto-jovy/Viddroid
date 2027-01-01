import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localstore/localstore.dart';
import 'package:viddroid/android_tv/main_view_android.dart';
import 'package:viddroid/android_tv/search_view_android.dart';
import 'package:viddroid/widgets/cards/media_card.dart';
import 'package:viddroid/android_tv/watchable_view_android.dart';
import 'package:viddroid/main.dart';
import 'package:viddroid/provider/provider.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/util/setting/settings.dart';
import 'package:viddroid/views/providers_view.dart';
import 'package:viddroid/views/search_view.dart';
import 'package:viddroid/views/settings_view.dart';
import 'package:viddroid/widgets/player/option_dialog.dart';
import 'package:viddroid/widgets/option_item.dart';

class _FakeProvider extends SiteProvider {
  final int count;

  _FakeProvider(String name, this.count) : super(name, 'https://$name.test', TvType.values, 'en');

  @override
  Future<List<SearchResponse>> search(String query) async => [
        for (int i = 0; i < count; i++)
          i.isEven
              ? TvSearchResponse('$name $query $i', '$i', name)
              : MovieSearchResponse('$name $query $i', '$i', name)
      ];

  @override
  Future<FetchResponse> fetch(SearchResponse searchResponse) async =>
      searchResponse.type == TvType.movie
          ? MovieFetchResponse(searchResponse.title, '', name, TvType.movie, 'data')
          : TvFetchResponse(searchResponse.title, '', name, TvType.tv, 'data', seasons: 2, episodes: [
              for (int season = 0; season < 2; season++)
                for (int i = 0; i < 8; i++) Episode('S$season E$i', i, season, null, 'data')
            ]);

  @override
  Stream<LinkResponse> load(LoadRequest loadRequest) => const Stream.empty();
}

class _FakeDocument extends Fake implements DocumentRef {
  @override
  Future<dynamic> set(Map<String, dynamic> data, [SetOptions? options]) async {}
}

class _FakeCollection extends Fake implements CollectionRef {
  @override
  DocumentRef doc([String? id]) => _FakeDocument();
}

final TargetPlatformVariant _android = TargetPlatformVariant.only(TargetPlatform.android);
const TargetPlatformVariant _desktop = TargetPlatformVariant(
    {TargetPlatform.macOS, TargetPlatform.windows, TargetPlatform.linux});

/// Presses the keys the way a remote does and waits for the animations.
Future<void> _press(WidgetTester tester, LogicalKeyboardKey key, [int times = 1]) async {
  for (int i = 0; i < times; i++) {
    await tester.sendKeyEvent(key);
    await tester.pumpAndSettle();
  }
}

/// The text inside of the focused card or tile.
String _focusedText() {
  final List<String> texts = [];
  void visit(Element element) {
    final Widget widget = element.widget;
    if (widget is Text && widget.data != null) texts.add(widget.data!);
    element.visitChildren(visit);
  }

  FocusManager.instance.primaryFocus!.context!.visitChildElements(visit);
  return texts.join('|');
}

/// 1080p Android TV: 960 x 540 logical pixels.
Future<void> _pumpTv(WidgetTester tester) async {
  tester.view.physicalSize = const Size(1920, 1080);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const MyApp());
  await tester.pumpAndSettle();
}

Future<void> _searchOnTv(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextFormField), query);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pumpAndSettle();
}

const _up = LogicalKeyboardKey.arrowUp;
const _down = LogicalKeyboardKey.arrowDown;
const _left = LogicalKeyboardKey.arrowLeft;
const _right = LogicalKeyboardKey.arrowRight;
const _select = LogicalKeyboardKey.select;

void main() {
  setUpAll(() {
    Settings().collectionRef = _FakeCollection();
    Providers().siteProviders
      ..clear()
      ..addAll([_FakeProvider('Alpha', 3), _FakeProvider('Beta', 12), _FakeProvider('Gamma', 5)]);
    Settings().saveSetting(Settings.selectedProviders, ['Alpha', 'Beta', 'Gamma']);
  });

  testWidgets('desktop opens search and settings', (tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(find.byIcon(Icons.search_sharp));
    // The search view shimmers forever, so pumpAndSettle would time out.
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(SearchView), findsOneWidget);
    expect(find.byType(FilterChip), findsNWidgets(3));

    await tester.enterText(find.byType(TextFormField), 'x');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Alpha x 0'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsView), findsOneWidget);
  }, variant: _desktop);

  testWidgets('TV: home is usable with the D-pad and restores the focus', (tester) async {
    await _pumpTv(tester);
    expect(find.byType(AndroidMainView), findsOneWidget);
    expect(_focusedText(), 'Search');

    await _press(tester, _right);
    expect(_focusedText(), 'Settings');
    await _press(tester, _select);
    expect(find.byType(SettingsView), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_focusedText(), 'Settings');
  }, variant: _android);

  testWidgets('TV: search results and episodes are reachable with the D-pad', (tester) async {
    await _pumpTv(tester);
    await _press(tester, _select);
    expect(find.byType(AndroidSearchView), findsOneWidget);
    await _searchOnTv(tester, 'x');
    expect(_focusedText(), 'Alpha x 0');

    // The end of a short row must not jump into a longer one.
    await _press(tester, _right, 5);
    expect(_focusedText(), 'Alpha x 2');
    await _press(tester, _left, 5);
    expect(_focusedText(), 'Alpha x 0');

    await _press(tester, _down);
    expect(_focusedText(), startsWith('Beta'));
    await _press(tester, _right, 15);
    expect(_focusedText(), 'Beta x 11');
    await _press(tester, _down);
    expect(_focusedText(), startsWith('Gamma'));

    await _press(tester, _up, 2);
    expect(_focusedText(), startsWith('Alpha'));
    await _press(tester, _left, 5);
    await _press(tester, _select);
    expect(find.byType(AndroidWatchableView), findsOneWidget);
    expect(_focusedText(), 'Episode 0|S0 E0');

    await _press(tester, _right, 10);
    expect(_focusedText(), 'Episode 7|S0 E7');
    await _press(tester, _up);
    expect(_focusedText(), startsWith('Season'));
    await _press(tester, _right, 3);
    await _press(tester, _select);
    await _press(tester, _down);
    expect(_focusedText(), contains('S1 E'));

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(_focusedText(), 'Alpha x 0');

    // Back into the text field and search again.
    await _press(tester, _up);
    expect(tester.state<EditableTextState>(find.byType(EditableText)).widget.focusNode.hasFocus, isTrue);
    await _searchOnTv(tester, 'y');
    expect(_focusedText(), 'Alpha y 0');

    await _press(tester, _right);
    await _press(tester, _select);
    expect(_focusedText(), 'Play');
  }, variant: _android);

  testWidgets('TV: every settings section is reachable with the D-pad', (tester) async {
    await _pumpTv(tester);
    await _press(tester, _right);
    await _press(tester, _select);

    // Into the proxy text field and out of it again.
    bool inTextField() =>
        FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<EditableText>() != null;
    final Set<String> visited = {};
    for (final key in [_down, _down, _right, _down, _down, _up, _up]) {
      await _press(tester, key);
      visited.add(inTextField() ? 'field' : _focusedText());
    }
    expect(visited, contains('field'));
    expect(inTextField(), isFalse);

    await tester.tap(find.text('Providers'));
    await tester.pumpAndSettle();
    await _press(tester, _right);
    await _press(tester, _select);
    expect(find.byType(ProviderSelectionView), findsOneWidget);
  }, variant: _android);

  testWidgets('player options start focused', (tester) async {
    int pressed = -1;
    await tester.pumpWidget(MaterialApp(
        home: Material(
            child: OptionsDialog(options: [
      for (int i = 0; i < 2; i++)
        OptionItem(onTap: () => pressed = i, iconData: Icons.abc, title: '$i')
    ]))));
    await tester.pumpAndSettle();
    await _press(tester, _down);
    await _press(tester, _select);
    expect(pressed, 1);
  }, variant: _android);

  testWidgets('focused cards are highlighted', (tester) async {
    await _pumpTv(tester);
    final Iterable<AnimatedScale> scales = tester.widgetList(
        find.descendant(of: find.byType(MediaCard), matching: find.byType(AnimatedScale)));
    expect(scales.map((e) => e.scale > 1), [true, false]);
  }, variant: _android);
}
