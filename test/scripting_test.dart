import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localstore/localstore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/extractor/extractor.dart';
import 'package:viddroid/extractor/extractors.dart';
import 'package:viddroid/provider/provider.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/scripting/script_runner.dart';
import 'package:viddroid/scripting/scripts.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/util/setting/settings.dart';
import 'package:viddroid/views/scripts_view.dart';

/// Answers from [responses] (by the start of the url) instead of the network.
class _FakeAdapter implements HttpClientAdapter {
  final Map<String, String> responses;
  final List<RequestOptions> requests = [];

  _FakeAdapter(this.responses);

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    for (final String url in responses.keys) {
      if (options.uri.toString().startsWith(url)) {
        return ResponseBody.fromString(responses[url]!, 200);
      }
    }
    return ResponseBody.fromString('', 404);
  }

  @override
  void close({bool force = false}) {}
}

class _FakeDocument extends Fake implements DocumentRef {
  @override
  Future<dynamic> set(Map<String, dynamic> data, [SetOptions? options]) async {}
}

class _FakeCollection extends Fake implements CollectionRef {
  @override
  DocumentRef doc([String? id]) => _FakeDocument();
}

const String _import = "import 'package:viddroid/scripting/api.dart';";

/// A provider script whose methods all have the given bodies.
String _provider(String name,
        {String create = '', String search = 'return [];', String load = ''}) =>
    '''
$_import
SiteProvider create() { $create return P(); }
class P extends SiteProvider {
  P() : super('$name', 'https://p.test', [TvType.tv, TvType.anime], 'de');
  Future<List<SearchResponse>> search(String query) async { $search }
  Future<FetchResponse> fetch(SearchResponse r) async => TvFetchResponse(
      r.title, r.url, 'Somebody else', TvType.tv, 'data', seasons: 2,
      year: '1999', thumbnailHeaders: r.thumbnailHeaders?.cast<String, String>(),
      episodes: [Episode('E', 3, 1, null, 'episode-data')]);
  Stream<LinkResponse> load(LoadRequest r) async* { $load }
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory folder;
  late _FakeAdapter network;
  final List<SiteProvider> builtInProviders = [...Providers().siteProviders];
  final List<Extractor> builtInExtractors = [...Extractors().extractors];

  void useNetwork(Map<String, String> responses) =>
      dio.httpClientAdapter = network = _FakeAdapter(responses);

  Future<void> loadScripts(Map<String, String> scripts) async {
    scripts.forEach((name, source) =>
        File('${folder.path}/$name').writeAsStringSync(source));
    await Scripts().load(folder);
  }

  setUp(() {
    folder = Directory.systemTemp.createTempSync('viddroid_scripts');
    useNetwork({});
  });

  tearDown(() async {
    folder.deleteSync(recursive: true);
    folder.createSync();
    await Scripts().load(folder);
    folder.deleteSync();
    expect(Providers().siteProviders, builtInProviders);
    expect(Extractors().extractors, builtInExtractors);
  });

  test('the example scripts work together', () async {
    useNetwork({
      'https://archive.org/advancedsearch.php': jsonEncode({
        'response': {
          'docs': [
            {'identifier': 'nosferatu', 'title': 'Nosferatu'}
          ]
        }
      }),
      'https://archive.org/metadata/nosferatu': jsonEncode({
        'metadata': {'year': '1922', 'description': '<b>A</b> vampire'}
      }),
      'https://archive.org/download/nosferatu/':
          '<table><tr><td><a href="../">Up</a></td></tr>'
              '<tr><td><a href="film%201.mp4">Film</a></td></tr></table>',
    });
    for (final String name in ['provider', 'extractor']) {
      File('examples/scripts/archive_$name.dart')
          .copySync('${folder.path}/archive_$name.dart');
    }
    await loadScripts({});
    expect(Scripts().statuses.map((e) => e.error), [null, null]);
    expect(Scripts().statuses.map((e) => e.kind), ['extractor', 'provider']);

    final SiteProvider provider = Providers().provider('Internet Archive');
    expect(provider.types, [TvType.movie]);
    final SearchResponse result = (await provider.search('nosferatu')).single;
    expect(result, isA<MovieSearchResponse>());
    expect(result.title, 'Nosferatu');
    expect(network.requests.single.uri.queryParameters['q'],
        'title:(nosferatu) AND collection:feature_films');

    final MovieFetchResponse movie =
        await Providers().fetch(result) as MovieFetchResponse;
    expect(movie.year, '1922');
    expect(movie.description, 'A vampire');

    final LinkResponse link =
        await Providers().load(movie.toLoadRequest()).single;
    expect(link.url, 'https://archive.org/download/nosferatu/film%201.mp4');
    expect(link.title, 'Film');
    expect(link.mediaQuality, MediaQuality.unknown);
  });

  test('all values survive the way through a script', () async {
    await loadScripts({
      'p.dart': _provider('P', search: '''
        final r = await httpPost('https://p.test/s', {'q': query},
            headers: {'content-type': 'application/x-www-form-urlencoded'});
        return [TvSearchResponse(r.body + r.url, 'u', 'Sflix.to', id: 7,
            searchQuality: SearchQuality.uhd, thumbnail: 't',
            thumbnailHeaders: {'a': 'b'})];
      ''', load: '''
        if (r is TvLoadRequest) {
          yield LinkResponse('\${r.data}-\${r.season}-\${r.episode}', 'ref',
              name, MediaQuality.p_720, title: 'T', header: {'x': 'y'},
              subtitles: [Subtitle('de', 'Deutsch', 'https://s.test')]);
        }
        for (final l in await extractLinks('https://e.test/1',
            headers: {'h': 'v'})) { yield l; }
        throw Exception('late');
      '''),
      'e.dart': '''
$_import
Extractor create() => E();
class E extends Extractor {
  E() : super('E', 'https://e.org', 'https://e.org/x', altUrls: ['https://e.test']);
  Stream<LinkResponse> extract(String url, {Map<String, String>? headers}) async* {
    yield LinkResponse(url, headers!['h']!, name, MediaQualityExtension.fromString('1080'));
  }
}
''',
    });
    expect(Scripts().statuses.map((e) => e.error), [null, null]);
    useNetwork({'https://p.test/s': 'body '});

    final SiteProvider provider = Providers().provider('P');
    expect(provider.language, 'de');
    expect(provider.types, [TvType.tv, TvType.anime]);

    final SearchResponse result = (await provider.search('ä b')).single;
    expect(network.requests.single.method, 'POST');
    expect(network.requests.single.data, {'q': 'ä b'});
    expect(result, isA<TvSearchResponse>());
    expect(result.title, 'body https://p.test/s');
    // The script claimed to be another provider.
    expect(result.apiName, 'P');
    expect(result.id, 7);
    expect(result.searchQuality, SearchQuality.uhd);
    expect(result.thumbnailHeaders, {'a': 'b'});

    final TvFetchResponse show =
        await provider.fetch(result) as TvFetchResponse;
    expect(show.apiName, 'P');
    expect(show.seasons, 2);
    expect(show.thumbnailHeaders, {'a': 'b'});
    final Episode episode = show.episodes.single;
    expect([episode.name, episode.index, episode.season, episode.thumbnail],
        ['E', 3, 1, null]);

    final List<LinkResponse> links = [];
    await expectLater(
        provider.load(episode.toLoadRequest()).map(links.add).drain<void>(),
        throwsA(isA<ScriptException>()
            .having((e) => e.message, 'message', contains('late'))));
    expect(links.map((e) => e.url), ['episode-data-1-3', 'https://e.test/1']);
    expect(links[0].mediaQuality, MediaQuality.p_720);
    expect(links[0].header, {'x': 'y'});
    expect(links[0].subtitles!.single.name, 'Deutsch');
    expect(links[1].referer, 'v');
    expect(links[1].mediaQuality, MediaQuality.p_1080);
  });

  test('broken scripts are reported and do not affect the others', () async {
    await loadScripts({
      'a_syntax.dart': 'this is not dart',
      'b_type.dart': '$_import\nint create() => "text";',
      'c_wrong_object.dart': 'String create() => "text";',
      'd_no_create.dart': _import,
      'e_throws.dart': _provider('Throws', create: "throw 'no luck';"),
      'f_duplicate.dart': _provider('Sflix.to'),
      'g_taken_url.dart': '''
$_import
Extractor create() => E();
class E extends Extractor {
  E() : super('E', 'https://mixdrop.co', '');
  Stream<LinkResponse> extract(String url, {Map<String, String>? headers}) async* {}
}
''',
      'h_good.dart': _provider('Good', search: '''
        if (query == 'throw') throw Exception('oops');
        if (query == 'missing') await httpGet('https://p.test/404');
        if (query == 'file') await httpGet('file:///etc/passwd');
        if (query == 'caught') {
          try { await httpGet('https://p.test/404'); } catch (e) {
            return [MovieSearchResponse('caught', '', name)];
          }
        }
        return [];
      '''),
      'ignored.txt': 'this is not dart',
    });

    final Map<String, String?> errors = {
      for (final ScriptStatus status in Scripts().statuses)
        status.fileName[0]: status.error
    };
    expect(errors.keys.join(), 'abcdefgh');
    expect(
        errors.entries.where((e) => e.value == null).map((e) => e.key), ['h']);
    expect(errors['c'], contains('must return a SiteProvider'));
    expect(errors['e'], contains('no luck'));
    expect(errors['f'], contains('already is a provider named Sflix.to'));
    expect(errors['g'], contains('MixDrop already extracts'));
    expect(Providers().siteProviders.length, builtInProviders.length + 1);
    expect(Providers().provider('Sflix.to'), isNot(isA<ScriptProvider>()));

    final SiteProvider good = Providers().provider('Good');
    for (final MapEntry<String, String> error in {
      'throw': 'oops',
      'missing': '404',
      'file': 'Not a http(s) url'
    }.entries) {
      await expectLater(
          good.search(error.key),
          throwsA(isA<ScriptException>()
              .having((e) => e.message, 'message', contains(error.value))));
    }
    expect((await good.search('caught')).single.title, 'caught');
  });

  test('scripts cannot reach the system', () async {
    const Map<String, String> forbidden = {
      'io': "import 'dart:io';",
      'isolate': "import 'dart:isolate';",
      'export': "export 'dart:io';",
      'spelling': "import 'dart:' 'i\\x6f';",
      'part': "part 'dart:io';",
      'app': "import 'package:viddroid/constants.dart';",
      'conditional': "import 'dart:core' if (dart.library.io) 'dart:io' as io;",
    };
    await loadScripts({
      for (final MapEntry<String, String> e in forbidden.entries)
        '${e.key}.dart': '${e.value}\n${_provider(e.key)}',
      'unimported.dart':
          _provider('unimported', create: 'Platform.environment;'),
    });
    expect(Scripts().statuses.length, forbidden.length + 1);
    for (final ScriptStatus status in Scripts().statuses) {
      expect(
          status.error,
          status.fileName == 'unimported.dart'
              ? contains('Platform')
              : contains('Scripts must not use'),
          reason: status.fileName);
    }
  });

  test('a missing script provider stays selected', () async {
    Settings().collectionRef = _FakeCollection();
    Settings().saveSetting(Settings.selectedProviders, ['Sflix.to', 'P']);
    final List<SiteProvider> selected = await Settings().getSelectedProviders();
    expect(selected.map((e) => e.name), ['Sflix.to']);

    // What the provider selection does when it is closed.
    await Settings().saveSelectedProviders(selected);
    await loadScripts({'p.dart': _provider('P')});
    expect((await Settings().getSelectedProviders()).map((e) => e.name),
        ['Sflix.to', 'P']);

    // It can still be deselected.
    await Settings().saveSelectedProviders([]);
    expect(await Settings().getSelectedProviders(), isEmpty);
  });

  testWidgets('the scripts view shows errors and works with the D-pad',
      (tester) async {
    await tester.runAsync(() =>
        loadScripts({'a.dart': 'broken', 'b.dart': _provider('My provider')}));
    await tester.pumpWidget(const MaterialApp(home: ScriptsView()));
    await tester.pumpAndSettle();
    expect(find.text('provider from b.dart'), findsOneWidget);
    expect(find.textContaining('Parsing error'), findsOneWidget);

    final Set<String> focused = {};
    for (int i = 0; i < 4; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      final Finder tile = find.ancestor(
          of: find
              .byWidget(FocusManager.instance.primaryFocus!.context!.widget),
          matching: find.byType(ListTile));
      focused
          .add(((tester.widget(tile.first) as ListTile).title! as Text).data!);
    }
    expect(
        focused, {'Scripts folder', 'Reload scripts', 'a.dart', 'My provider'});
    // The isolates have to end outside of the fake clock.
    await tester.runAsync(() async {
      folder.listSync().forEach((e) => e.deleteSync());
      await Scripts().load(folder);
    });
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  group('runaway scripts', () {
    late Map<String, String> apiSources;
    setUpAll(() => apiSources = {
          for (final String file in scriptApiFiles)
            file: File('lib/$file').readAsStringSync()
        });

    ScriptRunner run(String script) => ScriptRunner(
        script, apiSources, (_, __) async => throw UnimplementedError(),
        silenceLimit: const Duration(seconds: 4));
    final Matcher stopped = throwsA(isA<ScriptException>()
        .having((e) => e.message, 'message', contains('did not respond')));

    test('are killed while loading', () async {
      await expectLater(
          run(_provider('P', create: 'while (true) {}')).call('describe').first,
          stopped);
    });

    test('are killed during a call and work again afterwards', () async {
      final ScriptRunner runner =
          run(_provider('P', search: "while (query == 'loop') {} return [];"));
      await expectLater(runner.call('search', ['loop']).first, stopped);
      expect(await runner.call('search', ['x']).first, isEmpty);
      runner.kill();
    });

    test('cannot yield forever', () async {
      final ScriptRunner runner = run(_provider('P', load: '''
          while (true) { yield LinkResponse('u', '', '', MediaQuality.unknown); }
      '''));
      await expectLater(
          runner.call('load', [
            {'data': '', 'type': 'movie'}
          ]).drain<void>(),
          throwsA(isA<ScriptException>()));
    });
  });
}
