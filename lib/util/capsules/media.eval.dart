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

import 'media.dart';

import 'package:dart_eval/stdlib/core.dart';
import 'package:dart_eval/src/eval/runtime/runtime.dart';
import 'package:viddroid/util/capsules/media.eval.dart';

/// dart_eval enum wrapper binding for [TvType]
class $TvType implements $Instance {
  /// Configure this enum for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeEnumValues(
      'package:viddroid/util/capsules/media.dart',
      'TvType',
      $TvType._$values,
    );

    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/media.dart',
      'TvType.values*g',
      $TvType.$values,
    );
  }

  /// Configure this enum for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeEnum($declaration);
  }

  /// Compile-time type specification of [$TvType]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/media.dart',
    'TvType',
  );

  /// Compile-time type declaration of [$TvType]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$TvType]
  static const $declaration = BridgeEnumDef(
    $type,
    values: ['movie', 'tv', 'anime'],
    fields: {
      'values': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.list, [BridgeTypeAnnotation($type)]),
        ),
        isStatic: true,
      ),
    },
  );
  static final _$values = {
    'movie': $TvType.wrap(TvType.movie),
    'tv': $TvType.wrap(TvType.tv),
    'anime': $TvType.wrap(TvType.anime),
  };

  /// Wrapper for the [TvType.values] getter
  static $Value? $values(Runtime runtime, Object? r, Object? s, Object? c) {
    final value = TvType.values;
    return $List.view(
      value,
      (e) => $TvType.wrap(e),
      runtime: runtime,
      runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
        runtime.lookupType(
          BridgeTypeSpec('package:viddroid/util/capsules/media.dart', 'TvType'),
        ),
      ]),
    );
  }

  final $Instance _superclass;

  @override
  final TvType $value;

  @override
  TvType get $reified => $value;

  /// Wrap a [TvType] in a [$TvType]
  $TvType.wrap(this.$value) : _superclass = $Object($value);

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

/// dart_eval enum wrapper binding for [MediaQuality]
class $MediaQuality implements $Instance {
  /// Configure this enum for use in a [Runtime]
  static void configureForRuntime(Runtime runtime) {
    runtime.registerBridgeEnumValues(
      'package:viddroid/util/capsules/media.dart',
      'MediaQuality',
      $MediaQuality._$values,
    );

    runtime.registerBridgeFuncRegisters(
      'package:viddroid/util/capsules/media.dart',
      'MediaQuality.values*g',
      $MediaQuality.$values,
    );
  }

  /// Configure this enum for use during compilation
  static void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeEnum($declaration);
  }

  /// Compile-time type specification of [$MediaQuality]
  static const $spec = BridgeTypeSpec(
    'package:viddroid/util/capsules/media.dart',
    'MediaQuality',
  );

  /// Compile-time type declaration of [$MediaQuality]
  static const $type = BridgeTypeRef($spec);

  /// Compile-time class declaration of [$MediaQuality]
  static const $declaration = BridgeEnumDef(
    $type,
    values: [
      'unknown',
      'p_144',
      'p_240',
      'p_360',
      'p_480',
      'p_720',
      'p_1080',
      'p_1440',
      'p_2160',
    ],
    fields: {
      'values': BridgeFieldDef(
        BridgeTypeAnnotation(
          BridgeTypeRef(CoreTypes.list, [BridgeTypeAnnotation($type)]),
        ),
        isStatic: true,
      ),
      'quality': BridgeFieldDef(
        BridgeTypeAnnotation(BridgeTypeRef(CoreTypes.int)),
      ),
    },
  );
  static final _$values = {
    'unknown': $MediaQuality.wrap(MediaQuality.unknown),
    'p_144': $MediaQuality.wrap(MediaQuality.p_144),
    'p_240': $MediaQuality.wrap(MediaQuality.p_240),
    'p_360': $MediaQuality.wrap(MediaQuality.p_360),
    'p_480': $MediaQuality.wrap(MediaQuality.p_480),
    'p_720': $MediaQuality.wrap(MediaQuality.p_720),
    'p_1080': $MediaQuality.wrap(MediaQuality.p_1080),
    'p_1440': $MediaQuality.wrap(MediaQuality.p_1440),
    'p_2160': $MediaQuality.wrap(MediaQuality.p_2160),
  };

  /// Wrapper for the [MediaQuality.values] getter
  static $Value? $values(Runtime runtime, Object? r, Object? s, Object? c) {
    final value = MediaQuality.values;
    return $List.view(
      value,
      (e) => $MediaQuality.wrap(e),
      runtime: runtime,
      runtimeTypeId: runtime.internParameterizedType(CoreTypes.list, [
        runtime.lookupType(
          BridgeTypeSpec(
            'package:viddroid/util/capsules/media.dart',
            'MediaQuality',
          ),
        ),
      ]),
    );
  }

  final $Instance _superclass;

  @override
  final MediaQuality $value;

  @override
  MediaQuality get $reified => $value;

  /// Wrap a [MediaQuality] in a [$MediaQuality]
  $MediaQuality.wrap(this.$value) : _superclass = $Object($value);

  @override
  int $getRuntimeType(Runtime runtime) => runtime.lookupType($spec);

  @override
  $Value? $getProperty(Runtime runtime, String identifier) {
    switch (identifier) {
      case 'quality':
        final _quality = $value.quality;
        return $int(_quality);
    }
    return _superclass.$getProperty(runtime, identifier);
  }

  @override
  void $setProperty(Runtime runtime, String identifier, $Value value) {
    return _superclass.$setProperty(runtime, identifier, value);
  }
}
