import 'package:flutter/material.dart';

class NameInputDialog extends StatefulWidget {
  final String title;
  final String hintText;
  final String buttonText;
  final Function(String) onSubmit;

  const NameInputDialog({
    super.key,
    required this.title,
    required this.hintText,
    required this.buttonText,
    required this.onSubmit,
  });

  @override
  State<NameInputDialog> createState() => _NameInputDialogState();
}

class _NameInputDialogState extends State<NameInputDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Widget dialogContent = AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
        autofocus: true,
        decoration: InputDecoration(
          hintText: widget.hintText,
          border: const OutlineInputBorder(),
        ),
        onSubmitted: (value) => _submit(),
      ),
      actions: [
       /* TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),*/
        ElevatedButton(
          onPressed: _submit,
          child: Text(widget.buttonText),
        ),
      ],
    );

      return PopScope(
        canPop: false,
        child: dialogContent,
      );


  }


  void _submit() {
    final name = _controller.text.trim();
    if (name.isNotEmpty) {
      widget.onSubmit(name);
      Navigator.of(context).pop();
    }
  }
}