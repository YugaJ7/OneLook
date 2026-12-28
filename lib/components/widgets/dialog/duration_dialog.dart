import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Asks for a number of days and pops with it, or with null if dismissed.
class CustomDurationDialog extends StatefulWidget {
  // Every day is stored in the supplement's document, so it can't be unlimited.
  static const maxDays = 365;

  const CustomDurationDialog({super.key});

  @override
  State<CustomDurationDialog> createState() => _CustomDurationDialogState();
}

class _CustomDurationDialogState extends State<CustomDurationDialog> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _save() {
    final days = int.tryParse(_controller.text);
    if (days == null || days < 1 || days > CustomDurationDialog.maxDays) {
      setState(() =>
          _error = "Enter a number from 1 to ${CustomDurationDialog.maxDays}");
      return;
    }
    Navigator.pop(context, days);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text("Enter Custom Duration (days)"),
      content: TextField(
        controller: _controller,
        keyboardType: TextInputType.number,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: InputDecoration(hintText: "e.g. 120", errorText: _error),
      ),
      actions: [
        TextButton(onPressed: _save, child: const Text("Save")),
      ],
    );
  }
}
