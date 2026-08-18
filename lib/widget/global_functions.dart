import 'package:flutter/material.dart';
import 'package:another_flushbar/flushbar.dart';

Future<void> showError(BuildContext context, String message) async {

  if (!context.mounted) return;

  // Create and show the Flushbar
  await Flushbar(
    messageText: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    ),
    backgroundColor: Colors.red,
    duration: const Duration(seconds: 2),
    margin: const EdgeInsets.symmetric(horizontal: 80, vertical: 10),
    borderRadius: BorderRadius.circular(8),
    flushbarPosition: FlushbarPosition.TOP,
  ).show(context);
}


Future<void> showSuccess(BuildContext context, String message) async {

  if (!context.mounted) return;

  // Create and show the Flushbar
  await Flushbar(
    messageText: Text(
      message,
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.bold,
      ),
    ),
    backgroundColor: Colors.green,
    duration: const Duration(seconds: 2),
    margin: const EdgeInsets.symmetric(horizontal: 80, vertical: 10),
    borderRadius: BorderRadius.circular(8),
    flushbarPosition: FlushbarPosition.TOP,
  ).show(context);
}