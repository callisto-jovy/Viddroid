// Searches the videos and recordings of the Internet Archive
// (https://archive.org). Items with several videos are shown as a series.
//
// Works like the provider of CloudStream:
// https://github.com/recloudstream/extensions/tree/master/InternetArchiveProvider
//
// The links of all other items are found by archive_extractor.dart, so install
// both scripts.
import 'dart:convert';

import 'package:viddroid/scripting/api.dart';

SiteProvider create() => ArchiveProvider();

class ArchiveProvider extends SiteProvider {
  ArchiveProvider()
      : super('Internet Archive', 'https://archive.org',
            [TvType.movie, TvType.tv], 'en');

  @override
  Future<List<SearchResponse>> search(String query) async {
    final String filter =
        Uri.encodeQueryComponent('$query mediatype:(movies OR audio)');
    final HttpResponse response = await httpGet(
        '$mainUrl/advancedsearch.php?q=$filter&fl[]=identifier&fl[]=title&rows=26&output=json');

    final List docs = jsonDecode(response.body)['response']['docs'] as List;
    return [
      for (final dynamic doc in docs)
        // Whether it is a series is only known after fetch.
        MovieSearchResponse(textOf(doc['title'] ?? doc['identifier']),
            '$mainUrl/details/${doc['identifier']}', name,
            thumbnail: '$mainUrl/services/img/${doc['identifier']}')
    ];
  }

  @override
  Future<FetchResponse> fetch(SearchResponse searchResponse) async {
    final String url = searchResponse.url;
    final String id = url.split('/').last;
    final dynamic item =
        jsonDecode((await httpGet('$mainUrl/metadata/$id')).body);
    final dynamic metadata = item['metadata'];
    if (metadata == null) throw Exception('The item $id does not exist');

    final String title = textOf(metadata['title'] ?? id);
    final String thumbnail = '$mainUrl/services/img/$id';
    // The description is HTML.
    final String description =
        parseHtml(textOf(metadata['description'] ?? '')).text.trim();
    // Such as 1922, 1922-03-04 or 1922-1925.
    final String? year = RegExp(r'\d{4}')
        .firstMatch(textOf(metadata['date'] ?? metadata['year'] ?? ''))
        ?.group(0);

    final List files = item['files'] as List;
    // The same video often exists in several formats.
    final Map<String, List<dynamic>> videos = {};
    for (final dynamic file in files) {
      if (!isVideo(file)) continue;
      final String video = cleanName(textOf(file['original'] ?? file['name']));
      videos.putIfAbsent(video, () => <dynamic>[]).add(file);
    }

    if (videos.length <= 1 || metadata['mediatype'] == 'audio') {
      return MovieFetchResponse(title, url, name, TvType.movie, url,
          thumbnail: thumbnail,
          backgroundImage: thumbnail,
          year: year,
          duration: videos.isEmpty ? null : minutes(videos.values.first.first),
          description: description);
    }

    final List<Video> sorted = [
      for (final String video in videos.keys) Video(video, videos[video]!)
    ];
    sorted.sort((a, b) => a.order.compareTo(b.order));
    // The app expects seasons without a gap, and that start at 0.
    final List<int> seasons = [];
    final List<Episode> episodes = [];
    int index = 0;
    for (final Video video in sorted) {
      if (!seasons.contains(video.season)) {
        seasons.add(video.season);
        index = 0;
      }
      episodes.add(Episode(
          textOf(video.files.first['title'] ?? video.name),
          index,
          seasons.length - 1,
          findThumbnail(files, id, video.files.first),
          jsonEncode(linksOf(video, id))));
      index++;
    }
    return TvFetchResponse(title, url, name, TvType.tv, url,
        episodes: episodes,
        seasons: seasons.length,
        thumbnail: thumbnail,
        backgroundImage: thumbnail,
        year: year,
        duration: minutes(sorted.first.files.first),
        description: description);
  }

  @override
  Stream<LinkResponse> load(LoadRequest loadRequest) async* {
    if (loadRequest is! TvLoadRequest) {
      for (final LinkResponse link in await extractLinks(loadRequest.data)) {
        yield link;
      }
      return;
    }
    for (final dynamic link in jsonDecode(loadRequest.data) as List) {
      yield LinkResponse(
          '${link['url']}', '', name, parseQuality('${link['height']}'),
          title: '${link['format']}');
    }
  }

  /// The links of an episode, the largest file comes first.
  List<Map<String, String>> linksOf(Video video, String id) {
    // The archive's own versions are only useful if there is nothing else.
    List<dynamic> files = [
      for (final dynamic file in video.files)
        if (!textOf(file['format']).endsWith('IA')) file
    ];
    if (files.isEmpty) files = video.files;
    files.sort((a, b) => sizeOf(b).compareTo(sizeOf(a)));
    return [
      for (final dynamic file in files)
        {
          'url': fileUrl(id, textOf(file['name'])),
          'height': '${file['height']}',
          'format': textOf(file['format'])
        }
    ];
  }

  String? findThumbnail(List files, String id, dynamic video) {
    final String original = textOf(video['original'] ?? video['name']);
    for (final dynamic file in files) {
      if (file['format'] == 'Thumbnail' && file['original'] == original) {
        return fileUrl(id, textOf(file['name']));
      }
    }
    return null;
  }

  String fileUrl(String id, String file) =>
      '$mainUrl/download/$id/${file.split('/').map(Uri.encodeComponent).join('/')}';
}

/// One video with all of its formats.
class Video {
  final String name;
  final List<dynamic> files;

  /// 0 if the name does not tell.
  int season = 0;
  int episode = 0;

  Video(this.name, this.files) {
    final RegExpMatch? both = RegExp(
            r'S(\d+)[\s_-]*E(\d+)|Season\s*(\d+)\D*Episode\s*(\d+)',
            caseSensitive: false)
        .firstMatch(name);
    final RegExpMatch? reversed =
        RegExp(r'Episode\s*(\d+)\D*Season\s*(\d+)', caseSensitive: false)
            .firstMatch(name);
    final RegExpMatch? single =
        RegExp(r'Episode\s*(\d+)', caseSensitive: false).firstMatch(name);
    if (both != null) {
      season = int.parse((both.group(1) ?? both.group(3))!);
      episode = int.parse((both.group(2) ?? both.group(4))!);
    } else if (reversed != null) {
      season = int.parse(reversed.group(2)!);
      episode = int.parse(reversed.group(1)!);
    } else if (single != null) {
      episode = int.parse(single.group(1)!);
    }
  }

  /// Sorts by season, episode and name, with 2 before 10.
  String get order => '$season $episode $name'.replaceAllMapped(
      RegExp(r'\d+'), (match) => match.group(0)!.padLeft(10, '0'));
}

bool isVideo(dynamic file) {
  final String format = textOf(file['format'] ?? '').toLowerCase();
  return seconds(file) >= 10 &&
      !format.contains('audio') &&
      (format.contains('mpeg') ||
          format.startsWith('h.264') ||
          format.startsWith('matroska') ||
          format.startsWith('divx') ||
          format.startsWith('ogg video'));
}

/// The length is either a number of seconds, or looks like 1:02:03.
double seconds(dynamic file) {
  double length = 0;
  for (final String part in textOf(file['length'] ?? '').split(':')) {
    length = length * 60 + (double.tryParse(part) ?? 0);
  }
  return length;
}

String minutes(dynamic file) => '${(seconds(file) / 60).round()} min';

double sizeOf(dynamic file) => double.tryParse('${file['size']}') ?? 0;

/// Removes the folder, the extension and what only tells versions apart.
String cleanName(String file) {
  final String name = file.split('/').last;
  final int end = name.lastIndexOf('.');
  return (end == -1 ? name : name.substring(0, end))
      .replaceAll('_', ' ')
      .replaceAll('512kb', '')
      .trim();
}

/// The archive sends a list instead of a text if there are several values.
String textOf(dynamic value) =>
    value is List ? value.join('\n') : value.toString();
