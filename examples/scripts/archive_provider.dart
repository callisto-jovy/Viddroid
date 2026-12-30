// Searches the feature films of the Internet Archive (https://archive.org).
// The links are found by archive_extractor.dart, so install both scripts.
import 'dart:convert';

import 'package:viddroid/scripting/api.dart';

SiteProvider create() => ArchiveProvider();

class ArchiveProvider extends SiteProvider {
  ArchiveProvider()
      : super('Internet Archive', 'https://archive.org', [TvType.movie], 'en');

  @override
  Future<List<SearchResponse>> search(String query) async {
    final String filter =
        Uri.encodeQueryComponent('title:($query) AND collection:feature_films');
    final HttpResponse response = await httpGet(
        '$mainUrl/advancedsearch.php?q=$filter&fl[]=identifier&fl[]=title&rows=30&output=json');

    final List docs = jsonDecode(response.body)['response']['docs'] as List;
    return [
      for (final dynamic doc in docs)
        MovieSearchResponse('${doc['title']}', '${doc['identifier']}', name,
            thumbnail: '$mainUrl/services/img/${doc['identifier']}')
    ];
  }

  @override
  Future<FetchResponse> fetch(SearchResponse searchResponse) async {
    final String id = searchResponse.url;
    final HttpResponse response = await httpGet('$mainUrl/metadata/$id');
    final dynamic metadata = jsonDecode(response.body)['metadata'];

    return MovieFetchResponse(
        searchResponse.title, id, name, TvType.movie, '$mainUrl/details/$id',
        thumbnail: searchResponse.thumbnail,
        backgroundImage: searchResponse.thumbnail,
        year: metadata['year'] as String?,
        // The description is HTML, or a list of it.
        description: parseHtml('${metadata['description'] ?? ''}').text);
  }

  @override
  Stream<LinkResponse> load(LoadRequest loadRequest) async* {
    for (final LinkResponse link in await extractLinks(loadRequest.data)) {
      yield link;
    }
  }
}
