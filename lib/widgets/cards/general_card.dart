import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

class GeneralPurposeCard extends StatelessWidget {
  final String title;
  final String? lowerCaption;

  final String? thumbnail;

  final Function onTap;

  const GeneralPurposeCard(
      {super.key,
      required this.title,
      this.lowerCaption,
      this.thumbnail,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      child: InkWell(
        onTap: () => onTap.call(),
        child: Card(
          semanticContainer: true,
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              Expanded(
                child: CachedNetworkImage(
                    imageUrl: thumbnail == null || thumbnail!.isEmpty
                        ? 'null'
                        : thumbnail!,
                    progressIndicatorBuilder:
                        (context, url, downloadProgress) =>
                            CircularProgressIndicator(
                                value: downloadProgress.progress),
                    errorWidget: (context, url, error) =>
                        const Icon(Icons.error),
                    fit: BoxFit.scaleDown),
              ),
              Text(
                title,
                style: const TextStyle(fontWeight: FontWeight.bold),
              )
            ],
          ),
        ),
      ),
    );
  }
}
