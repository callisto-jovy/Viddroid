// The library which custom scripts import, see docs/scripting.md.
//
// It is compiled by dart_eval together with the script and runs in the
// script's isolate, never in the app itself.
import 'dart:convert';

import 'package:viddroid/extractor/extractor.dart';
import 'package:viddroid/provider/provider.dart';
import 'package:viddroid/scripting/codec.dart';
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/search.dart';

export 'package:viddroid/extractor/extractor.dart';
export 'package:viddroid/provider/provider.dart';
export 'package:viddroid/util/capsules/fetch.dart';
export 'package:viddroid/util/capsules/link.dart';
export 'package:viddroid/util/capsules/media.dart';
export 'package:viddroid/util/capsules/search.dart';
export 'package:viddroid/util/capsules/subtitle.dart';

class HttpResponse {
  final int statusCode;

  /// The url after all redirects.
  final String url;
  final String body;

  /// Header names are lowercase, repeated headers are joined with a comma.
  final Map<String, String> headers;

  HttpResponse(this.statusCode, this.url, this.body, this.headers);
}

/// Throws if the server does not answer with a 2xx status.
Future<HttpResponse> httpGet(String url, {Map<String, String>? headers}) =>
    _http('GET', url, null, headers);

/// A [Map] as [body] is sent as JSON, or as a form if the content-type header
/// is `application/x-www-form-urlencoded`.
Future<HttpResponse> httpPost(String url, Object? body,
        {Map<String, String>? headers}) =>
    _http('POST', url, body, headers);

Future<HttpResponse> _http(String method, String url, Object? body,
    Map<String, String>? headers) async {
  final dynamic json = await _request('http', [method, url, body, headers]);
  return HttpResponse(json['statusCode'] as int, json['url'] as String,
      json['body'] as String, Map<String, String>.from(json['headers'] as Map));
}

/// Hands [url] to the extractor (built-in or script) for its host.
/// Returns an empty list if there is none.
Future<List<LinkResponse>> extractLinks(String url,
    {Map<String, String>? headers}) async {
  final dynamic json = await _request('extract', [url, headers]);
  return [for (final dynamic link in json as List) decodeLinkResponse(link)];
}

/// Parses a HTML document or fragment and returns its root element.
Element parseHtml(String html) => Element._(_html('parse', html, null)!);

/// The part of package:html's Element that scripts can use.
class Element {
  final Object _node;

  Element._(this._node);

  Element? querySelector(String selector) {
    final Object? node = _html('querySelector', _node, selector);
    return node == null ? null : Element._(node);
  }

  List<Element> querySelectorAll(String selector) => [
        for (final Object node
            in _html('querySelectorAll', _node, selector) as List)
          Element._(node)
      ];

  List<Element> get children => [
        for (final Object node in _html('children', _node, null) as List)
          Element._(node)
      ];

  Map<String, String> get attributes =>
      Map<String, String>.from(_html('attributes', _node, null) as Map);

  String get text => _html('text', _node, null) as String;

  String get innerHtml => _html('innerHtml', _node, null) as String;

  String get outerHtml => _html('outerHtml', _node, null) as String;
}

/// Everything below connects the script with the app and is not meant for
/// scripts. A script which calls it can only break itself.

late Function _requestHost;
late Function _htmlHost;

void connectHost(Function request, Function html) {
  _requestHost = request;
  _htmlHost = html;
}

Future<dynamic> _request(String method, List<Object?> args) async =>
    jsonDecode(await _requestHost(method, jsonEncode(args)) as String);

Object? _html(String operation, Object node, String? selector) =>
    _htmlHost(operation, node, selector);

/// Runs [method] of a [SiteProvider] or an [Extractor]. The arguments and
/// every result are JSON.
Stream<String> invokeScript(Object? script, String method, String args) async* {
  final dynamic json = jsonDecode(args);
  if (method == 'describe') {
    yield jsonEncode(_describe(script));
  } else if (method == 'search') {
    final SiteProvider provider = script as SiteProvider;
    final List<SearchResponse> responses =
        await provider.search(json[0] as String);
    yield jsonEncode([
      for (final SearchResponse response in responses)
        encodeSearchResponse(response)
    ]);
  } else if (method == 'fetch') {
    final SiteProvider provider = script as SiteProvider;
    yield jsonEncode(encodeFetchResponse(await provider
        .fetch(decodeSearchResponse(json[0] as Map, provider.name))));
  } else if (method == 'load') {
    final SiteProvider provider = script as SiteProvider;
    await for (final LinkResponse link
        in provider.load(decodeLoadRequest(json[0] as Map, provider.name))) {
      yield jsonEncode(encodeLinkResponse(link));
    }
  } else if (method == 'extract') {
    final Extractor extractor = script as Extractor;
    await for (final LinkResponse link in extractor.extract(json[0] as String,
        headers: json[1] == null
            ? null
            : Map<String, String>.from(json[1] as Map))) {
      yield jsonEncode(encodeLinkResponse(link));
    }
  }
}

Map<String, dynamic> _describe(Object? script) {
  if (script is SiteProvider) {
    return {
      'kind': 'provider',
      'name': script.name,
      'mainUrl': script.mainUrl,
      'types': [for (final type in script.types) type.name],
      'language': script.language,
    };
  }
  if (script is Extractor) {
    return {
      'kind': 'extractor',
      'name': script.name,
      'mainUrl': script.mainUrl,
      'url': script.url,
      'altUrls': script.altUrls,
    };
  }
  throw ArgumentError('create() must return a SiteProvider or an Extractor');
}
