import 'package:material_ui/material_ui.dart';

/// Reusable single-field text input dialog that safely owns and disposes its controller.
class TextPromptDialog extends StatefulWidget {
  const TextPromptDialog({
    super.key,
    required this.title,
    required this.labelText,
    required this.confirmLabel,
    this.initialValue = '',
    this.hintText,
    this.maxLength = 24,
    this.textCapitalization = TextCapitalization.none,
    this.inputKey,
    this.confirmKey,
  });

  final String title;
  final String labelText;
  final String confirmLabel;
  final String initialValue;
  final String? hintText;
  final int maxLength;
  final TextCapitalization textCapitalization;
  final Key? inputKey;
  final Key? confirmKey;

  /// Shows a [TextPromptDialog] and returns the trimmed value, or null if cancelled.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    required String labelText,
    required String confirmLabel,
    String initialValue = '',
    String? hintText,
    int maxLength = 24,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Key? inputKey,
    Key? confirmKey,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => TextPromptDialog(
        title: title,
        labelText: labelText,
        confirmLabel: confirmLabel,
        initialValue: initialValue,
        hintText: hintText,
        maxLength: maxLength,
        textCapitalization: textCapitalization,
        inputKey: inputKey,
        confirmKey: confirmKey,
      ),
    );
  }

  @override
  State<TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<TextPromptDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: widget.inputKey,
        controller: _controller,
        autofocus: true,
        maxLength: widget.maxLength,
        textCapitalization: widget.textCapitalization,
        decoration: InputDecoration(
          labelText: widget.labelText,
          hintText: widget.hintText,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          key: widget.confirmKey,
          onPressed: _submit,
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
