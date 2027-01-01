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

import 'extractor.dart';
import '../util/capsules/link.dart';

import 'package:dart_eval/src/eval/runtime/typed/typed_interop.dart';
import 'package:dart_eval/stdlib/core.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';
import 'package:dart_eval/src/eval/utils/wrap_helper.dart';

/// dart_eval bridge binding for [Extractor]
class $Extractor$bridge extends Extractor with $Bridge<Extractor> {
  /// Forwarded constructor for [Extractor.new]
  $Extractor$bridge(super.name, super.mainUrl, super.url, {super.altUrls});

  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/extractor/extractor.dart',
      'Extractor.',
      $Extractor$bridge.$new,
      isBridge: true,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$Extractor$bridge]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/extractor/extractor.dart',
    'Extractor',
  );

  /// Compile-time type declaration of [$Extractor$bridge]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$Extractor]
  static const $declaration = BridgeClassDef(
    BridgeClassType($type, isAbstract: true),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'name',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'mainUrl',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'url',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'altUrls',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.list, [
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                ]),
                nullable: true,
              ),
              true,
            ),
          ],
        ),
      ),
    },
    methods: {
      'extract': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.stream, [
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
        isAbstract: true,
      ),
    },
    fields: {
      'name': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'mainUrl': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'url': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'altUrls': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.list, [
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
          ]),
          nullable: true,
        ),
      ),
    },
    bridge: true,
    wrap: false,
  );

  /// Proxy for the [Extractor.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3OrNull = c is List && c.length > 1 ? c[1] as $Value? : null;

    return $Extractor$bridge(
      (r as $String).$value,
      (s as $String).$value,
      (_arg2 as $String).$value,
      altUrls: (TypedInterop.exportExternal(
        _arg3OrNull,
        runtime: runtime,
      ) as List?)?.cast<String>(),
    );
  }

  @override
  $Value? $bridgeGet(String identifier) {
    final runtime = $runtime;
    switch (identifier) {
      case 'name':
        final _name = super.name;
        return $String(_name);

      case 'mainUrl':
        final _mainUrl = super.mainUrl;
        return $String(_mainUrl);

      case 'url':
        final _url = super.url;
        return $String(_url);

      case 'altUrls':
        final _altUrls = super.altUrls;
        return _altUrls == null
            ? const $null()
            : $List.view(
                _altUrls,
                (e) => $String(e),
                runtime: runtime,
                runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
                  runtime.lookupType(CoreTypes.string),
                ]),
              );
    }
    return $bridgeGetObject(
      identifier,
      hashCode: () => super.hashCode,
      equals: (other) => super == other,
      toString: () => super.toString(),
    );
  }

  @override
  void $bridgeSet(String identifier, $Value value) {}

  @override
  String get name => $_get('name');

  @override
  String get mainUrl => $_get('mainUrl');

  @override
  String get url => $_get('url');

  @override
  List<String>? get altUrls {
    final result = $_get('altUrls') as List?;
    return result?.cast<String>();
  }

  @override
  Stream<LinkResponse> extract(String url, {Map<String, String>? headers}) {
    final runtime = $runtime;
    return $_invoke('extract', [
      $String(url),
      headers == null
          ? const $null()
          : wrapMap(
              headers,
              (key, value) => MapEntry($String(key), $String(value)),
            ),
    ]);
  }
}
