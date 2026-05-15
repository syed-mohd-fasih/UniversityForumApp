import 'package:flutter/material.dart';

// 📚 Helper function — not a widget class. Calling this from a BlocListener
// is cleaner than duplicating SnackBar setup in every screen.
// hideCurrentSnackBar() prevents stacking multiple error messages.
void showErrorSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red.shade700,
        behavior: SnackBarBehavior.floating,
      ),
    );
}
