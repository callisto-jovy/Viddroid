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
      for (final Element link in parseHtml(response.body).querySelectorAll('a.movie'))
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

Complete scripts are in [examples/scripts](../examples/scripts). They search the
Internet Archive, and the provider needs the extractor. Inside of this repository
an IDE completes and checks scripts like any other file.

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
  name, whatever `apiName` they have.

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
| `parseHtml(html)`                  | Returns the root `Element`                                               |

An `Element` has `querySelector`, `querySelectorAll`, `children`, `attributes`,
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
- **Time:** a script which computes for 30 seconds without a pause is stopped.
  Waiting for a request does not count. It starts anew with the next call, so
  do not rely on fields to keep a state.
- **Size:** responses are limited to 32 MB, and are always text.

## Security

Each script runs in an isolate of its own, without any dart_eval permission. It
cannot read files, start processes or use the code of the app. Only JSON is
exchanged.

A script **can** request any http(s) address, including those in your local
network, and shares the cookies of the app. It also decides which links are
played. Only install scripts you trust.
