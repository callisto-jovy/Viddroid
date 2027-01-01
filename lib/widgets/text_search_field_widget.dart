import 'package:material_ui/material_ui.dart';

class TextSearchField extends StatelessWidget {
  final Function(String) onSubmitted;
  final TextEditingController? controller;

  final GlobalKey<FormFieldState> formFieldKey;

  const TextSearchField(
      {super.key,
      this.controller,
      required this.onSubmitted,
      required this.formFieldKey});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: TextFormField(
          key: formFieldKey,
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(15.0)))),
          validator: (String? val) => (val == null || val.isEmpty)
              ? 'Please enter a search term first.'
              : null,
          onFieldSubmitted: (value) {
            if (formFieldKey.currentState != null &&
                formFieldKey.currentState!.validate()) {
              onSubmitted.call(value);
            }
          }),
    );
  }
}
