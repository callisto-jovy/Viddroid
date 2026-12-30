import 'package:material_ui/material_ui.dart';
import 'package:viddroid/widgets/settings/base_settings_tile.dart';

import 'abstract_settings_tile.dart';

class SettingsSection extends StatelessWidget {
  const SettingsSection({
    required this.tiles,
    this.margin,
    required this.title,
    required this.icon,
    super.key,
  });

  final List<SimpleSettingsTile> tiles;
  final EdgeInsetsDirectional? margin;
  final Widget icon;
  final Widget title;

  @override
  Widget build(BuildContext context) {
    final bool isLastNonDescriptive = (tiles.last).description == null;
    final TextScaler textScaler = MediaQuery.textScalerOf(context);

    return Padding(
      padding: margin ??
          EdgeInsets.only(
            top: textScaler.scale(14),
            bottom: isLastNonDescriptive
                ? textScaler.scale(27)
                : textScaler.scale(10),
            left: 16,
            right: 16,
          ),
      child: Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                  padding: EdgeInsetsDirectional.only(
                    bottom: textScaler.scale(14),
                  ),
                  child: DefaultTextStyle.merge(
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w700),
                      child: title)),
              // TODO: Remove scrolling in the card itself, make the card expand and scrollable
              Flexible(
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: buildTileList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTileList() {
    return ListView.builder(
      shrinkWrap: true,
      itemCount: tiles.length,
      padding: EdgeInsets.zero,
      itemBuilder: (BuildContext context, int index) {
        final tile = tiles[index];

        var enableTop = false;

        if (index == 0 ||
            (index > 0 && (tiles[index - 1]).description != null)) {
          enableTop = true;
        }

        var enableBottom = false;

        if (index == tiles.length - 1 ||
            (index < tiles.length && (tile).description != null)) {
          enableBottom = true;
        }
        return SettingsTileAdditionalInfo(
          enableTopBorderRadius: enableTop,
          enableBottomBorderRadius: enableBottom,
          needToShowDivider: index != tiles.length - 1,
          child: tile,
        );
      },
    );
  }
}
