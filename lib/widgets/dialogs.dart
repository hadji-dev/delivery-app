import 'package:flutter/material.dart';

import '../services/image_service.dart';
import 'app_image.dart';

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

// What the form dialog returns.
class FormResult {
  final List<String> values; // typed texts, same order as the fields
  final String image; // chosen photo (base64), '' if the form has none

  FormResult(this.values, this.image);
}

// A dialog with a few text fields (and optionally a photo) and a "Save"
// button. Returns the result, or null if cancelled.
// Every field is required, and so is the photo when [withImage] is true.
Future<FormResult?> formDialog(
  BuildContext context, {
  required String title,
  required List<FormFieldSpec> fields,
  bool withImage = false,
}) {
  return showDialog<FormResult>(
    context: context,
    builder: (_) =>
        _FormDialog(title: title, fields: fields, withImage: withImage),
  );
}

class _FormDialog extends StatefulWidget {
  final String title;
  final List<FormFieldSpec> fields;
  final bool withImage;
  const _FormDialog(
      {required this.title, required this.fields, required this.withImage});

  @override
  State<_FormDialog> createState() => _FormDialogState();
}

class _FormDialogState extends State<_FormDialog> {
  late final _controllers = [
    for (final f in widget.fields) TextEditingController(text: f.initial)
  ];
  String _image = '';
  String? _error;

  Future<void> _pickImage() async {
    try {
      final picked = await ImageService.pickFromGallery();
      if (picked != null) setState(() => _image = picked);
    } catch (e) {
      setState(() => _error = e.toString());
    }
  }

  void _save() {
    final values = [for (final c in _controllers) c.text.trim()];
    if (values.any((v) => v.isEmpty)) {
      setState(() => _error = 'Please fill in all the fields.');
      return;
    }
    if (widget.withImage && _image.isEmpty) {
      setState(() => _error = 'Please choose a photo.');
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
    Navigator.pop(context, FormResult(values, _image));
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
            // Photo preview + button
            if (widget.withImage) ...[
              AppImage(_image, width: 140, height: 100),
              TextButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library),
                label: Text(_image.isEmpty ? 'Choose photo' : 'Change photo'),
              ),
              const SizedBox(height: 8),
            ],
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
