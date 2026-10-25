import 'package:flutter/material.dart';

// Small reusable dialogs.

// "Are you sure?" dialog. Returns true if the user confirmed.
Future<bool> confirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmText = 'Delete',
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel')),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(confirmText),
        ),
      ],
    ),
  );
  return ok == true;
}

// One text field in a form dialog.
class FormFieldSpec {
  final String label;
  final String initial;
  final bool isNumber;
  final bool isPassword;

  const FormFieldSpec(this.label,
      {this.initial = '', this.isNumber = false, this.isPassword = false});
}

// A dialog with a few text fields and a "Save" button.
// Returns the typed values (in the same order as [fields]),
// or null if cancelled. Every field is required.
Future<List<String>?> formDialog(
  BuildContext context, {
  required String title,
  required List<FormFieldSpec> fields,
}) {
  return showDialog<List<String>>(
    context: context,
    builder: (_) => _FormDialog(title: title, fields: fields),
  );
}

class _FormDialog extends StatefulWidget {
  final String title;
  final List<FormFieldSpec> fields;
  const _FormDialog({required this.title, required this.fields});

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  late final _controllers = [
    for (final f in widget.fields) TextEditingController(text: f.initial)
  ];
  String? _error;

  void _save() {
    final values = [for (final c in _controllers) c.text.trim()];
    if (values.any((v) => v.isEmpty)) {
      setState(() => _error = 'Please fill in all the fields.');
      return;
    }
    // Number fields must contain a valid number (accept "12,5" too).
    for (var i = 0; i < widget.fields.length; i++) {
      if (widget.fields[i].isNumber &&
          double.tryParse(values[i].replaceAll(',', '.')) == null) {
        setState(() => _error = '"${widget.fields[i].label}" must be a number.');
        return;
      }
    }
    Navigator.pop(context, values);
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < widget.fields.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: _controllers[i],
                  obscureText: widget.fields[i].isPassword,
                  keyboardType: widget.fields[i].isNumber
                      ? const TextInputType.numberWithOptions(decimal: true)
                      : TextInputType.text,
                  decoration: InputDecoration(
                    labelText: widget.fields[i].label,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
            if (_error != null)
              Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
        ),
      ),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}

// Parse a number typed by the user ("12.5" or "12,5").
double parseNumber(String s) => double.parse(s.replaceAll(',', '.'));
