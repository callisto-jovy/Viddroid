import 'package:material_ui/material_ui.dart';
import 'package:viddroid/util/capsules/fetch.dart';
import 'package:viddroid/widgets/half_page_image.dart';
import 'package:viddroid/widgets/media_header.dart';
import 'package:viddroid/widgets/movie_widget.dart';
import 'package:viddroid/widgets/tv_widget.dart';

class WatchableView extends StatelessWidget {
  final FetchResponse _fetchResponse;

  const WatchableView(this._fetchResponse, {super.key});

  @override
  Widget build(BuildContext context) {
    final FetchResponse response = _fetchResponse;
    return Scaffold(
      appBar: AppBar(backgroundColor: Colors.transparent),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          HalfPageImage(
              tag: response.data,
              imageURL: response.backgroundImage,
              headers: response.thumbnailHeaders),
          LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(48, 96, 48, 32),
                      child: MediaHeader(
                        response,
                        action: response is MovieFetchResponse
                            ? MovieWidget(response)
                            : null,
                      ),
                    ),
                    if (response is TvFetchResponse) TvWidget(response),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
