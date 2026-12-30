// JSON forms of the capsules, the only thing scripts and the app exchange.
// The app and dart_eval both compile this file, see [ScriptRunner].
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/util/capsules/link.dart';
import 'package:viddroid/util/capsules/media.dart';
import 'package:viddroid/util/capsules/search.dart';
import 'package:viddroid/util/capsules/subtitle.dart';

/// The app builds one widget per season, so the count has to stay sane.
const int _maxSeasons = 1000;

Map<String, String>? _stringMap(dynamic json) =>
    json == null ? null : Map<String, String>.from(json as Map);

Map<String, dynamic> encodeSearchResponse(SearchResponse response) => {
      'title': response.title,
      'url': response.url,
      'type': response.type.name,
      'thumbnail': response.thumbnail,
      'id': response.id,
      'searchQuality': response.searchQuality?.name,
      'thumbnailHeaders': response.thumbnailHeaders,
    };

SearchResponse decodeSearchResponse(Map json, String apiName) {
  final String title = json['title'] as String;
  final String url = json['url'] as String;
  final String? thumbnail = json['thumbnail'] as String?;
  final int? id = json['id'] as int?;
  final String? quality = json['searchQuality'] as String?;
  final SearchQuality? searchQuality =
      quality == null ? null : SearchQuality.values.byName(quality);
  final Map<String, String>? headers = _stringMap(json['thumbnailHeaders']);

  if (json['type'] == TvType.movie.name) {
    return MovieSearchResponse(title, url, apiName,
        thumbnail: thumbnail,
        id: id,
        searchQuality: searchQuality,
        thumbnailHeaders: headers);
  }
  return TvSearchResponse(title, url, apiName,
      thumbnail: thumbnail,
      id: id,
      searchQuality: searchQuality,
      thumbnailHeaders: headers);
}

Map<String, dynamic> encodeFetchResponse(FetchResponse response) {
  final Map<String, dynamic> json = {
    'title': response.title,
    'url': response.url,
    'type': response.type.name,
    'data': response.data,
    'year': response.year,
    'thumbnail': response.thumbnail,
    'duration': response.duration,
    'description': response.description,
    'backgroundImage': response.backgroundImage,
    'thumbnailHeaders': response.thumbnailHeaders,
  };
  if (response is TvFetchResponse) {
    json['seasons'] = response.seasons;
    json['episodes'] = [
      for (final Episode episode in response.episodes)
        {
          'name': episode.name,
          'index': episode.index,
          'season': episode.season,
          'thumbnail': episode.thumbnail,
          'data': episode.data,
        }
    ];
  } else if (response is! MovieFetchResponse) {
    throw ArgumentError(
        'fetch must return a MovieFetchResponse or a TvFetchResponse');
  }
  return json;
}

FetchResponse decodeFetchResponse(Map json, String apiName) {
  final String title = json['title'] as String;
  final String url = json['url'] as String;
  final TvType type = TvType.values.byName(json['type'] as String);
  final String data = json['data'] as String;
  final String? year = json['year'] as String?;
  final String? thumbnail = json['thumbnail'] as String?;
  final String? duration = json['duration'] as String?;
  final String? description = json['description'] as String?;
  final String? backgroundImage = json['backgroundImage'] as String?;
  final Map<String, String>? headers = _stringMap(json['thumbnailHeaders']);

  if (json['episodes'] == null) {
    return MovieFetchResponse(title, url, apiName, type, data,
        year: year,
        thumbnail: thumbnail,
        duration: duration,
        description: description,
        backgroundImage: backgroundImage,
        thumbnailHeaders: headers);
  }
  final int seasons = json['seasons'] as int;
  return TvFetchResponse(title, url, apiName, type, data,
      seasons: seasons > _maxSeasons ? _maxSeasons : seasons,
      episodes: [
        for (final dynamic episode in json['episodes'] as List)
          Episode(
              episode['name'] as String,
              episode['index'] as int,
              episode['season'] as int,
              episode['thumbnail'] as String?,
              episode['data'] as String)
      ],
      year: year,
      thumbnail: thumbnail,
      duration: duration,
      description: description,
      backgroundImage: backgroundImage,
      thumbnailHeaders: headers);
}

Map<String, dynamic> encodeLoadRequest(LoadRequest request) => {
      'data': request.data,
      'type': request.type.name,
      'headers': request.headers,
      'season': request is TvLoadRequest ? request.season : null,
      'episode': request is TvLoadRequest ? request.episode : null,
    };

LoadRequest decodeLoadRequest(Map json, String apiName) {
  final String data = json['data'] as String;
  final TvType type = TvType.values.byName(json['type'] as String);
  final Map<String, String>? headers = _stringMap(json['headers']);

  if (json['season'] == null) {
    return MovieLoadRequest(data, type, apiName, headers: headers);
  }
  return TvLoadRequest(data, type, apiName,
      season: json['season'] as int,
      episode: json['episode'] as int,
      headers: headers);
}

Map<String, dynamic> encodeLinkResponse(LinkResponse link) => {
      'url': link.url,
      'referer': link.referer,
      'source': link.source,
      'mediaQuality': link.mediaQuality.name,
      'title': link.title,
      'header': link.header,
      'subtitles': link.subtitles == null
          ? null
          : [
              for (final Subtitle subtitle in link.subtitles!)
                {
                  'language': subtitle.language,
                  'name': subtitle.name,
                  'url': subtitle.url,
                }
            ],
    };

LinkResponse decodeLinkResponse(Map json) => LinkResponse(
    json['url'] as String,
    json['referer'] as String,
    json['source'] as String,
    MediaQuality.values.byName(json['mediaQuality'] as String),
    title: json['title'] as String?,
    header: _stringMap(json['header']),
    subtitles: json['subtitles'] == null
        ? null
        : [
            for (final dynamic subtitle in json['subtitles'] as List)
              Subtitle(subtitle['language'] as String,
                  subtitle['name'] as String, subtitle['url'] as String)
          ]);
