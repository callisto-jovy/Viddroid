// Finds the video files of an Internet Archive item, given its page
// https://archive.org/details/<identifier>.
import 'package:viddroid/scripting/api.dart';

Extractor create() => ArchiveExtractor();

class ArchiveExtractor extends Extractor {
  ArchiveExtractor()
      : super('Internet Archive', 'https://archive.org',
            'https://archive.org/details');

  @override
  Stream<LinkResponse> extract(String url,
      {Map<String, String>? headers}) async* {
    final String listing = '${url.replaceFirst('/details/', '/download/')}/';
    final HttpResponse response = await httpGet(listing, headers: headers);

    for (final Element anchor
        in parseHtml(response.body).querySelectorAll('a')) {
      final String href = anchor.attributes['href'] ?? '';
      if (href.endsWith('.mp4')) {
        // response.url is the url after the redirect to the file server.
        yield LinkResponse(Uri.parse(response.url).resolve(href).toString(),
            url, name, MediaQuality.unknown,
            title: anchor.text);
      }
    }
  }
}
