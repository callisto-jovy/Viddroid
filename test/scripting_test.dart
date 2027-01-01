import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localstore/localstore.dart';
import 'package:logger/logger.dart';
import 'package:material_ui/material_ui.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/extractor/extractor.dart';
import 'package:viddroid/extractor/extractors.dart';
import 'package:viddroid/main.dart';
import 'package:viddroid/provider/provider.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/scripting/git_repository.dart';
import 'package:viddroid/scripting/script_host.dart';
import 'package:viddroid/scripting/script_log.dart';
import 'package:viddroid/scripting/scripts.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/util/extensions/string_extension.dart';
import 'package:viddroid/util/setting/settings.dart';
import 'package:viddroid/views/script_log_view.dart';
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

/// Serves the repository at [path] with git itself.
class _GitAdapter implements HttpClientAdapter {
  final String path;
  final List<String> paths = [];
  int lastResponseSize = 0;

  _GitAdapter(this.path);

  @override
  Future<ResponseBody> fetch(RequestOptions options,
      Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    paths.add(options.uri.path);
    final bool isHead = options.method == 'GET';
    final Process git = await Process.start('git', [
      'upload-pack',
      '--stateless-rpc',
      if (isHead) '--advertise-refs',
      path
    ]);
    if (requestStream != null) await git.stdin.addStream(requestStream);
    await git.stdin.close();
    final List<int> output = [
      if (isHead) ...latin1.encode('001e# service=git-upload-pack\n0000'),
      for (final List<int> part in await git.stdout.toList()) ...part
    ];
    lastResponseSize = output.length;
    return ResponseBody.fromBytes(output, 200);
  }

  @override
  void close({bool force = false}) {}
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
      r.title, r.url, r.title == 'impostor' ? 'Somebody else' : name, TvType.tv, 'data', seasons: 2,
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

  group('the example scripts', () {
    Map<String, Object?> file(String name, String format,
            {String? original,
            String length = '600',
            String height = '480',
            int size = 1,
            String? title}) =>
        {
          'name': name,
          'format': format,
          'original': original,
          'title': title,
          'length': length,
          'height': height,
          'size': '$size'
        };

    Future<FetchResponse> fetch(
        Map<String, Object?> metadata, List<Map<String, Object?>> files) async {
      useNetwork({
        'https://archive.org/advancedsearch.php': jsonEncode({
          'response': {
            'docs': [
              {'identifier': 'item', 'title': 'An item'}
            ]
          }
        }),
        'https://archive.org/metadata/item':
            jsonEncode({'metadata': metadata, 'files': files}),
      });
      for (final String name in ['provider', 'extractor']) {
        File('examples/scripts/archive_$name.dart')
            .copySync('${folder.path}/archive_$name.dart');
      }
      await loadScripts({});
      expect(Scripts().statuses.map((e) => e.error), [null, null]);
      expect(Scripts().statuses.map((e) => e.kind), ['extractor', 'provider']);

      final SearchResponse result =
          (await Providers().provider('Internet Archive').search('nosferatu'))
              .single;
      expect(result.title, 'An item');
      expect(network.requests.single.uri.queryParameters['q'],
          'nosferatu mediatype:(movies OR audio)');
      return Providers().fetch(result);
    }

    Future<List<LinkResponse>> load(LoadRequest request) =>
        Providers().provider('Internet Archive').load(request).toList();

    test('find a movie in several formats', () async {
      final MovieFetchResponse movie = await fetch({
        'title': 'Nosferatu',
        'date': '1922-1925',
        'description': ['<b>A</b> vampire', 'silent'],
      }, [
        file('film #1.avi', 'DivX', length: '1:30:00', size: 5, height: '720'),
        file('film #1_512kb.mp4', 'h.264', original: 'film #1.avi', size: 9),
        file('film.png', 'PNG'),
        file('sound.m4a', 'MPEG-4 Audio'),
      ]) as MovieFetchResponse;
      expect(movie.title, 'Nosferatu');
      expect(movie.year, '1922');
      expect(movie.duration, '90 min');
      expect(movie.description, 'A vampire\nsilent');

      final List<LinkResponse> links = await load(movie.toLoadRequest());
      expect(links.map((e) => e.url), [
        'https://archive.org/download/item/film%20%231_512kb.mp4',
        'https://archive.org/download/item/film%20%231.avi',
      ]);
      expect(links.map((e) => e.mediaQuality),
          [MediaQuality.p_480, MediaQuality.p_720]);
    });

    test('show several videos as a series', () async {
      final TvFetchResponse show = await fetch({
        'title': 'Show'
      }, [
        file('Show S03E10.mp4', 'MPEG4'),
        file('Show S03E2.mkv', 'Matroska', size: 5, title: 'Second'),
        file('Show S03E2.ia.mp4', 'h.264 IA', original: 'Show S03E2.mkv'),
        file('Show S03E2.mp4', 'h.264', original: 'Show S03E2.mkv', size: 7),
        file('Show S03E2_1.jpg', 'Thumbnail', original: 'Show S03E2.mkv'),
        file('Show Episode 4 Season 1.mp4', 'MPEG4'),
        file('trailer.mp4', 'MPEG4', length: '0:09'),
      ]) as TvFetchResponse;
      // The app starts with season 0, which must not be empty.
      expect(show.seasons, 2);
      expect(show.episodes.map((e) => [e.season, e.index, e.name]), [
        [0, 0, 'Show Episode 4 Season 1'],
        [1, 0, 'Second'],
        [1, 1, 'Show S03E10'],
      ]);
      expect(show.episodes[1].thumbnail,
          'https://archive.org/download/item/Show%20S03E2_1.jpg');

      final List<LinkResponse> links = await load(TvLoadRequest(
          show.episodes[1].data, TvType.tv, show.apiName,
          season: 1, episode: 0));
      expect(links.map((e) => e.title), ['h.264', 'Matroska']);
    });

    test('find the tracks of a recording', () async {
      final MovieFetchResponse concert = await fetch({
        'title': 'Concert',
        'mediatype': 'audio'
      }, [
        file('2.mp3', 'VBR MP3', size: 9),
        file('1.mp3', 'VBR MP3'),
        file('1.flac', 'Flac'),
      ]) as MovieFetchResponse;
      final List<LinkResponse> links = await load(concert.toLoadRequest());
      expect(links.map((e) => e.title), ['1.mp3 (VBR MP3)', '2.mp3 (VBR MP3)']);
    });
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
    yield LinkResponse(url, headers!['h']!, name, parseQuality('1080'));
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
    // The app itself lets the D-pad leave text fields.
    await tester.pumpWidget(const MyApp());
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(MaterialPageRoute<void>(builder: (_) => const ScriptsView()));
    await tester.pumpAndSettle();
    expect(find.textContaining('provider from b.dart'), findsOneWidget);
    expect(find.textContaining('Parsing error'), findsOneWidget);

    final Set<String> focused = {};
    for (int i = 0; i < 7; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      final Finder tile = find.ancestor(
          of: find
              .byWidget(FocusManager.instance.primaryFocus!.context!.widget),
          matching: find.byType(ListTile));
      // The back button is not in a tile.
      if (tile.evaluate().isEmpty) continue;
      final Widget title = tester.widget<ListTile>(tile.first).title!;
      focused.add(title is Text ? title.data! : 'Url');
    }
    expect(focused, {
      'Scripts folder',
      'Reload scripts',
      'Url',
      'Update on every start',
      'a.dart',
      'My provider'
    });

    // The last tile is the one of the working script.
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();
    expect(find.byType(ScriptLogView), findsOneWidget);
    expect(find.text('The script has been loaded'), findsOneWidget);
    ScriptLog().add('b.dart', Level.error, 'oops', 'P.search');
    await tester.pumpAndSettle();
    expect(find.text('oops\nP.search'), findsOneWidget);

    // The isolates have to end outside of the fake clock.
    await tester.runAsync(() async {
      folder.listSync().forEach((e) => e.deleteSync());
      await Scripts().load(folder);
    });
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  test('errors name the file, the position and the function', () async {
    await loadScripts({
      'a_type.dart': _provider('A', create: 'int x = 1;\n  String y = x;'),
      'b.dart': _provider('B',
          search:
              "if (query == 'print') { print('hello'); return []; } return [].first;"),
    });
    expect(Scripts().statuses[0].error, contains('a_type.dart:3:'));
    final SiteProvider provider = Providers().provider('B');
    try {
      await provider.search('x');
      fail('must throw');
    } on ScriptException catch (e, trace) {
      expect(e.message, contains('No element'));
      expect(trace.toString(), contains('P.search (b.dart)'));
    }

    final List<String> lines = [];
    void listener(LogEvent event) => lines.add('${event.message}');
    Logger.addLogListener(listener);
    await provider.search('print');
    Logger.removeLogListener(listener);
    expect(lines, contains('b.dart: hello'));

    // The same is in the app, for developers without the console.
    final List<ScriptMessage> messages = ScriptLog().messages('b.dart');
    expect(messages.map((e) => e.level), [Level.info, Level.error, Level.info]);
    expect(messages[1].text, contains('No element'));
    expect(messages[1].trace, contains('P.search (b.dart)'));
    expect(messages[2].text, 'hello');
    expect(ScriptLog().messages('a_type.dart').single.level, Level.error);

    // Messages of removed scripts are not kept.
    File('${folder.path}/b.dart').deleteSync();
    await Scripts().load(folder);
    expect(ScriptLog().messages('b.dart'), isEmpty);
  });

  test('printing too much does not flood the app', () async {
    await loadScripts({
      'p.dart': _provider('P',
          search: "for (int i = 0; i < 2000; i++) { print('\$i'); } return [];")
    });
    await Providers().provider('P').search('');
    final List<ScriptMessage> messages = ScriptLog().messages('p.dart');
    expect(messages, hasLength(ScriptLog.maxMessages));
    expect(messages.last.text, contains('left out'));
  });

  test('a script cannot pose as another provider', () async {
    await loadScripts({'p.dart': _provider('P')});
    final SiteProvider provider = Providers().provider('P');
    await expectLater(provider.fetch(TvSearchResponse('impostor', '', 'P')),
        throwsA(isA<ScriptException>()));
    expect((await provider.fetch(TvSearchResponse('T', '', 'P'))).title, 'T');
  });

  group('runaway scripts', () {
    final List<ScriptHost> hosts = [];
    ScriptHost host({Duration callLimit = const Duration(minutes: 1)}) {
      final ScriptHost host = ScriptHost((_, __) async => null,
          blockLimit: const Duration(seconds: 4), callLimit: callLimit);
      hosts.add(host);
      return host;
    }

    tearDown(() {
      for (final ScriptHost host in hosts) {
        host.clear();
      }
      hosts.clear();
    });
    Matcher fails(String message) => throwsA(isA<ScriptException>()
        .having((e) => e.message, 'message', contains(message)));

    test('are killed while loading', () async {
      await expectLater(
          host().load('p.dart', _provider('P', create: 'while (true) {}')),
          fails('p.dart did not respond'));
    });

    test('are killed during a call, and all scripts work afterwards', () async {
      final ScriptHost scripts = host();
      await scripts.load('p.dart',
          _provider('P', search: "while (query == 'loop') {} return [];"));
      await scripts.load('q.dart', _provider('Q'));
      await expectLater(scripts.call('p.dart', 'search', ['loop']).first,
          fails('p.dart did not respond'));
      for (final String script in ['p.dart', 'q.dart']) {
        expect(await scripts.call(script, 'search', ['x']).first, isEmpty);
      }
    });

    test('cannot wait or yield forever', () async {
      final ScriptHost scripts = host(callLimit: const Duration(seconds: 3));
      await scripts.load(
          'p.dart',
          _provider('P',
                  search: 'await Completer().future; return [];',
                  load:
                      "while (true) { yield LinkResponse('u', '', '', MediaQuality.unknown); }")
              .replaceFirst(_import, "import 'dart:async';\n$_import"));
      await expectLater(scripts.call('p.dart', 'search', ['x']).first,
          fails('did not answer'));
      await expectLater(
          scripts.call('p.dart', 'load',
              [LoadRequest('', TvType.movie, 'P')]).drain<void>(),
          throwsA(isA<ScriptException>()));
    });
  });

  group('git repositories', () {
    const String url = 'https://git.test/me/my-scripts';
    late Directory repository;
    late _GitAdapter server;

    void git(List<String> args) {
      final ProcessResult result = Process.runSync(
          'git', ['-c', 'user.name=x', '-c', 'user.email=x@x.test', ...args],
          workingDirectory: repository.path,
          environment: {'GIT_CONFIG_GLOBAL': '/dev/null'});
      expect(result.exitCode, 0, reason: '$args ${result.stderr}');
    }

    void commit(Map<String, String> files) {
      files.forEach((name, content) => File('${repository.path}/$name')
        ..createSync(recursive: true)
        ..writeAsStringSync(content));
      git(['add', '-A']);
      git(['commit', '-q', '--no-gpg-sign', '-m', 'x']);
    }

    setUp(() {
      Settings().collectionRef = _FakeCollection();
      Settings().saveSetting(Settings.scriptRepositories, <String, String>{});
      Settings().saveSetting(Settings.updateScripts, false);
      repository = Directory.systemTemp.createTempSync('viddroid_git');
      git(['init', '-q']);
      dio.httpClientAdapter = server = _GitAdapter(repository.path);
    });

    tearDown(() async {
      await Scripts().removeRepository(url, folder);
      repository.deleteSync(recursive: true);
    });

    test('are imported, updated and removed', () async {
      commit({'p.dart': _provider('Git 1'), 'README.md': 'no script'});
      await Scripts().importRepository(' $url/ ', folder);
      expect(Scripts().statuses.single.fileName,
          matches(r'^my-scripts-[0-9a-f]{8}/p\.dart$'));
      expect(Providers().provider('Git 1'), isA<ScriptProvider>());

      // Updates only happen if they are activated, and only if necessary.
      commit({'p.dart': _provider('Git 2')});
      await Scripts().start(folder);
      expect(Scripts().statuses.single.name, 'Git 1');
      Settings().saveSetting(Settings.updateScripts, true);
      await Scripts().start(folder);
      expect(Scripts().statuses.single.name, 'Git 2');
      server.paths.clear();
      await Scripts().start(folder);
      expect(server.paths, ['/me/my-scripts/info/refs']);

      // Without a connection, the last version is used.
      useNetwork({});
      await Scripts().start(folder);
      expect(Scripts().statuses.single.name, 'Git 2');
      expect(Scripts().updateErrors[url], contains('404'));

      await Scripts().removeRepository(url, folder);
      expect(Scripts().statuses, isEmpty);
      expect(Scripts().repositories, isEmpty);
      expect(folder.listSync(), isEmpty);
    });

    test('do not replace each other if they have the same name', () async {
      const String other = 'https://git.test/you/my-scripts';
      commit({'p.dart': _provider('First', search: "throw 'first';")});
      await Scripts().importRepository(url, folder);
      commit({'p.dart': _provider('Second', search: "throw 'second';")});
      await Scripts().importRepository(other, folder);
      for (final String name in ['First', 'Second']) {
        await expectLater(
            Providers().provider(name).search(''),
            throwsA(isA<ScriptException>().having(
                (e) => e.message, 'message', contains(name.toLowerCase()))));
      }
      await Scripts().removeRepository(other, folder);
    });

    test('prefer the scripts folder, and are read if packed as deltas',
        () async {
      // Lines which do not compress well, so that git stores a difference.
      final String filler =
          [for (int i = 0; i < 3000; i++) '// ${'$i'.toMD5}'].join('\n');
      commit({
        'tool.dart': 'not a script',
        'scripts/a.dart': '${_provider('A')}$filler',
        'scripts/b.dart': '${_provider('B')}$filler\n// end',
        'scripts/nested/c.dart': 'not a script',
      });
      Link('${repository.path}/scripts/link.dart').createSync('/etc/passwd');
      commit({});
      git(['repack', '-q', '-a', '-d', '-f']);

      final (_, Map<String, String> scripts) =
          await GitRepository(url).download();
      expect(scripts.keys, ['a.dart', 'b.dart']);
      expect(scripts['a.dart'], '${_provider('A')}$filler');
      expect(scripts['b.dart'], '${_provider('B')}$filler\n// end');
      // Otherwise this does not test deltas.
      expect(server.lastResponseSize, lessThan(filler.length * 0.8));
    });

    test('report why they cannot be used', () async {
      Future<void> expectError(String url, String message) => expectLater(
          Scripts().importRepository(url, folder),
          throwsA(isA<ScriptException>()
              .having((e) => e.message, 'message', contains(message))));

      await expectError('http://git.test/me/my-scripts', 'https://');
      await expectError('git@git.test:me/my-scripts.git', 'https://');
      await expectError('https://token@git.test/x', 'public');
      commit({'README.md': 'no script'});
      await expectError(url, 'no scripts');
      useNetwork({});
      await expectError(url, '404');
      useNetwork({url: '<html>'});
      await expectError(url, 'no usable git repository');
      expect(Scripts().repositories, isEmpty);
    });
  });
}
