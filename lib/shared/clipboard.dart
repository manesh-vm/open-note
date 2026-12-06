import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Copies [text] and confirms with a snackbar.
Future<void> copyWithFeedback(BuildContext context, String text, {String message = 'Copied to clipboard'}) async {
  final messenger = ScaffoldMessenger.of(context);
  await Clipboard.setData(ClipboardData(text: text));
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 2)));
}
