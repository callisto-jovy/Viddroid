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

import 'fetch.dart';

import 'package:viddroid/util/capsules/link.dart';

import 'media.dart';

import 'package:dart_eval/stdlib/core.dart';
import 'package:viddroid/util/capsules/media.eval.dart';
import 'package:dart_eval/src/eval/utils/wrap_helper.dart';
import 'package:viddroid/util/capsules/fetch.eval.dart';
import 'package:viddroid/util/capsules/link.eval.dart';
import 'package:dart_eval/src/eval/runtime/typed/typed_interop.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';

/// dart_eval wrapper binding for [FetchResponse]
class $FetchResponse implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {}

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$FetchResponse]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/fetch.dart',
    'FetchResponse',
  );

  /// Compile-time type declaration of [$FetchResponse]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$FetchResponse]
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
              'data',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'year',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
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
              'duration',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'thumbnailHeaders',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.map, [
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                ]),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'backgroundImage',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'description',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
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
      'data': BridgeFieldDef(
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
      'year': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string), nullable: true),
      ),
      'duration': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string), nullable: true),
      ),
      'description': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string), nullable: true),
      ),
      'backgroundImage': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string), nullable: true),
      ),
      'thumbnailHeaders': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.map, [
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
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
  final FetchResponse $value;

  @override
  FetchResponse get $reified => $value;

  /// Wrap a [FetchResponse] in a [$FetchResponse]
  $FetchResponse.wrap(this.$value) : _superclass = $Object($value);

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
      case 'data':
        final _data = $value.data;
        return $String(_data);
      case 'type':
        final _type = $value.type;
        return $TvType.wrap(_type);
      case 'thumbnail':
        final _thumbnail = $value.thumbnail;
        return _thumbnail == null ? const $null() : $String(_thumbnail);
      case 'year':
        final _year = $value.year;
        return _year == null ? const $null() : $String(_year);
      case 'duration':
        final _duration = $value.duration;
        return _duration == null ? const $null() : $String(_duration);
      case 'description':
        final _description = $value.description;
        return _description == null ? const $null() : $String(_description);
      case 'backgroundImage':
        final _backgroundImage = $value.backgroundImage;
        return _backgroundImage == null
            ? const $null()
            : $String(_backgroundImage);
      case 'thumbnailHeaders':
        final _thumbnailHeaders = $value.thumbnailHeaders;
        return _thumbnailHeaders == null
            ? const $null()
            : wrapMap(
                _thumbnailHeaders,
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

/// dart_eval wrapper binding for [MovieFetchResponse]
class $MovieFetchResponse implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/fetch.dart',
      'MovieFetchResponse.',
      $MovieFetchResponse.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$MovieFetchResponse]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/fetch.dart',
    'MovieFetchResponse',
  );

  /// Compile-time type declaration of [$MovieFetchResponse]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$MovieFetchResponse]
  static const $declaration = BridgeClassDef(
    BridgeClassType(
      $type,
      $extends: BridgeTypeRef(
        BridgeTypeSpec(
          'package:viddroid/util/capsules/fetch.dart',
          'FetchResponse',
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
              'data',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'year',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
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
              'duration',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'thumbnailHeaders',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.map, [
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                ]),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'backgroundImage',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'description',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
          ],
        ),
      ),
    },
    methods: {
      'toLoadRequest': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(
              BridgeTypeSpec(
                'package:viddroid/util/capsules/link.dart',
                'LoadRequest',
              ),
            ),
          ),
        ),
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [MovieFetchResponse.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3 = (c as List<Object?>)[1] as $Value?;
    final _arg4 = (c as List<Object?>)[2] as $Value?;
    final _arg5OrNull = c is List && c.length > 3 ? c[3] as $Value? : null;
    final _arg6OrNull = c is List && c.length > 4 ? c[4] as $Value? : null;
    final _arg7OrNull = c is List && c.length > 5 ? c[5] as $Value? : null;
    final _arg8OrNull = c is List && c.length > 6 ? c[6] as $Value? : null;
    final _arg9OrNull = c is List && c.length > 7 ? c[7] as $Value? : null;
    final _arg10OrNull = c is List && c.length > 8 ? c[8] as $Value? : null;

    return $MovieFetchResponse.wrap(
      MovieFetchResponse(
        (r as $String).$value,
        (s as $String).$value,
        (_arg2 as $String).$value,
        _arg3!.$value,
        (_arg4 as $String).$value,
        year: _arg5OrNull?.$value,
        thumbnail: _arg6OrNull?.$value,
        duration: _arg7OrNull?.$value,
        thumbnailHeaders: (_arg8OrNull?.$reified as Map?)
            ?.cast<String, String>(),
        backgroundImage: _arg9OrNull?.$value,
        description: _arg10OrNull?.$value,
      ),
    );
  }

  final $Instance _superclass;

  @override
  final MovieFetchResponse $value;

  @override
  MovieFetchResponse get $reified => $value;

  /// Wrap a [MovieFetchResponse] in a [$MovieFetchResponse]
  $MovieFetchResponse.wrap(this.$value)
    : _superclass = $FetchResponse.wrap($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'toLoadRequest':
        return $Closure(__toLoadRequest.func, this);
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  static const $Function __toLoadRequest = $Function(_toLoadRequest);
  static $Value? _toLoadRequest(
    Runtime runtime,
    $Value? target,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final self = target! as $MovieFetchResponse;
    final result = self.$value.toLoadRequest();
    return $LoadRequest.wrap(result);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}

/// dart_eval wrapper binding for [TvFetchResponse]
class $TvFetchResponse implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/fetch.dart',
      'TvFetchResponse.',
      $TvFetchResponse.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$TvFetchResponse]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/fetch.dart',
    'TvFetchResponse',
  );

  /// Compile-time type declaration of [$TvFetchResponse]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$TvFetchResponse]
  static const $declaration = BridgeClassDef(
    BridgeClassType(
      $type,
      $extends: BridgeTypeRef(
        BridgeTypeSpec(
          'package:viddroid/util/capsules/fetch.dart',
          'FetchResponse',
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
              'data',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'episodes',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.list, [
                  BridgeTypeAnnotation(
                    BridgeTypeRef(
                      BridgeTypeSpec(
                        'package:viddroid/util/capsules/fetch.dart',
                        'Episode',
                      ),
                    ),
                  ),
                ]),
              ),
              false,
            ),
            BridgeParameter(
              'seasons',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
              false,
            ),
            BridgeParameter(
              'year',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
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
              'duration',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'thumbnailHeaders',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.map, [
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                  BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
                ]),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'backgroundImage',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'description',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
          ],
        ),
      ),
    },
    methods: {
      'toLoadRequest': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(
              BridgeTypeSpec(
                'package:viddroid/util/capsules/link.dart',
                'LoadRequest',
              ),
            ),
          ),
          params: [
            BridgeParameter(
              'season',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
              false,
            ),
            BridgeParameter(
              'episode',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
              false,
            ),
          ],
        ),
      ),
    },
    fields: {
      'episodes': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.list, [
            BridgeTypeAnnotation(
              BridgeTypeRef(
                BridgeTypeSpec(
                  'package:viddroid/util/capsules/fetch.dart',
                  'Episode',
                ),
              ),
            ),
          ]),
        ),
      ),
      'seasons': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [TvFetchResponse.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3 = (c as List<Object?>)[1] as $Value?;
    final _arg4 = (c as List<Object?>)[2] as $Value?;
    final _arg5 = (c as List<Object?>)[3] as $Value?;
    final _arg6 = (c as List<Object?>)[4] as $Value?;
    final _arg7OrNull = c is List && c.length > 5 ? c[5] as $Value? : null;
    final _arg8OrNull = c is List && c.length > 6 ? c[6] as $Value? : null;
    final _arg9OrNull = c is List && c.length > 7 ? c[7] as $Value? : null;
    final _arg10OrNull = c is List && c.length > 8 ? c[8] as $Value? : null;
    final _arg11OrNull = c is List && c.length > 9 ? c[9] as $Value? : null;
    final _arg12OrNull = c is List && c.length > 10 ? c[10] as $Value? : null;

    return $TvFetchResponse.wrap(
      TvFetchResponse(
        (r as $String).$value,
        (s as $String).$value,
        (_arg2 as $String).$value,
        _arg3!.$value,
        (_arg4 as $String).$value,
        episodes: (TypedInterop.exportExternal(_arg5, runtime: runtime) as List)
            .cast<Episode>(),
        seasons: (_arg6 as $int).$value,
        year: _arg7OrNull?.$value,
        thumbnail: _arg8OrNull?.$value,
        duration: _arg9OrNull?.$value,
        thumbnailHeaders: (_arg10OrNull?.$reified as Map?)
            ?.cast<String, String>(),
        backgroundImage: _arg11OrNull?.$value,
        description: _arg12OrNull?.$value,
      ),
    );
  }

  final $Instance _superclass;

  @override
  final TvFetchResponse $value;

  @override
  TvFetchResponse get $reified => $value;

  /// Wrap a [TvFetchResponse] in a [$TvFetchResponse]
  $TvFetchResponse.wrap(this.$value)
    : _superclass = $FetchResponse.wrap($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'episodes':
        final _episodes = $value.episodes;
        return $List.view(
          _episodes,
          (e) => $Episode.wrap(e),
          runtime: runtime,
          runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
            runtime.lookupType(
              BridgeTypeSpec(
                'package:viddroid/util/capsules/fetch.dart',
                'Episode',
              ),
            ),
          ]),
        );
      case 'seasons':
        final _seasons = $value.seasons;
        return $int(_seasons);
      case 'toLoadRequest':
        return $Closure(__toLoadRequest.func, this);
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  static const $Function __toLoadRequest = $Function(_toLoadRequest);
  static $Value? _toLoadRequest(
    Runtime runtime,
    $Value? target,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final self = target! as $TvFetchResponse;
    final result = self.$value.toLoadRequest(
      (r as $int).$value,
      (s as $int).$value,
    );
    return $LoadRequest.wrap(result);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}

/// dart_eval wrapper binding for [Episode]
class $Episode implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/fetch.dart',
      'Episode.',
      $Episode.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$Episode]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/fetch.dart',
    'Episode',
  );

  /// Compile-time type declaration of [$Episode]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$Episode]
  static const $declaration = BridgeClassDef(
    BridgeClassType($type),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              '_name',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              '_index',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
              false,
            ),
            BridgeParameter(
              '_season',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
              false,
            ),
            BridgeParameter(
              '_thumbnail',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              false,
            ),
            BridgeParameter(
              'data',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
        ),
      ),
    },
    methods: {
      'getSeasonPosterPath': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.string),
            nullable: true,
          ),
        ),
      ),
      'toLoadRequest': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(
              BridgeTypeSpec(
                'package:viddroid/util/capsules/link.dart',
                'LoadRequest',
              ),
            ),
          ),
        ),
      ),
    },
    getters: {
      'thumbnail': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(
            BridgeTypeRef(CoreTypes.string),
            nullable: true,
          ),
        ),
      ),
      'season': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
        ),
      ),
      'index': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
        ),
      ),
      'name': BridgeMethodDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
        ),
      ),
    },
    fields: {
      'data': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [Episode.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3 = (c as List<Object?>)[1] as $Value?;
    final _arg4 = (c as List<Object?>)[2] as $Value?;

    return $Episode.wrap(
      Episode(
        (r as $String).$value,
        (s as $int).$value,
        (_arg2 as $int).$value,
        _arg3!.$value,
        (_arg4 as $String).$value,
      ),
    );
  }

  final $Instance _superclass;

  @override
  final Episode $value;

  @override
  Episode get $reified => $value;

  /// Wrap a [Episode] in a [$Episode]
  $Episode.wrap(this.$value) : _superclass = $Object($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'data':
        final _data = $value.data;
        return $String(_data);
      case 'thumbnail':
        final _thumbnail = $value.thumbnail;
        return _thumbnail == null ? const $null() : $String(_thumbnail);
      case 'season':
        final _season = $value.season;
        return $int(_season);
      case 'index':
        final _index = $value.index;
        return $int(_index);
      case 'name':
        final _name = $value.name;
        return $String(_name);
      case 'getSeasonPosterPath':
        return $Closure(__getSeasonPosterPath.func, this);

      case 'toLoadRequest':
        return $Closure(__toLoadRequest.func, this);
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  static const $Function __getSeasonPosterPath = $Function(
    _getSeasonPosterPath,
  );
  static $Value? _getSeasonPosterPath(
    Runtime runtime,
    $Value? target,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final self = target! as $Episode;
    final result = self.$value.getSeasonPosterPath();
    return result == null ? const $null() : $String(result);
  }

  static const $Function __toLoadRequest = $Function(_toLoadRequest);
  static $Value? _toLoadRequest(
    Runtime runtime,
    $Value? target,
    Object? r,
    Object? s,
    Object? c,
  ) {
    final self = target! as $Episode;
    final result = self.$value.toLoadRequest();
    return $LoadRequest.wrap(result);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}
