import 'package:eval_annotation/eval_annotation.dart';
import 'media.dart';

@Bind()
abstract class SearchResponse {
  String title;
  String url;
  String apiName;
  TvType type;
  String? thumbnail;
  int? id;
  SearchQuality? searchQuality;
  Map<String, dynamic>? thumbnailHeaders;

  SearchResponse(this.title, this.url, this.apiName,
      {required this.type,
      this.thumbnail,
      this.id,
      this.searchQuality,
      this.thumbnailHeaders});
}

@Bind()
class MovieSearchResponse extends SearchResponse {
  MovieSearchResponse(super.title, super.url, super.apiName,
      {super.thumbnail, super.id, super.searchQuality, super.thumbnailHeaders})
      : super(type: TvType.movie);
}

@Bind()
class TvSearchResponse extends SearchResponse {
  TvSearchResponse(super.title, super.url, super.apiName,
      {super.thumbnail, super.id, super.searchQuality, super.thumbnailHeaders})
      : super(type: TvType.tv);
}

@Bind()
enum SearchQuality {
  //TODO: Add more
  uhd,

  ///...
}
