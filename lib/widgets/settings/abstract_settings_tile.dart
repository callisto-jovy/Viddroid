import 'package:material_ui/material_ui.dart';

mixin SettingsTile {
  Widget buildSetting(final BuildContext context,
      {required SettingsTileAdditionalInfo additionalInfo,
      required bool enabled,
      Widget? description,
      required Widget titleContent}) {
    return IgnorePointer(
      ignoring: !enabled,
      child: Column(
        children: [
          _buildTitle(
              context: context,
              additionalInfo: additionalInfo,
              titleContent: titleContent),
          if (description != null)
            _buildDescription(
                context: context,
                additionalInfo: additionalInfo,
                description: description),
        ],
      ),
    );
  }

  Widget _buildDescription(
      {required BuildContext context,
      required SettingsTileAdditionalInfo additionalInfo,
      required Widget description}) {
    final textScaler = MediaQuery.textScalerOf(context);

    return Container(
      width: MediaQuery.of(context).size.width,
      padding: EdgeInsets.only(
        // Aligned with the title, which follows the leading icon.
        left: 54,
        right: 18,
        bottom: textScaler.scale(16),
      ),
      decoration: const BoxDecoration(),
      child: DefaultTextStyle.merge(
        style: TextStyle(
            height: 1.4, color: Theme.of(context).colorScheme.onSurfaceVariant),
        child: description,
      ),
    );
  }

  Widget _buildTitle(
      {required BuildContext context,
      required SettingsTileAdditionalInfo additionalInfo,
      required Widget titleContent}) {
    return ClipRRect(
      borderRadius: BorderRadius.vertical(
        top: additionalInfo.enableTopBorderRadius
            ? const Radius.circular(12)
            : Radius.zero,
        bottom: additionalInfo.enableBottomBorderRadius
            ? const Radius.circular(12)
            : Radius.zero,
      ),
      child: Material(
        color: Colors.transparent,
        child: titleContent,
      ),
    );
  }
}

class SettingsTileAdditionalInfo extends InheritedWidget {
  final bool needToShowDivider;
  final bool enableTopBorderRadius;
  final bool enableBottomBorderRadius;

  const SettingsTileAdditionalInfo({
    super.key,
    required this.needToShowDivider,
    required this.enableTopBorderRadius,
    required this.enableBottomBorderRadius,
    required super.child,
  });

  @override
  bool updateShouldNotify(SettingsTileAdditionalInfo oldWidget) => true;

  static SettingsTileAdditionalInfo of(BuildContext context) {
    final SettingsTileAdditionalInfo? result = context
        .dependOnInheritedWidgetOfExactType<SettingsTileAdditionalInfo>();

    return result ??
        const SettingsTileAdditionalInfo(
          needToShowDivider: true,
          enableBottomBorderRadius: true,
          enableTopBorderRadius: true,
          child: SizedBox(),
        );
  }
}
