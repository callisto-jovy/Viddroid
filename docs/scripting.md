# Custom scripts

Scripts add providers and extractors to Viddroid. They are written in Dart and
run by [dart_eval](https://pub.dev/packages/dart_eval), so the app does not have
to be rebuilt.

## Installing a script

1. Open *Settings → Custom scripts*. The first entry is the scripts folder,
   selecting it copies the path:
   - Windows, Linux: `viddroid_scripts` in your documents.
   - macOS: `viddroid_scripts` in the documents of the app's container
     (`~/Library/Containers/<app id>/Data/Documents`), as the app is sandboxed.
   - Android TV: `/sdcard/Android/data/com.example.viddroid/files/viddroid_scripts`,
     e.g. with `adb push my_provider.dart <folder>/`.
2. Put the `.dart` file into the folder. Subfolders are ignored.
3. Select *Reload scripts*, or restart the app. Every script is listed with its
   name, or with the reason why it could not be loaded.
4. Select new providers under *Settings → Selected providers*. Extractors are
   used without being selected.

## Importing from a git repository

Enter the address of a repository under *Import from a git repository*, e.g.
`https://github.com/<user>/<repository>`. Select an imported repository to
remove it.

- The repository must be public and reachable with `https`.
- The app takes the newest commit of the default branch, and from it the `.dart`
  files of the folder `scripts`, or of the top level if there is no such folder.
  Subfolders and links are ignored, as are files with names other than letters,
  digits, spaces, `.`, `_` and `-`.
- *Update repositories* looks for a new commit. It replaces all files of the
  repository, including your own changes to them.
- *Update on every start* does so each time the app starts, for all repositories.
  The app does not wait for it, and keeps the old version if it fails. It is off
  by default, as it runs new code that nobody on your side has looked at.

## Writing a script

One file defines one provider or one extractor. It imports the API and has a
function `create` which returns it:

```dart
import 'package:viddroid/scripting/api.dart';

SiteProvider create() => MyProvider();

class MyProvider extends SiteProvider {
  MyProvider() : super('My site', 'https://my.site', [TvType.movie], 'en');

  @override
  Future<List<SearchResponse>> search(String query) async {
    final HttpResponse response = await httpGet('$mainUrl/search?q=$query');
    return [
      for (final HtmlElement link in parseHtml(response.body).querySelectorAll('a.movie'))
        MovieSearchResponse(link.text, link.attributes['href']!, name)
    ];
  }

  @override
  Future<FetchResponse> fetch(SearchResponse searchResponse) async =>
      MovieFetchResponse(searchResponse.title, searchResponse.url, name,
          TvType.movie, searchResponse.url);

  @override
  Stream<LinkResponse> load(LoadRequest loadRequest) async* {
    // loadRequest.data is the last argument from above.
    for (final LinkResponse link in await extractLinks(loadRequest.data)) {
      yield link;
    }
  }
}
```

Complete scripts are in [examples/scripts](../examples/scripts). They find the
videos and recordings of the Internet Archive, and the provider needs the
extractor. Inside of this repository an IDE completes and checks scripts like any
other file.

### Provider

| Method   | Called                     | Returns                                                              |
|----------|----------------------------|----------------------------------------------------------------------|
| `search` | for every search           | `MovieSearchResponse`s and `TvSearchResponse`s                       |
| `fetch`  | when a result is opened    | a `MovieFetchResponse`, or a `TvFetchResponse` with its `Episode`s   |
| `load`   | when a video is played     | `LinkResponse`s, the first one is played                             |

- The `data` of the `MovieFetchResponse` or `Episode` is passed on to `load`.
- Episodes and seasons start at 0. `load` gets a `TvLoadRequest` with `season`
  and `episode` for an episode, and a `MovieLoadRequest` otherwise.
- The name must be unique. The app always files results under the provider's own
  name, whatever `apiName` they have. Use `name` for the `apiName`, as `fetch` fails
  with another one.

### Extractor

An extractor turns the page of a video host into `LinkResponse`s. It is used for
links whose origin is `mainUrl` or one of `altUrls`, by scripts and by the
built-in providers. The built-in extractors take precedence, so a script for one
of their `mainUrl`s is rejected.

### Functions

| Function                           | Purpose                                                                  |
|------------------------------------|--------------------------------------------------------------------------|
| `httpGet(url, {headers})`          | Returns `statusCode`, `body`, `headers` and the `url` after redirects    |
| `httpPost(url, body, {headers})`   | The same. A map is sent as JSON, or as a form if `content-type` says so  |
| `extractLinks(url, {headers})`     | Asks the matching extractor, returns an empty list if there is none      |
| `parseHtml(html)`                  | Returns the root `HtmlElement`                                           |
| `parseQuality(height)`             | Returns the `MediaQuality` for a text such as `'720'`                    |

An `HtmlElement` has `querySelector`, `querySelectorAll`, `children`, `attributes`,
`text`, `innerHtml` and `outerHtml`. Requests use the app's proxy, user agent and
cookies, and throw if the answer is not a 2xx status.

## Limits

- **Imports:** only the API and `dart:async`, `dart:collection`, `dart:convert`,
  `dart:core`, `dart:math` and `dart:typed_data`. No packages, no `part`s and no
  second script file.
- **Language:** scripts are parsed with the newest Dart version, which does not
  allow `final` in front of parameters. Put `// @dart=2.17` into the first line
  to use it. dart_eval supports most of the language, but its checks are weaker
  than those of the Dart analyzer, so some mistakes only show up when the script
  runs. See its [feature table](https://pub.dev/packages/dart_eval#language-feature-support-table).
- **Maps of the app:** their type gets lost. To store `thumbnailHeaders`,
  `headers` or `attributes` in a `Map<String, String>`, or to pass them to a
  function of your own, add `.cast<String, String>()`. Reading them and passing
  them to the API works without it.
- **Enums of the app:** values such as `MediaQuality.p_720` work, but their
  fields, such as `quality`, do not.
- **Time:** all scripts share one isolate. If a script computes for 15 to 30
  seconds without a pause, all of them are stopped and their unfinished calls
  fail. They start anew with the next call, so do not rely on fields to keep a
  state. A call also fails if there is no result for two minutes.
- **Size:** responses are limited to 32 MB, and are always text.

## Finding errors

Select a script in *Custom scripts* to see its latest 200 messages:

- everything it prints with `print`, up to 500 lines per call,
- errors while it runs, with the functions of the script that led to them, but
  without lines, as dart_eval does not know them,
- the reason why it could not be loaded, with line and column for most mistakes.

Selecting a message copies it. The messages are kept until the app is closed or
the script is removed. Debug builds also write them to the console of the app.

## Security

The scripts run in an isolate of their own, without any dart_eval permission.
They cannot read files, start processes or use the code of the app, apart from
the API.

A script **can** request any http(s) address, including those in your local
network, and shares the cookies of the app. It also decides which links are
played. Only install scripts you trust.

## Changing the API

What scripts can use is marked with `@Bind`, see `lib/scripting/api.dart`. The
files `*.eval.dart` and `lib/eval_plugin.dart` are generated from it. After a
change of an annotated class or function, run this in the root of the project:

```bash
(cd tool/bindgen && dart pub get) && dart tool/bindgen/bin/bind.dart
```

The generator is a package of its own, as dart_eval 1.0.2 does not find the
annotations with the version of the analyzer that the app uses. Its version of
dart_eval must be the same as the one in `pubspec.lock`. A new library also has
to be added to `_apiExports` in `lib/scripting/script_worker.dart`.
