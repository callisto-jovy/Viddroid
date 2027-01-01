import 'package:material_ui/material_ui.dart';

SnackBar _snackbar(IconData icon, Color color, String message) => SnackBar(
      content: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 12),
          Expanded(
              child:
                  Text(message, maxLines: 4, overflow: TextOverflow.ellipsis)),
        ],
      ),
    );

SnackBar successSnackbar(String message) =>
    _snackbar(Icons.check_circle, const Color(0xFF4CC38A), message);

SnackBar infoSnackbar(String message) =>
    _snackbar(Icons.info, const Color(0xFF7FB0FF), message);

SnackBar errorSnackbar(String message) =>
    _snackbar(Icons.error, const Color(0xFFFF6B6B), message);
