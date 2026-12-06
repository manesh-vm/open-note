import 'package:flutter/material.dart';
import 'package:open_note/app.dart';
import 'package:open_note/core/bootstrap.dart';

Future<void> main() async {
  await bootstrap();
  runApp(const OpenNoteApp());
}
