import 'package:material_ui/material_ui.dart';
import 'package:viddroid/widgets/option_item.dart';

/// Taken from: https://github.com/fluttercommunity/chewie/blob/master/lib/src/material/widgets/options_dialog.dart
/// The chewie project is licensed unter the MIT license.
/// All credit goes to the authors.
class OptionsDialog extends StatefulWidget {
  const OptionsDialog({
    super.key,
    required this.options,
    this.cancelButtonText,
  });

  final List<OptionItem> options;
  final String? cancelButtonText;

  @override
  // ignore: library_private_types_in_public_api
  _OptionsDialogState createState() => _OptionsDialogState();
}

class _OptionsDialogState extends State<OptionsDialog> {
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.only(top: 12),
              itemCount: widget.options.length,
              itemBuilder: (context, i) {
                return ListTile(
                  autofocus: i == 0,
                  onTap: widget.options[i].onTap,
                  leading: Icon(widget.options[i].iconData),
                  title: Text(widget.options[i].title),
                  subtitle: widget.options[i].subtitle != null
                      ? Text(widget.options[i].subtitle!)
                      : null,
                );
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Divider(
              thickness: 1.0,
            ),
          ),
          ListTile(
            autofocus: widget.options.isEmpty,
            onTap: () => Navigator.pop(context),
            leading: const Icon(Icons.close),
            title: Text(
              widget.cancelButtonText ?? 'Cancel',
            ),
          ),
        ],
      ),
    );
  }
}
