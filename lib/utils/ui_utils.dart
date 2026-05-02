import 'package:flutter/material.dart';

void showCustomSnackBar(BuildContext context, String message, {bool isError = true}) {
  final snackBar = SnackBar(
    content: Text(
      message,
      style: const TextStyle(
        color: Colors.black,
        fontWeight: FontWeight.bold,
        fontSize: 16,
      ),
    ),
    backgroundColor: isError ? Colors.redAccent.shade100 : Colors.greenAccent.shade100,
    behavior: SnackBarBehavior.floating,
    elevation: 0,
    margin: const EdgeInsets.all(16),
    shape: RoundedRectangleBorder(
      side: const BorderSide(color: Colors.black, width: 3),
      borderRadius: BorderRadius.circular(12),
    ),
    duration: const Duration(seconds: 3),
  );
  
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
