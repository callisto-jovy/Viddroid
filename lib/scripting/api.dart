// The functions and classes of this app that scripts can use, see
// docs/scripting.md. This code runs in the isolate of the scripts.
//
// The @Bind annotation works for functions as well, its declaration is outdated.
// ignore_for_file: invalid_annotation_target
import 'dart:async';

import 'package:eval_annotation/eval_annotation.dart';
import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html;
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/media.dart';

export 'package:viddroid/extractor/extractor.dart';
export 'package:viddroid/provider/provider.dart';
export 'package:viddroid/util/capsules/fetch.dart';
export 'package:viddroid/util/capsules/link.dart';
export 'package:viddroid/util/capsules/media.dart';
export 'package:viddroid/util/capsules/search.dart';
export 'package:viddroid/util/capsules/subtitle.dart';

/// Asks the app's isolate to do something. Found in the [Zone] of the call, so
/// that the app knows on whose behalf it acts.
typedef AppRequest = Future<Object?> Function(
    String method, List<Object?> args);

Future<Object?> _request(String method, List<Object?> args) =>
    (Zone.current[AppRequest] as AppRequest)(method, args);

@Bind()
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
@Bind()
Future<HttpResponse> httpGet(String url,
        {Map<String, String>? headers}) async =>
    await _request('http', ['GET', url, null, headers]) as HttpResponse;

/// A [Map] as [body] is sent as JSON, or as a form if the content-type header
/// is `application/x-www-form-urlencoded`.
@Bind()
Future<HttpResponse> httpPost(String url, Object? body,
        {Map<String, String>? headers}) async =>
    await _request('http', ['POST', url, body, headers]) as HttpResponse;

/// Hands [url] to the extractor (built-in or script) for its host.
/// Returns an empty list if there is none.
@Bind()
Future<List<LinkResponse>> extractLinks(String url,
        {Map<String, String>? headers}) async =>
    await _request('extract', [url, headers]) as List<LinkResponse>;

/// The quality for a height such as '720', as scripts cannot use the values of
/// an enum.
@Bind()
MediaQuality parseQuality(String? height) =>
    MediaQualityExtension.fromString(height);

/// Parses a HTML document or fragment and returns its root element.
@Bind()
HtmlElement parseHtml(String text) =>
    HtmlElement._(html.parse(text).documentElement!);

/// The part of package:html's Element that scripts can use.
@Bind()
class HtmlElement {
  final dom.Element _node;

  HtmlElement._(this._node);

  HtmlElement? querySelector(String selector) {
    final dom.Element? node = _node.querySelector(selector);
    return node == null ? null : HtmlElement._(node);
  }

  List<HtmlElement> querySelectorAll(String selector) =>
      _node.querySelectorAll(selector).map(HtmlElement._).toList();

  List<HtmlElement> get children => _node.children.map(HtmlElement._).toList();

  Map<String, String> get attributes =>
      _node.attributes.map((key, value) => MapEntry(key.toString(), value));

  String get text => _node.text;

  String get innerHtml => _node.innerHtml;

  String get outerHtml => _node.outerHtml;
}
