import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:viddroid/constants.dart';
import 'package:viddroid/extractor/extractor.dart';
import 'package:viddroid/extractor/extractors.dart';
import 'package:viddroid/provider/provider.dart';
import 'package:viddroid/provider/providers.dart';
import 'package:viddroid/scripting/api.dart' show HttpResponse;
import 'package:viddroid/scripting/git_repository.dart';
import 'package:viddroid/scripting/limited_request.dart';
import 'package:viddroid/scripting/script_host.dart';
import 'package:viddroid/scripting/script_log.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/util/extensions/string_extension.dart';
import 'package:viddroid/util/setting/settings.dart';

class ScriptProvider extends SiteProvider {
  final ScriptHost _host;
  final String _script;

  ScriptProvider(this._host, this._script, Map<String, Object?> description)
      : super(
            description['name'] as String,
            description['mainUrl'] as String,
            description['types'] as List<TvType>,
            description['language'] as String);

  @override
  Future<List<SearchResponse>> search(String query) async {
    final List<SearchResponse> responses = await _host
        .run(_script, 'search', [query]).first as List<SearchResponse>;
    for (final SearchResponse response in responses) {
      // A script must not answer for another provider.
      response.apiName = name;
    }
    return responses;
  }

  @override
  Future<FetchResponse> fetch(SearchResponse searchResponse) async {
    final FetchResponse response = await _host
        .run(_script, 'fetch', [searchResponse]).first as FetchResponse;
    if (response.apiName != name) {
      throw ScriptException('The apiName of a response must be "$name"');
    }
    // The app builds one widget per season.
    if (response is TvFetchResponse && response.seasons > 1000) {
      throw ScriptException('$name returned too many seasons');
    }
    return response;
  }

  @override
  Stream<LinkResponse> load(LoadRequest loadRequest) =>
      _host.run(_script, 'load', [loadRequest]).cast<LinkResponse>();
}

class ScriptExtractor extends Extractor {
  final ScriptHost _host;
  final String _script;

  ScriptExtractor(this._host, this._script, Map<String, Object?> description)
      : super(description['name'] as String, description['mainUrl'] as String,
            description['url'] as String,
            altUrls: description['altUrls'] as List<String>?);

  @override
  Stream<LinkResponse> extract(String url, {Map<String, String>? headers}) =>
      _host.run(_script, 'extract', [url, headers]).cast<LinkResponse>();
}

/// What became of a script.
class ScriptStatus {
  /// The file name, preceded by the folder of the repository if there is one.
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

  List<ScriptStatus> statuses = const [];

  /// Why the last update of a repository failed, by its url.
  final Map<String, String> updateErrors = {};

  late final ScriptHost _host = ScriptHost(_handleRequest);

  /// The last operation, see [_exclusive].
  Future<void> _last = Future.value();

  /// The url of each imported repository with its current commit.
  Map<String, String> get repositories => Map<String, String>.from(
      Settings().get(Settings.scriptRepositories, const {}) as Map);

  /// The folder for scripts, which is created if necessary.
  Future<Directory> folder() async {
    // The documents of an Android app are invisible to the user, unlike this.
    final Directory parent =
        (Platform.isAndroid ? await getExternalStorageDirectory() : null) ??
            await getApplicationDocumentsDirectory();
    return Directory('${parent.path}${Platform.pathSeparator}viddroid_scripts')
        .create(recursive: true);
  }

  /// What the app does when it starts. Never throws.
  Future<void> start([Directory? directory]) async {
    // The scripts which are already there must not wait for the network.
    await load(directory);
    if (Settings().get(Settings.updateScripts, false) as bool) {
      await updateRepositories(directory);
    }
  }

  /// (Re)loads all scripts from [directory], by default from [folder].
  /// Never throws, failures are logged and end up in [statuses].
  Future<void> load([Directory? directory]) =>
      _exclusive(() => _load(directory));

  /// Downloads the scripts of the git repository at [url] and loads them.
  Future<void> importRepository(String url, [Directory? directory]) =>
      _exclusive(() async {
        await _download(GitRepository(url), directory);
        await _load(directory);
      });

  /// Downloads all repositories which have changed. Never throws, failures are
  /// logged and end up in [updateErrors].
  Future<void> updateRepositories([Directory? directory]) =>
      _exclusive(() async {
        bool changed = false;
        for (final MapEntry<String, String> entry in repositories.entries) {
          try {
            final GitRepository repository = GitRepository(entry.key);
            final Directory files =
                await _repositoryFolder(repository, directory);
            if (await repository.head() != entry.value ||
                !await files.exists()) {
              await _download(repository, directory);
              changed = true;
            }
            updateErrors.remove(entry.key);
          } catch (e, s) {
            logger.e('Could not update ${entry.key}', error: e, stackTrace: s);
            updateErrors[entry.key] = e.toString();
          }
        }
        if (changed) await _load(directory);
      });

  /// Deletes the scripts of an imported repository.
  Future<void> removeRepository(String url, [Directory? directory]) =>
      _exclusive(() async {
        final Directory files =
            await _repositoryFolder(GitRepository(url), directory);
        if (await files.exists()) await files.delete(recursive: true);
        updateErrors.remove(url);
        Settings().saveSetting(
            Settings.scriptRepositories, repositories..remove(url));
        await _load(directory);
      });

  /// Runs one operation after the other, as all of them change the same files.
  Future<void> _exclusive(Future<void> Function() operation) {
    final Future<void> result = _last.then((_) => operation());
    _last = result.catchError((_) {});
    return result;
  }

  Future<Directory> _repositoryFolder(
          GitRepository repository, Directory? directory) async =>
      Directory('${(directory ?? await folder()).path}'
          '${Platform.pathSeparator}${repository.folderName}');

  Future<void> _download(GitRepository repository, Directory? directory) async {
    final (String commit, Map<String, String> scripts) =
        await repository.download();
    if (scripts.isEmpty) {
      throw const ScriptException('There are no scripts in this repository');
    }
    // The old files are kept until all of the new ones are written.
    final Directory files = await _repositoryFolder(repository, directory);
    final Directory newFiles = Directory('${files.path}.new');
    if (await newFiles.exists()) await newFiles.delete(recursive: true);
    await newFiles.create(recursive: true);
    for (final MapEntry<String, String> script in scripts.entries) {
      await File('${newFiles.path}${Platform.pathSeparator}${script.key}')
          .writeAsString(script.value);
    }
    if (await files.exists()) await files.delete(recursive: true);
    await newFiles.rename(files.path);

    Settings().saveSetting(
        Settings.scriptRepositories, {...repositories, repository.url: commit});
    updateErrors.remove(repository.url);
    logger.i('Downloaded ${scripts.length} scripts from ${repository.url}, '
        'commit $commit');
  }

  Future<void> _load(Directory? directory) async {
    Providers().siteProviders.removeWhere((e) => e is ScriptProvider);
    Extractors().extractors.removeWhere((e) => e is ScriptExtractor);
    _host.clear();

    final List<ScriptStatus> statuses = [];
    Future<void> loadFolder(Directory folder, String prefix) async {
      try {
        final List<File> files = (await folder
            .list()
            .where((e) => e is File && e.path.endsWith('.dart'))
            .cast<File>()
            .toList())
          ..sort((a, b) => a.path.compareTo(b.path));
        for (final File file in files) {
          statuses.add(
              await _loadScript(file, prefix + file.uri.pathSegments.last));
        }
      } catch (e, s) {
        logger.e('Could not read $folder', error: e, stackTrace: s);
        statuses.add(ScriptStatus.failed(
            prefix.isEmpty ? 'Scripts folder' : prefix, e.toString()));
      }
    }

    try {
      await loadFolder(directory ?? await folder(), '');
      for (final String url in repositories.keys) {
        final GitRepository repository = GitRepository(url);
        await loadFolder(await _repositoryFolder(repository, directory),
            '${repository.folderName}/');
      }
    } catch (e, s) {
      logger.e('Could not load the scripts', error: e, stackTrace: s);
      statuses.add(ScriptStatus.failed('Scripts folder', e.toString()));
    }
    this.statuses = statuses;
    ScriptLog().keep(statuses.map((e) => e.fileName));
  }

  Future<ScriptStatus> _loadScript(File file, String fileName) async {
    try {
      final Map<String, Object?> description =
          await _host.load(fileName, await file.readAsString());
      if (description['kind'] == 'provider') {
        _addProvider(ScriptProvider(_host, fileName, description));
      } else {
        _addExtractor(ScriptExtractor(_host, fileName, description));
      }
      ScriptLog().add(fileName, Level.info, 'The script has been loaded');
      return ScriptStatus.loaded(fileName, description['name'] as String,
          description['kind'] as String);
    } catch (e, s) {
      logger.e('Could not load the script $fileName', error: e, stackTrace: s);
      ScriptLog().add(fileName, Level.error, 'Could not be loaded: $e');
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

  Future<Object?> _handleRequest(String method, List<Object?> args) =>
      switch (method) {
        'http' => _http(args[0] as String, args[1] as String, args[2],
            args[3] as Map<String, String>?),
        'extract' =>
          _extract(args[0] as String, args[1] as Map<String, String>?),
        _ => throw ArgumentError.value(method, 'method'),
      };

  Future<HttpResponse> _http(String method, String url, Object? body,
      Map<String, String>? headers) async {
    final Uri uri = Uri.parse(url);
    if (!uri.isScheme('http') && !uri.isScheme('https')) {
      throw ScriptException('Not a http(s) url: $url');
    }
    final Response<String> response = await limitedRequest<String>(method, url,
        body: body, headers: headers, responseType: ResponseType.plain);
    return HttpResponse(response.statusCode!, response.realUri.toString(),
        response.data ?? '', {
      for (final MapEntry<String, List<String>> header
          in response.headers.map.entries)
        header.key: header.value.join(', ')
    });
  }

  Future<List<LinkResponse>> _extract(
          String url, Map<String, String>? headers) async =>
      await Extractors()
          .findExtractor(url.extractMainUrl)
          ?.extract(url, headers: headers)
          .toList() ??
      [];
}
