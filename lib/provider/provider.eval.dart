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

import 'provider.dart';
import '../util/capsules/fetch.dart';
import '../util/capsules/link.dart';
import '../util/capsules/media.dart';
import '../util/capsules/search.dart';

import 'package:dart_eval/src/eval/runtime/typed/typed_interop.dart';
import 'package:dart_eval/stdlib/core.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';
import 'package:viddroid/util/capsules/media.eval.dart';
import 'package:viddroid/util/capsules/search.eval.dart';
import 'package:viddroid/util/capsules/link.eval.dart';

import 'package:viddroid/util/capsules/media.dart' as bindgenNative0;

/// dart_eval bridge binding for [SiteProvider]
class $SiteProvider$bridge extends SiteProvider with $Bridge<SiteProvider> {
  /// Forwarded constructor for [SiteProvider.new]
  $SiteProvider$bridge(super.name, super.mainUrl, super.types, super.language);

  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/provider/provider.dart',
      'SiteProvider.',
      $SiteProvider$bridge.$new,
      isBridge: true,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$SiteProvider$bridge]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/provider/provider.dart',
    'SiteProvider',
  );

  /// Compile-time type declaration of [$SiteProvider$bridge]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$SiteProvider]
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
              'types',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.list, [
                  BridgeTypeAnnotation(
                    BridgeTypeRef(
                      BridgeTypeSpec(
                        'package:viddroid/util/capsules/media.dart',
                        'TvType',
                      ),
                    ),
                  ),
                ]),
              ),
              false,
            ),
            BridgeParameter(
              'language',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
        ),
      ),
    },
    methods: {
      'search': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.future, [
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.list, [
                  BridgeTypeAnnotation(
                    BridgeTypeRef(
                      BridgeTypeSpec(
                        'package:viddroid/util/capsules/search.dart',
                        'SearchResponse',
                      ),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
          params: [
            BridgeParameter(
              'query',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
        ),
        isAbstract: true,
      ),
      'fetch': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.future, [
              BridgeTypeAnnotation(
                BridgeTypeRef(
                  BridgeTypeSpec(
                    'package:viddroid/util/capsules/fetch.dart',
                    'FetchResponse',
                  ),
                ),
              ),
            ]),
          ),
          params: [
            BridgeParameter(
              'searchResponse',
              BridgeTypeAnnotation(
                BridgeTypeRef(
                  BridgeTypeSpec(
                    'package:viddroid/util/capsules/search.dart',
                    'SearchResponse',
                  ),
                ),
              ),
              false,
            ),
          ],
        ),
        isAbstract: true,
      ),
      'load': BridgeMethodDef(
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
              'loadRequest',
              BridgeTypeAnnotation(
                BridgeTypeRef(
                  BridgeTypeSpec(
                    'package:viddroid/util/capsules/link.dart',
                    'LoadRequest',
                  ),
                ),
              ),
              false,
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
      'types': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.list, [
            BridgeTypeAnnotation(
              BridgeTypeRef(
                BridgeTypeSpec(
                  'package:viddroid/util/capsules/media.dart',
                  'TvType',
                ),
              ),
            ),
          ]),
        ),
      ),
      'language': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
    },
    bridge: true,
    wrap: false,
  );

  /// Proxy for the [SiteProvider.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3 = (c as List<Object?>)[1] as $Value?;

    return $SiteProvider$bridge(
      (r as $String).$value,
      (s as $String).$value,
      (TypedInterop.exportExternal(_arg2, runtime: runtime) as List)
          .cast<bindgenNative0.TvType>(),
      (_arg3 as $String).$value,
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

      case 'types':
        final _types = super.types;
        return $List.view(
          _types,
          (e) => $TvType.wrap(e),
          runtime: runtime,
          runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
            runtime.lookupType(
              BridgeTypeSpec(
                'package:viddroid/util/capsules/media.dart',
                'TvType',
              ),
            ),
          ]),
        );

      case 'language':
        final _language = super.language;
        return $String(_language);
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
  List<TvType> get types {
    final result = $_get('types') as List?;
    return result!.cast<TvType>();
  }

  @override
  String get language => $_get('language');

  @override
  Future<List<SearchResponse>> search(String query) {
    final runtime = $runtime;
    return $_invoke('search', [$String(query)]);
  }

  @override
  Future<FetchResponse> fetch(SearchResponse searchResponse) {
    final runtime = $runtime;
    return $_invoke('fetch', [$SearchResponse.wrap(searchResponse)]);
  }

  @override
  Stream<LinkResponse> load(LoadRequest loadRequest) {
    final runtime = $runtime;
    return $_invoke('load', [$LoadRequest.wrap(loadRequest)]);
  }
}
