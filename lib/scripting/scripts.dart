import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/extractor/extractor.dart';
import 'package:viddroid/extractor/extractors.dart';
import 'package:viddroid/provider/provider.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/scripting/codec.dart';
import 'package:viddroid/scripting/script_runner.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/util/extensions/string_extension.dart';

class ScriptProvider extends SiteProvider {
  final ScriptRunner _runner;

  ScriptProvider(this._runner, Map json)
      : super(
            json['name'] as String,
            json['mainUrl'] as String,
            [
              for (final dynamic type in json['types'] as List)
                TvType.values.byName(type as String)
            ],
            json['language'] as String);

  // The name is set here, so that a script cannot answer for another provider.
  @override
  Future<List<SearchResponse>> search(String query) async => [
        for (final dynamic response
            in await _runner.call('search', [query]).first as List)
          decodeSearchResponse(response as Map, name)
      ];

  @override
  Future<FetchResponse> fetch(SearchResponse searchResponse) async =>
      decodeFetchResponse(
          await _runner.call(
              'fetch', [encodeSearchResponse(searchResponse)]).first as Map,
          name);

  @override
  Stream<LinkResponse> load(LoadRequest loadRequest) =>
      _runner.call('load', [encodeLoadRequest(loadRequest)]).map(
          (link) => decodeLinkResponse(link as Map));
}

class ScriptExtractor extends Extractor {
  final ScriptRunner _runner;

  ScriptExtractor(this._runner, Map json)
      : super(json['name'] as String, json['mainUrl'] as String,
            json['url'] as String,
            altUrls: (json['altUrls'] as List?)?.cast<String>().toList());

  @override
  Stream<LinkResponse> extract(String url, {Map<String, String>? headers}) =>
      _runner.call('extract', [url, headers]).map(
          (link) => decodeLinkResponse(link as Map));
}

/// What became of a file in the scripts folder.
class ScriptStatus {
  final String fileName;

  /// The name of the provider or extractor, null if the script failed.
  final String? name;

  /// 'provider' or 'extractor', null if the script failed.
  final String? kind;
  final String? error;

  const ScriptStatus.loaded(this.fileName, String this.name, String this.kind)
      : error = null;

  const ScriptStatus.failed(this.fileName, String this.error)
      : name = null,
        kind = null;
}

/// Loads the scripts of the user into [Providers] and [Extractors].
class Scripts {
  static final Scripts _instance = Scripts._ctor();

  Scripts._ctor();

  factory Scripts() => _instance;

  /// The largest response a script can request, it is held in memory.
  static const int _maxResponseBytes = 32 * 1024 * 1024;

  List<ScriptStatus> statuses = const [];
  final List<ScriptRunner> _runners = [];
  Future<void>? _loading;

  /// The folder for scripts, which is created if necessary.
  Future<Directory> folder() async {
    // The documents of an Android app are invisible to the user, unlike this.
    final Directory parent =
        (Platform.isAndroid ? await getExternalStorageDirectory() : null) ??
            await getApplicationDocumentsDirectory();
    return Directory('${parent.path}${Platform.pathSeparator}viddroid_scripts')
        .create(recursive: true);
  }

  /// (Re)loads all scripts from [directory], by default from [folder].
  /// Never throws, failures are logged and end up in [statuses].
  Future<void> load([Directory? directory]) =>
      _loading ??= _load(directory).whenComplete(() => _loading = null);

  Future<void> _load(Directory? directory) async {
    Providers().siteProviders.removeWhere((e) => e is ScriptProvider);
    Extractors().extractors.removeWhere((e) => e is ScriptExtractor);
    for (final ScriptRunner runner in _runners) {
      runner.kill();
    }
    _runners.clear();

    final List<ScriptStatus> statuses = [];
    try {
      final List<File> files = (await (directory ?? await folder())
          .list()
          .where((e) => e is File && e.path.endsWith('.dart'))
          .cast<File>()
          .toList())
        ..sort((a, b) => a.path.compareTo(b.path));
      if (files.isNotEmpty) {
        final Map<String, String> apiSources = {
          for (final String file in scriptApiFiles)
            file: await rootBundle.loadString('lib/$file')
        };
        for (final File file in files) {
          statuses.add(await _loadScript(file, apiSources));
        }
      }
    } catch (e, s) {
      logger.e('Could not read the scripts folder', error: e, stackTrace: s);
      statuses.add(ScriptStatus.failed('Scripts folder', e.toString()));
    }
    this.statuses = statuses;
  }

  Future<ScriptStatus> _loadScript(
      File file, Map<String, String> apiSources) async {
    final String fileName = file.uri.pathSegments.last;
    ScriptRunner? runner;
    try {
      runner =
          ScriptRunner(await file.readAsString(), apiSources, _handleRequest);
      final Map json = await runner.call('describe').first as Map;
      if (json['kind'] == 'provider') {
        _addProvider(ScriptProvider(runner, json));
      } else {
        _addExtractor(ScriptExtractor(runner, json));
      }
      _runners.add(runner);
      return ScriptStatus.loaded(
          fileName, json['name'] as String, json['kind'] as String);
    } catch (e, s) {
      runner?.kill();
      logger.e('Could not load the script $fileName', error: e, stackTrace: s);
      return ScriptStatus.failed(fileName, e.toString());
    }
  }

  /// Providers are looked up by name, so it has to be unique.
  void _addProvider(ScriptProvider provider) {
    final List<SiteProvider> providers = Providers().siteProviders;
    if (providers.any((e) => e.name == provider.name)) {
      throw ScriptException(
          'There already is a provider named ${provider.name}');
    }
    providers.add(provider);
  }

  /// The first extractor for a url wins, a second one would never be used.
  void _addExtractor(ScriptExtractor extractor) {
    final Extractor? existing = Extractors().findExtractor(extractor.mainUrl);
    if (existing != null) {
      throw ScriptException(
          '${existing.name} already extracts ${extractor.mainUrl}');
    }
    Extractors().extractors.add(extractor);
  }

  Future<Object?> _handleRequest(String method, List<dynamic> args) {
    switch (method) {
      case 'http':
        return _http(args[0] as String, args[1] as String, args[2],
            (args[3] as Map?)?.cast<String, String>());
      case 'extract':
        return _extract(
            args[0] as String, (args[1] as Map?)?.cast<String, String>());
    }
    throw ArgumentError.value(method, 'method');
  }

  Future<Object?> _http(String method, String url, Object? body,
      Map<String, String>? headers) async {
    final Uri uri = Uri.parse(url);
    if (!uri.isScheme('http') && !uri.isScheme('https')) {
      throw ScriptException('Not a http(s) url: $url');
    }
    final CancelToken cancelToken = CancelToken();
    final Response<String> response = await dio.request<String>(url,
        data: body, cancelToken: cancelToken, onReceiveProgress: (received, _) {
      if (received > _maxResponseBytes) {
        cancelToken.cancel('The response is too large');
      }
    },
        options: Options(
            method: method,
            headers: headers,
            responseType: ResponseType.plain));
    return {
      'statusCode': response.statusCode,
      'url': response.realUri.toString(),
      'body': response.data ?? '',
      'headers': {
        for (final MapEntry<String, List<String>> header
            in response.headers.map.entries)
          header.key: header.value.join(', ')
      },
    };
  }

  Future<Object?> _extract(String url, Map<String, String>? headers) async {
    final Extractor? extractor = Extractors().findExtractor(url.extractMainUrl);
    if (extractor == null) return const [];
    return [
      await for (final LinkResponse link
          in extractor.extract(url, headers: headers))
        encodeLinkResponse(link)
    ];
  }
}
