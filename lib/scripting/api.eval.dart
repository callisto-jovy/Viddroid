// ignore_for_file: unused_import, unnecessary_import
// ignore_for_file: always_specify_types, avoid_redundant_argument_values
// ignore_for_file: sort_constructors_first
// ignore_for_file: no_leading_underscores_for_local_identifiers
// ignore_for_file: prefer_is_empty
// ignore_for_file: undefined_hidden_name
// ignore_for_file: dead_code, unused_local_variable
// ignore_for_file: unnecessary_type_check, unnecessary_non_null_assertion
// ignore_for_file: unnecessary_cast
// ignore_for_file: sdk_version_since
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: argument_type_not_assignable_to_error_handler
// ignore_for_file: avoid_function_literals_in_foreach_calls

import 'package:dart_eval/dart_eval.dart';
import 'package:dart_eval/dart_eval_bridge.dart';

import 'api.dart';

import 'dart:async';

import 'package:html/dom.dart';
import 'package:html/parser.dart';
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:dart_eval/stdlib/core.dart';
import 'package:dart_eval/src/eval/utils/wrap_helper.dart';
import 'package:dart_eval/stdlib/async.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';
import 'package:viddroid/scripting/api.eval.dart';
import 'package:dart_eval/src/eval/runtime/typed/typed_interop.dart';
import 'package:viddroid/util/capsules/link.eval.dart';
import 'package:viddroid/util/capsules/media.eval.dart';

/// dart_eval wrapper binding for [HttpResponse]
class $HttpResponse implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/scripting/api.dart',
      'HttpResponse.',
      $HttpResponse.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$HttpResponse]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/scripting/api.dart',
    'HttpResponse',
  );

  /// Compile-time type declaration of [$HttpResponse]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$HttpResponse]
  static const $declaration = BridgeClassDef(
    BridgeClassType($type),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'statusCode',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
              false,
            ),
            BridgeParameter(
              'url',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'body',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'headers',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.map, [
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                ]),
              ),
              false,
            ),
          ],
        ),
      ),
    },
    fields: {
      'statusCode': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
      ),
      'url': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'body': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'headers': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.map, [
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
          ]),
        ),
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [HttpResponse.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3 = (c as List<Object?>)[1] as $Value?;

    return $HttpResponse.wrap(
      HttpResponse(
        (r as $int).$value,
        (s as $String).$value,
        (_arg2 as $String).$value,
        (_arg3!.$reified as Map).cast<String, String>(),
      ),
    );
  }

  final $Instance _superclass;

  @override
  final HttpResponse $value;

  @override
  HttpResponse get $reified => $value;

  /// Wrap a [HttpResponse] in a [$HttpResponse]
  $HttpResponse.wrap(this.$value) : _superclass = $Object($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'statusCode':
        final _statusCode = $value.statusCode;
        return $int(_statusCode);
      case 'url':
        final _url = $value.url;
        return $String(_url);
      case 'body':
        final _body = $value.body;
        return $String(_body);
      case 'headers':
        final _headers = $value.headers;
        return wrapMap(
          _headers,
          (key, value) => MapEntry($String(key), $String(value)),
        );
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}

/// dart_eval function wrapper binding for [httpGet]
class $httpGetFn {
  const $httpGetFn();

  static void configureForRuntime(Runtime runtime) {
    return runtime.registerBridgeFuncRegisters(
      'package:viddroid/scripting/api.dart',
      'httpGet',
      $httpGetFn.callRegisters,
    );
  }

  static const $declaration = BridgeFunctionDeclaration(
    'package:viddroid/scripting/api.dart',
    'httpGet',
    BridgeFunctionDef(
      returns: BridgeTypeAnnotation(
        BridgeTypeRef(CoreTypes.future, [
          BridgeTypeAnnotation(
            BridgeTypeRef(
              BridgeTypeSpec(
                'package:viddroid/scripting/api.dart',
                'HttpResponse',
              ),
            ),
          ),
        ]),
      ),
      params: [
        BridgeParameter(
          'url',
          BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
          false,
        ),
      ],
      namedParams: [
        BridgeParameter(
          'headers',
          BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.map, [
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
            ]),
            nullable: true,
          ),
          true,
        ),
      ],
    ),
  );
  static $Value? callRegisters(
    Runtime runtime,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final result = httpGet(
      (r as $String).$value,
      headers:
          ((s is $Value ? s : null)?.$reified as Map?)?.cast<String, String>(),
    );
    return $Future.wrap(
      result.then((e) => $HttpResponse.wrap(e)),
      runtime: runtime,
      runtimeTypeId: runtime.internParameterizedType(CoreTypes.future, [
        runtime.lookupType(
          BridgeTypeSpec('package:viddroid/scripting/api.dart', 'HttpResponse'),
        ),
      ]),
    );
  }
}

/// dart_eval function wrapper binding for [httpPost]
class $httpPostFn {
  const $httpPostFn();

  static void configureForRuntime(Runtime runtime) {
    return runtime.registerBridgeFuncRegisters(
      'package:viddroid/scripting/api.dart',
      'httpPost',
      $httpPostFn.callRegisters,
    );
  }

  static const $declaration = BridgeFunctionDeclaration(
    'package:viddroid/scripting/api.dart',
    'httpPost',
    BridgeFunctionDef(
      returns: BridgeTypeAnnotation(
        BridgeTypeRef(CoreTypes.future, [
          BridgeTypeAnnotation(
            BridgeTypeRef(
              BridgeTypeSpec(
                'package:viddroid/scripting/api.dart',
                'HttpResponse',
              ),
            ),
          ),
        ]),
      ),
      params: [
        BridgeParameter(
          'url',
          BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
          false,
        ),
        BridgeParameter(
          'body',
          BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.object), nullable: true),
          false,
        ),
      ],
      namedParams: [
        BridgeParameter(
          'headers',
          BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.map, [
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
            ]),
            nullable: true,
          ),
          true,
        ),
      ],
    ),
  );
  static $Value? callRegisters(
    Runtime runtime,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final result = httpPost(
      (r as $String).$value,
      TypedInterop.exportExternal((s as $Value?), runtime: runtime) as Object?,
      headers:
          ((c is $Value ? c : null)?.$reified as Map?)?.cast<String, String>(),
    );
    return $Future.wrap(
      result.then((e) => $HttpResponse.wrap(e)),
      runtime: runtime,
      runtimeTypeId: runtime.internParameterizedType(CoreTypes.future, [
        runtime.lookupType(
          BridgeTypeSpec('package:viddroid/scripting/api.dart', 'HttpResponse'),
        ),
      ]),
    );
  }
}

/// dart_eval function wrapper binding for [extractLinks]
class $extractLinksFn {
  const $extractLinksFn();

  static void configureForRuntime(Runtime runtime) {
    return runtime.registerBridgeFuncRegisters(
      'package:viddroid/scripting/api.dart',
      'extractLinks',
      $extractLinksFn.callRegisters,
    );
  }

  static const $declaration = BridgeFunctionDeclaration(
    'package:viddroid/scripting/api.dart',
    'extractLinks',
    BridgeFunctionDef(
      returns: BridgeTypeAnnotation(
        BridgeTypeRef(CoreTypes.future, [
          BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.list, [
              BridgeTypeAnnotation(
                BridgeTypeRef(
                  BridgeTypeSpec(
                    'package:viddroid/util/capsules/link.dart',
                    'LinkResponse',
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
      params: [
        BridgeParameter(
          'url',
          BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
          false,
        ),
      ],
      namedParams: [
        BridgeParameter(
          'headers',
          BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.map, [
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
            ]),
            nullable: true,
          ),
          true,
        ),
      ],
    ),
  );
  static $Value? callRegisters(
    Runtime runtime,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final result = extractLinks(
      (r as $String).$value,
      headers:
          ((s is $Value ? s : null)?.$reified as Map?)?.cast<String, String>(),
    );
    return $Future.wrap(
      result.then(
        (e) => $List.view(
          e,
          (e) => $LinkResponse.wrap(e),
          runtime: runtime,
          runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
            runtime.lookupType(
              BridgeTypeSpec(
                'package:viddroid/util/capsules/link.dart',
                'LinkResponse',
              ),
            ),
          ]),
        ),
      ),
      runtime: runtime,
      runtimeTypeId: runtime.internParameterizedType(CoreTypes.future, [
        runtime.internParameterizedType(CoreTypes.list, [
          runtime.lookupType(
            BridgeTypeSpec(
              'package:viddroid/util/capsules/link.dart',
              'LinkResponse',
            ),
          ),
        ]),
      ]),
    );
  }
}

/// dart_eval function wrapper binding for [parseQuality]
class $parseQualityFn {
  const $parseQualityFn();

  static void configureForRuntime(Runtime runtime) {
    return runtime.registerBridgeFuncRegisters(
      'package:viddroid/scripting/api.dart',
      'parseQuality',
      $parseQualityFn.callRegisters,
    );
  }

  static const $declaration = BridgeFunctionDeclaration(
    'package:viddroid/scripting/api.dart',
    'parseQuality',
    BridgeFunctionDef(
      returns: BridgeTypeAnnotation(
        BridgeTypeRef(
          BridgeTypeSpec(
            'package:viddroid/util/capsules/media.dart',
            'MediaQuality',
          ),
        ),
      ),
      params: [
        BridgeParameter(
          'height',
          BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string), nullable: true),
          false,
        ),
      ],
    ),
  );
  static $Value? callRegisters(
    Runtime runtime,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final result = parseQuality((r as $Value?)!.$value);
    return $MediaQuality.wrap(result);
  }
}

/// dart_eval function wrapper binding for [parseHtml]
class $parseHtmlFn {
  const $parseHtmlFn();

  static void configureForRuntime(Runtime runtime) {
    return runtime.registerBridgeFuncRegisters(
      'package:viddroid/scripting/api.dart',
      'parseHtml',
      $parseHtmlFn.callRegisters,
    );
  }

  static const $declaration = BridgeFunctionDeclaration(
    'package:viddroid/scripting/api.dart',
    'parseHtml',
    BridgeFunctionDef(
      returns: BridgeTypeAnnotation(
        BridgeTypeRef(
          BridgeTypeSpec('package:viddroid/scripting/api.dart', 'HtmlElement'),
        ),
      ),
      params: [
        BridgeParameter(
          'text',
          BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
          false,
        ),
      ],
    ),
  );
  static $Value? callRegisters(
    Runtime runtime,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final result = parseHtml((r as $String).$value);
    return $HtmlElement.wrap(result);
  }
}

/// dart_eval wrapper binding for [HtmlElement]
class $HtmlElement implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {}

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$HtmlElement]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/scripting/api.dart',
    'HtmlElement',
  );

  /// Compile-time type declaration of [$HtmlElement]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$HtmlElement]
  static const $declaration = BridgeClassDef(
    BridgeClassType($type),
    constructors: {},
    methods: {
      'querySelector': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type, nullable: true),
          params: [
            BridgeParameter(
              'selector',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
        ),
      ),
      'querySelectorAll': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.list, [BridgeTypeAnnotation($type)]),
          ),
          params: [
            BridgeParameter(
              'selector',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
        ),
      ),
    },
    getters: {
      'children': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.list, [BridgeTypeAnnotation($type)]),
          ),
        ),
      ),
      'attributes': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.map, [
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
            ]),
          ),
        ),
      ),
      'text': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
        ),
      ),
      'innerHtml': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
        ),
      ),
      'outerHtml': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
        ),
      ),
    },
    bridge: false,
    wrap: true,
  );

  final $Instance _superclass;

  @override
  final HtmlElement $value;

  @override
  HtmlElement get $reified => $value;

  /// Wrap a [HtmlElement] in a [$HtmlElement]
  $HtmlElement.wrap(this.$value) : _superclass = $Object($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'children':
        final _children = $value.children;
        return $List.view(
          _children,
          (e) => $HtmlElement.wrap(e),
          runtime: runtime,
          runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
            runtime.lookupType(
              BridgeTypeSpec(
                'package:viddroid/scripting/api.dart',
                'HtmlElement',
              ),
            ),
          ]),
        );
      case 'attributes':
        final _attributes = $value.attributes;
        return wrapMap(
          _attributes,
          (key, value) => MapEntry($String(key), $String(value)),
        );
      case 'text':
        final _text = $value.text;
        return $String(_text);
      case 'innerHtml':
        final _innerHtml = $value.innerHtml;
        return $String(_innerHtml);
      case 'outerHtml':
        final _outerHtml = $value.outerHtml;
        return $String(_outerHtml);
      case 'querySelector':
        return $Closure(__querySelector.func, this);

      case 'querySelectorAll':
        return $Closure(__querySelectorAll.func, this);
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  static const $Function __querySelector = $Function(_querySelector);
  static $Value? _querySelector(
    Runtime runtime,
    $Value? target,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final self = target! as $HtmlElement;
    final result = self.$value.querySelector((r as $String).$value);
    return result == null ? const $null() : $HtmlElement.wrap(result);
  }

  static const $Function __querySelectorAll = $Function(_querySelectorAll);
  static $Value? _querySelectorAll(
    Runtime runtime,
    $Value? target,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final self = target! as $HtmlElement;
    final result = self.$value.querySelectorAll((r as $String).$value);
    return $List.view(
      result,
      (e) => $HtmlElement.wrap(e),
      runtime: runtime,
      runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
        runtime.lookupType(
          BridgeTypeSpec('package:viddroid/scripting/api.dart', 'HtmlElement'),
        ),
      ]),
    );
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}
