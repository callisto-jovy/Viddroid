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

import 'search.dart';
import 'media.dart';

import 'package:dart_eval/stdlib/core.dart';
import 'package:viddroid/util/capsules/media.eval.dart';
import 'package:viddroid/util/capsules/search.eval.dart';
import 'package:dart_eval/src/eval/utils/wrap_helper.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';

/// dart_eval wrapper binding for [SearchResponse]
class $SearchResponse implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {}

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$SearchResponse]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/search.dart',
    'SearchResponse',
  );

  /// Compile-time type declaration of [$SearchResponse]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$SearchResponse]
  static const $declaration = BridgeClassDef(
    BridgeClassType($type, isAbstract: true),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'title',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'url',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'apiName',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'type',
              BridgeTypeAnnotation(
                BridgeTypeRef(
                  BridgeTypeSpec(
                    'package:viddroid/util/capsules/media.dart',
                    'TvType',
                  ),
                ),
              ),
              false,
            ),
            BridgeParameter(
              'thumbnail',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'id',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.int),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'searchQuality',
              BridgeTypeAnnotation(
                BridgeTypeRef(
                  BridgeTypeSpec(
                    'package:viddroid/util/capsules/search.dart',
                    'SearchQuality',
                  ),
                ),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'thumbnailHeaders',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.map, [
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.dynamic)),
                ]),
                nullable: true,
              ),
              true,
            ),
          ],
        ),
      ),
    },
    fields: {
      'title': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'url': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'apiName': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'type': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(
            BridgeTypeSpec(
              'package:viddroid/util/capsules/media.dart',
              'TvType',
            ),
          ),
        ),
      ),
      'thumbnail': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string), nullable: true),
      ),
      'id': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int), nullable: true),
      ),
      'searchQuality': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(
            BridgeTypeSpec(
              'package:viddroid/util/capsules/search.dart',
              'SearchQuality',
            ),
          ),
          nullable: true,
        ),
      ),
      'thumbnailHeaders': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.map, [
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.dynamic)),
          ]),
          nullable: true,
        ),
      ),
    },
    bridge: false,
    wrap: true,
  );

  final $Instance _superclass;

  @override
  final SearchResponse $value;

  @override
  SearchResponse get $reified => $value;

  /// Wrap a [SearchResponse] in a [$SearchResponse]
  $SearchResponse.wrap(this.$value) : _superclass = $Object($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'title':
        final _title = $value.title;
        return $String(_title);
      case 'url':
        final _url = $value.url;
        return $String(_url);
      case 'apiName':
        final _apiName = $value.apiName;
        return $String(_apiName);
      case 'type':
        final _type = $value.type;
        return $TvType.wrap(_type);
      case 'thumbnail':
        final _thumbnail = $value.thumbnail;
        return _thumbnail == null ? const $null() : $String(_thumbnail);
      case 'id':
        final _id = $value.id;
        return _id == null ? const $null() : $int(_id);
      case 'searchQuality':
        final _searchQuality = $value.searchQuality;
        return _searchQuality == null
            ? const $null()
            : $SearchQuality.wrap(_searchQuality);
      case 'thumbnailHeaders':
        final _thumbnailHeaders = $value.thumbnailHeaders;
        return _thumbnailHeaders == null
            ? const $null()
            : wrapMap(
                _thumbnailHeaders,
                (key, value) => MapEntry(
                  $String(key),
                  runtime.wrapAlways(value, recursive: true),
                ),
              );
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    switch (identifier) {
      case 'title':
        $value.title = value.$reified;
        return;
      case 'url':
        $value.url = value.$reified;
        return;
      case 'apiName':
        $value.apiName = value.$reified;
        return;
      case 'type':
        $value.type = value.$reified;
        return;
      case 'thumbnail':
        $value.thumbnail = value.$reified;
        return;
      case 'id':
        $value.id = value.$reified;
        return;
      case 'searchQuality':
        $value.searchQuality = value.$reified;
        return;
      case 'thumbnailHeaders':
        $value.thumbnailHeaders = value.$reified;
        return;
    }
    return _superclass.$setProperty(runtime, identifier, value);
  }
}

/// dart_eval wrapper binding for [MovieSearchResponse]
class $MovieSearchResponse implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/search.dart',
      'MovieSearchResponse.',
      $MovieSearchResponse.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$MovieSearchResponse]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/search.dart',
    'MovieSearchResponse',
  );

  /// Compile-time type declaration of [$MovieSearchResponse]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$MovieSearchResponse]
  static const $declaration = BridgeClassDef(
    BridgeClassType(
      $type,
      $extends: BridgeTypeRef(
        BridgeTypeSpec(
          'package:viddroid/util/capsules/search.dart',
          'SearchResponse',
        ),
      ),
    ),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'title',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'url',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'apiName',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'thumbnail',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'id',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.int),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'searchQuality',
              BridgeTypeAnnotation(
                BridgeTypeRef(
                  BridgeTypeSpec(
                    'package:viddroid/util/capsules/search.dart',
                    'SearchQuality',
                  ),
                ),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'thumbnailHeaders',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.map, [
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.dynamic)),
                ]),
                nullable: true,
              ),
              true,
            ),
          ],
        ),
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [MovieSearchResponse.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3OrNull = c is List && c.length > 1 ? c[1] as $Value? : null;
    final _arg4OrNull = c is List && c.length > 2 ? c[2] as $Value? : null;
    final _arg5OrNull = c is List && c.length > 3 ? c[3] as $Value? : null;
    final _arg6OrNull = c is List && c.length > 4 ? c[4] as $Value? : null;

    return $MovieSearchResponse.wrap(
      MovieSearchResponse(
        (r as $String).$value,
        (s as $String).$value,
        (_arg2 as $String).$value,
        thumbnail: _arg3OrNull?.$value,
        id: _arg4OrNull?.$value,
        searchQuality: _arg5OrNull?.$value,
        thumbnailHeaders: (_arg6OrNull?.$reified as Map?)
            ?.cast<String, dynamic>(),
      ),
    );
  }

  final $Instance _superclass;

  @override
  final MovieSearchResponse $value;

  @override
  MovieSearchResponse get $reified => $value;

  /// Wrap a [MovieSearchResponse] in a [$MovieSearchResponse]
  $MovieSearchResponse.wrap(this.$value)
    : _superclass = $SearchResponse.wrap($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}

/// dart_eval wrapper binding for [TvSearchResponse]
class $TvSearchResponse implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/search.dart',
      'TvSearchResponse.',
      $TvSearchResponse.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$TvSearchResponse]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/search.dart',
    'TvSearchResponse',
  );

  /// Compile-time type declaration of [$TvSearchResponse]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$TvSearchResponse]
  static const $declaration = BridgeClassDef(
    BridgeClassType(
      $type,
      $extends: BridgeTypeRef(
        BridgeTypeSpec(
          'package:viddroid/util/capsules/search.dart',
          'SearchResponse',
        ),
      ),
    ),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'title',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'url',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'apiName',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'thumbnail',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'id',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.int),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'searchQuality',
              BridgeTypeAnnotation(
                BridgeTypeRef(
                  BridgeTypeSpec(
                    'package:viddroid/util/capsules/search.dart',
                    'SearchQuality',
                  ),
                ),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'thumbnailHeaders',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.map, [
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.dynamic)),
                ]),
                nullable: true,
              ),
              true,
            ),
          ],
        ),
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [TvSearchResponse.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3OrNull = c is List && c.length > 1 ? c[1] as $Value? : null;
    final _arg4OrNull = c is List && c.length > 2 ? c[2] as $Value? : null;
    final _arg5OrNull = c is List && c.length > 3 ? c[3] as $Value? : null;
    final _arg6OrNull = c is List && c.length > 4 ? c[4] as $Value? : null;

    return $TvSearchResponse.wrap(
      TvSearchResponse(
        (r as $String).$value,
        (s as $String).$value,
        (_arg2 as $String).$value,
        thumbnail: _arg3OrNull?.$value,
        id: _arg4OrNull?.$value,
        searchQuality: _arg5OrNull?.$value,
        thumbnailHeaders: (_arg6OrNull?.$reified as Map?)
            ?.cast<String, dynamic>(),
      ),
    );
  }

  final $Instance _superclass;

  @override
  final TvSearchResponse $value;

  @override
  TvSearchResponse get $reified => $value;

  /// Wrap a [TvSearchResponse] in a [$TvSearchResponse]
  $TvSearchResponse.wrap(this.$value)
    : _superclass = $SearchResponse.wrap($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}

/// dart_eval enum wrapper binding for [SearchQuality]
class $SearchQuality implements $Instance {
  /// Configure this enum for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeEnumValues(
      'package:viddroid/util/capsules/search.dart',
      'SearchQuality',
      $SearchQuality._$values,
    );

    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/search.dart',
      'SearchQuality.values*g',
      $SearchQuality.$values,
    );
  }

  /// Configure this enum for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeEnum($declaration);
  }

  /// Compile-time type specification of [$SearchQuality]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/search.dart',
    'SearchQuality',
  );

  /// Compile-time type declaration of [$SearchQuality]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$SearchQuality]
  static const $declaration = BridgeEnumDef(
    $type,
    values: ['uhd'],
    fields: {
      'values': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.list, [BridgeTypeAnnotation($type)]),
        ),
        isStatic: true,
      ),
    },
  );
  static final _$values = {'uhd': $SearchQuality.wrap(SearchQuality.uhd)};

  /// Wrapper for the [SearchQuality.values] getter
  static $Value? $values(Runtime runtime, Object? r, Object? s, Object? c) {
    final value = SearchQuality.values;
    return $List.view(
      value,
      (e) => $SearchQuality.wrap(e),
      runtime: runtime,
      runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
        runtime.lookupType(
          BridgeTypeSpec(
            'package:viddroid/util/capsules/search.dart',
            'SearchQuality',
          ),
        ),
      ]),
    );
  }

  final $Instance _superclass;

  @override
  final SearchQuality $value;

  @override
  SearchQuality get $reified => $value;

  /// Wrap a [SearchQuality] in a [$SearchQuality]
  $SearchQuality.wrap(this.$value) : _superclass = $Object($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}
