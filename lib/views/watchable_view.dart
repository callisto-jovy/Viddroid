import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/widgets/half_page_image.dart';
import 'package:viddroid/widgets/movie_widget.dart';
import 'package:viddroid/widgets/tv_widget.dart';

class WatchableView extends StatelessWidget {
  final FetchResponse _fetchResponse;

  const WatchableView(this._fetchResponse, {super.key});

  Widget _buildTitleText() {
    return Flexible(
      child: Text(
        _fetchResponse.title,
        softWrap: true,
        maxLines: 1,
        style: const TextStyle(
          fontSize: 40,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    return _fetchResponse.thumbnail == null
        ? const Icon(Icons.error)
        : CachedNetworkImage(
            imageUrl: _fetchResponse.thumbnail!,
            progressIndicatorBuilder: (context, url, downloadProgress) =>
                CircularProgressIndicator(value: downloadProgress.progress),
            errorWidget: (context, url, error) => const Icon(Icons.error),
            imageBuilder: (context, imageProvider) {
              return Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12.withValues(alpha: 0.5),
                        spreadRadius: 5,
                        blurRadius: 7,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Image(
                    image: imageProvider,
                  ));
            },
            fit: BoxFit.cover,
            filterQuality: FilterQuality.medium);
  }

  Widget _buildCenter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Flexible(
            child: Container(
                padding: const EdgeInsets.only(right: 60),
                child: _buildThumbnail())),
        Flexible(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTitleText(),
              _buildTopRow(),
              //TODO: Overflow prevention
              const Text(
                'Overview',
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                _fetchResponse.description ?? 'N/A',
                maxLines: 5,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTopRow() {
    return Flexible(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.max,
        children: [
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
                border: Border.all(
                  color: Colors.white,
                ),
                borderRadius: const BorderRadius.all(Radius.circular(5))),
            child: Text(
              _fetchResponse.type.name.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(
            width: 25,
          ),
          _fetchResponse.duration != null
              ? Text(
                  _fetchResponse.duration!,
                )
              : Container(),
        ],
      ),
    );
  }

  Widget _buildResponseWidget() {
    final FetchResponse fetchResponse = _fetchResponse;

    if (fetchResponse is MovieFetchResponse) {
      return MovieWidget(fetchResponse);
    } else if (fetchResponse is TvFetchResponse) {
      return TvWidget(fetchResponse);
    } else {
      return Container();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        //title: _buildTitleText(),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(children: [
        HalfPageImage(
            tag: _fetchResponse.data,
            imageURL: _fetchResponse.backgroundImage,
            headers: _fetchResponse.thumbnailHeaders),
        Container(
          padding: const EdgeInsets.all(70),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: _buildCenter()),
              Flexible(child: _buildResponseWidget()),
            ],
          ),
        )
      ]),
    );
  }
}
