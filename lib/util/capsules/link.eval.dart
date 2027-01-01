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

import 'link.dart';

import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/subtitle.dart';
import 'package:dart_eval/src/eval/runtime/typed/typed_interop.dart';
import 'package:dart_eval/stdlib/core.dart';
import 'package:viddroid/util/capsules/media.eval.dart';
import 'package:dart_eval/src/eval/utils/wrap_helper.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';
import 'package:viddroid/util/capsules/subtitle.eval.dart';
import 'package:viddroid/util/capsules/link.eval.dart';

import 'package:viddroid/util/capsules/subtitle.dart' as bindgenNative0;

/// dart_eval wrapper binding for [LinkResponse]
class $LinkResponse implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/link.dart',
      'LinkResponse.',
      $LinkResponse.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$LinkResponse]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/link.dart',
    'LinkResponse',
  );

  /// Compile-time type declaration of [$LinkResponse]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$LinkResponse]
  static const $declaration = BridgeClassDef(
    BridgeClassType($type),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'url',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'referer',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'source',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
            BridgeParameter(
              'mediaQuality',
              BridgeTypeAnnotation(
                BridgeTypeRef(
                  BridgeTypeSpec(
                    'package:viddroid/util/capsules/media.dart',
                    'MediaQuality',
                  ),
                ),
              ),
              false,
            ),
          ],
          namedParams: [
            BridgeParameter(
              'title',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.string),
                nullable: true,
              ),
              true,
            ),
            BridgeParameter(
              'header',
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
              'subtitles',
              BridgeTypeAnnotation(
                BridgeTypeRef(CoreTypes.list, [
                  BridgeTypeAnnotation(
                    BridgeTypeRef(
                      BridgeTypeSpec(
                        'package:viddroid/util/capsules/subtitle.dart',
                        'Subtitle',
                      ),
                    ),
                  ),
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
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string), nullable: true),
      ),
      'url': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'referer': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'source': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
      'mediaQuality': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(
            BridgeTypeSpec(
              'package:viddroid/util/capsules/media.dart',
              'MediaQuality',
            ),
          ),
        ),
      ),
      'header': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.map, [
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
          ]),
          nullable: true,
        ),
      ),
      'subtitles': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.list, [
            BridgeTypeAnnotation(
              BridgeTypeRef(
                BridgeTypeSpec(
                  'package:viddroid/util/capsules/subtitle.dart',
                  'Subtitle',
                ),
              ),
            ),
          ]),
          nullable: true,
        ),
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [LinkResponse.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3 = (c as List<Object?>)[1] as $Value?;
    final _arg4OrNull = c is List && c.length > 2 ? c[2] as $Value? : null;
    final _arg5OrNull = c is List && c.length > 3 ? c[3] as $Value? : null;
    final _arg6OrNull = c is List && c.length > 4 ? c[4] as $Value? : null;

    return $LinkResponse.wrap(
      LinkResponse(
        (r as $String).$value,
        (s as $String).$value,
        (_arg2 as $String).$value,
        _arg3!.$value,
        title: _arg4OrNull?.$value,
        header: (_arg5OrNull?.$reified as Map?)?.cast<String, String>(),
        subtitles: (TypedInterop.exportExternal(
          _arg6OrNull,
          runtime: runtime,
        ) as List?)?.cast<bindgenNative0.Subtitle>(),
      ),
    );
  }

  final $Instance _superclass;

  @override
  final LinkResponse $value;

  @override
  LinkResponse get $reified => $value;

  /// Wrap a [LinkResponse] in a [$LinkResponse]
  $LinkResponse.wrap(this.$value) : _superclass = $Object($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'title':
        final _title = $value.title;
        return _title == null ? const $null() : $String(_title);
      case 'url':
        final _url = $value.url;
        return $String(_url);
      case 'referer':
        final _referer = $value.referer;
        return $String(_referer);
      case 'source':
        final _source = $value.source;
        return $String(_source);
      case 'mediaQuality':
        final _mediaQuality = $value.mediaQuality;
        return $MediaQuality.wrap(_mediaQuality);
      case 'header':
        final _header = $value.header;
        return _header == null
            ? const $null()
            : wrapMap(
                _header,
                (key, value) => MapEntry($String(key), $String(value)),
              );
      case 'subtitles':
        final _subtitles = $value.subtitles;
        return _subtitles == null
            ? const $null()
            : $List.view(
                _subtitles,
                (e) => $Subtitle.wrap(e),
                runtime: runtime,
                runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
                  runtime.lookupType(
                    BridgeTypeSpec(
                      'package:viddroid/util/capsules/subtitle.dart',
                      'Subtitle',
                    ),
                  ),
                ]),
              );
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}

/// dart_eval wrapper binding for [LoadRequest]
class $LoadRequest implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/link.dart',
      'LoadRequest.',
      $LoadRequest.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$LoadRequest]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/link.dart',
    'LoadRequest',
  );

  /// Compile-time type declaration of [$LoadRequest]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$LoadRequest]
  static const $declaration = BridgeClassDef(
    BridgeClassType($type),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'data',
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
              'apiName',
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
      ),
    },
    fields: {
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
      'headers': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.map, [
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
            BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
          ]),
          nullable: true,
        ),
      ),
      'apiName': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [LoadRequest.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3OrNull = c is List && c.length > 1 ? c[1] as $Value? : null;

    return $LoadRequest.wrap(
      LoadRequest(
        (r as $String).$value,
        (s as $Value?)!.$value,
        (_arg2 as $String).$value,
        headers: (_arg3OrNull?.$reified as Map?)?.cast<String, String>(),
      ),
    );
  }

  final $Instance _superclass;

  @override
  final LoadRequest $value;

  @override
  LoadRequest get $reified => $value;

  /// Wrap a [LoadRequest] in a [$LoadRequest]
  $LoadRequest.wrap(this.$value) : _superclass = $Object($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'data':
        final _data = $value.data;
        return $String(_data);
      case 'type':
        final _type = $value.type;
        return $TvType.wrap(_type);
      case 'headers':
        final _headers = $value.headers;
        return _headers == null
            ? const $null()
            : wrapMap(
                _headers,
                (key, value) => MapEntry($String(key), $String(value)),
              );
      case 'apiName':
        final _apiName = $value.apiName;
        return $String(_apiName);
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}

/// dart_eval wrapper binding for [TvLoadRequest]
class $TvLoadRequest implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/link.dart',
      'TvLoadRequest.',
      $TvLoadRequest.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$TvLoadRequest]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/link.dart',
    'TvLoadRequest',
  );

  /// Compile-time type declaration of [$TvLoadRequest]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$TvLoadRequest]
  static const $declaration = BridgeClassDef(
    BridgeClassType(
      $type,
      $extends: BridgeTypeRef(
        BridgeTypeSpec(
          'package:viddroid/util/capsules/link.dart',
          'LoadRequest',
        ),
      ),
    ),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'data',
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
              'apiName',
              BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.string)),
              false,
            ),
          ],
          namedParams: [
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
      ),
    },
    fields: {
      'season': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
      ),
      'episode': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [TvLoadRequest.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3 = (c as List<Object?>)[1] as $Value?;
    final _arg4 = (c as List<Object?>)[2] as $Value?;
    final _arg5OrNull = c is List && c.length > 3 ? c[3] as $Value? : null;

    return $TvLoadRequest.wrap(
      TvLoadRequest(
        (r as $String).$value,
        (s as $Value?)!.$value,
        (_arg2 as $String).$value,
        season: (_arg3 as $int).$value,
        episode: (_arg4 as $int).$value,
        headers: (_arg5OrNull?.$reified as Map?)?.cast<String, String>(),
      ),
    );
  }

  final $Instance _superclass;

  @override
  final TvLoadRequest $value;

  @override
  TvLoadRequest get $reified => $value;

  /// Wrap a [TvLoadRequest] in a [$TvLoadRequest]
  $TvLoadRequest.wrap(this.$value) : _superclass = $LoadRequest.wrap($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'season':
        final _season = $value.season;
        return $int(_season);
      case 'episode':
        final _episode = $value.episode;
        return $int(_episode);
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}

/// dart_eval wrapper binding for [MovieLoadRequest]
class $MovieLoadRequest implements $Instance {
  /// Configure this class for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/link.dart',
      'MovieLoadRequest.',
      $MovieLoadRequest.$new,
    );
  }

  /// Configure this class for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($declaration);
  }

  /// Compile-time type specification of [$MovieLoadRequest]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/link.dart',
    'MovieLoadRequest',
  );

  /// Compile-time type declaration of [$MovieLoadRequest]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$MovieLoadRequest]
  static const $declaration = BridgeClassDef(
    BridgeClassType(
      $type,
      $extends: BridgeTypeRef(
        BridgeTypeSpec(
          'package:viddroid/util/capsules/link.dart',
          'LoadRequest',
        ),
      ),
    ),
    constructors: {
      '': BridgeConstructorDef(
        BridgeFunctionDef(
          returns: BridgeTypeAnnotation($type),
          params: [
            BridgeParameter(
              'data',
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
              'apiName',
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
      ),
    },
    bridge: false,
    wrap: true,
  );

  /// Wrapper for the [MovieLoadRequest.new] constructor
  static $Value? $new(Runtime runtime, Object? r, Object? s, Object? c) {
    final _arg2 = (c as List<Object?>)[0] as $Value?;
    final _arg3OrNull = c is List && c.length > 1 ? c[1] as $Value? : null;

    return $MovieLoadRequest.wrap(
      MovieLoadRequest(
        (r as $String).$value,
        (s as $Value?)!.$value,
        (_arg2 as $String).$value,
        headers: (_arg3OrNull?.$reified as Map?)?.cast<String, String>(),
      ),
    );
  }

  final $Instance _superclass;

  @override
  final MovieLoadRequest $value;

  @override
  MovieLoadRequest get $reified => $value;

  /// Wrap a [MovieLoadRequest] in a [$MovieLoadRequest]
  $MovieLoadRequest.wrap(this.$value) : _superclass = $LoadRequest.wrap($value);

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
