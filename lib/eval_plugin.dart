import 'package:dart_eval/dart_eval_bridge.dart';

import 'scripting/api.eval.dart';
import 'util/capsules/link.eval.dart';
import 'util/capsules/fetch.eval.dart';
import 'util/capsules/subtitle.eval.dart';
import 'util/capsules/search.eval.dart';
import 'provider/provider.eval.dart';
import 'extractor/extractor.eval.dart';
import 'util/capsules/media.eval.dart';

/// [EvalPlugin] for viddroid
class ViddroidPlugin implements EvalPlugin {
  @override
  String get identifier => 'package:viddroid';

  @override
  void configureForCompile(BridgeDeclarationRegistry registry) {
    registry.defineBridgeClass($HttpResponse.$declaration);
    registry.defineBridgeClass($HtmlElement.$declaration);
    registry.defineBridgeClass($LinkResponse.$declaration);
    registry.defineBridgeClass($LoadRequest.$declaration);
    registry.defineBridgeClass($TvLoadRequest.$declaration);
    registry.defineBridgeClass($MovieLoadRequest.$declaration);
    registry.defineBridgeClass($FetchResponse.$declaration);
    registry.defineBridgeClass($MovieFetchResponse.$declaration);
    registry.defineBridgeClass($TvFetchResponse.$declaration);
    registry.defineBridgeClass($Episode.$declaration);
    registry.defineBridgeClass($Subtitle.$declaration);
    registry.defineBridgeClass($SearchResponse.$declaration);
    registry.defineBridgeClass($MovieSearchResponse.$declaration);
    registry.defineBridgeClass($TvSearchResponse.$declaration);
    registry.defineBridgeClass($SiteProvider$bridge.$declaration);
    registry.defineBridgeClass($Extractor$bridge.$declaration);
    registry.defineBridgeEnum($TvType.$declaration);
    registry.defineBridgeEnum($MediaQuality.$declaration);
    registry.defineBridgeEnum($SearchQuality.$declaration);
    registry.defineBridgeTopLevelFunction($httpGetFn.$declaration);
    registry.defineBridgeTopLevelFunction($httpPostFn.$declaration);
    registry.defineBridgeTopLevelFunction($extractLinksFn.$declaration);
    registry.defineBridgeTopLevelFunction($parseQualityFn.$declaration);
    registry.defineBridgeTopLevelFunction($parseHtmlFn.$declaration);
  }

  @override
  void configureForRuntime(Runtime runtime) {
    $HttpResponse.configureForRuntime(runtime);
    $HtmlElement.configureForRuntime(runtime);
    $LinkResponse.configureForRuntime(runtime);
    $LoadRequest.configureForRuntime(runtime);
    $TvLoadRequest.configureForRuntime(runtime);
    $MovieLoadRequest.configureForRuntime(runtime);
    $FetchResponse.configureForRuntime(runtime);
    $MovieFetchResponse.configureForRuntime(runtime);
    $TvFetchResponse.configureForRuntime(runtime);
    $Episode.configureForRuntime(runtime);
    $Subtitle.configureForRuntime(runtime);
    $SearchResponse.configureForRuntime(runtime);
    $MovieSearchResponse.configureForRuntime(runtime);
    $TvSearchResponse.configureForRuntime(runtime);
    $SiteProvider$bridge.configureForRuntime(runtime);
    $Extractor$bridge.configureForRuntime(runtime);
    $TvType.configureForRuntime(runtime);
    $MediaQuality.configureForRuntime(runtime);
    $SearchQuality.configureForRuntime(runtime);
    $httpGetFn.configureForRuntime(runtime);
    $httpPostFn.configureForRuntime(runtime);
    $extractLinksFn.configureForRuntime(runtime);
    $parseQualityFn.configureForRuntime(runtime);
    $parseHtmlFn.configureForRuntime(runtime);
  }
}
