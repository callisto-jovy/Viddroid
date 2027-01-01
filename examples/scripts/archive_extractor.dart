// Finds the videos of an Internet Archive item, or its recordings if there are
// none, given its page https://archive.org/details/<identifier>.
//
// The app shows what a script prints in its messages.
// ignore_for_file: avoid_print
import 'dart:convert';

import 'package:viddroid/scripting/api.dart';

Extractor create() => ArchiveExtractor();

class ArchiveExtractor extends Extractor {
  ArchiveExtractor()
      : super('Internet Archive', 'https://archive.org',
            'https://archive.org/details');

  @override
  Stream<LinkResponse> extract(String url,
      {Map<String, String>? headers}) async* {
    final String id = Uri.parse(url).pathSegments[1];
    final HttpResponse response =
        await httpGet('$mainUrl/metadata/$id', headers: headers);
    final List files = (jsonDecode(response.body)['files'] ?? []) as List;

    List<dynamic> found = [
      for (final dynamic file in files)
        if (hasFormat(file, ['mpeg', 'h.264', 'matroska', 'divx', 'ogg video']))
          file
    ];
    // The largest video is the best one, but recordings are sorted by name.
    found.sort((a, b) => sizeOf(b).compareTo(sizeOf(a)));
    if (found.isEmpty) {
      found = [
        for (final dynamic file in files)
          if (hasFormat(file, ['mp3'])) file
      ];
      found.sort((a, b) => '${a['name']}'.compareTo('${b['name']}'));
    }
    if (found.isEmpty) print('$id has no file that can be played');

    for (final dynamic file in found) {
      final String path =
          '${file['name']}'.split('/').map(Uri.encodeComponent).join('/');
      yield LinkResponse('$mainUrl/download/$id/$path', url, name,
          parseQuality('${file['height']}'),
          title: '${file['title'] ?? file['name']} (${file['format']})');
    }
  }

  bool hasFormat(dynamic file, List<String> formats) {
    final String format = '${file['format']}'.toLowerCase();
    return !format.contains('audio') && formats.any(format.contains);
  }

  double sizeOf(dynamic file) => double.tryParse('${file['size']}') ?? 0;
}
