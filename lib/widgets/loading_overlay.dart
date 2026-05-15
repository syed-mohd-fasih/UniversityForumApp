import 'package:flutter/material.dart';

// 📚 Stack-based overlay — sits on top of the screen content.
// ModalBarrier blocks all taps while loading (prevents double-submits).
class LoadingOverlay extends StatelessWidget {
  final Widget child;
  final bool isLoading;

  const LoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading) ...[
          const ModalBarrier(dismissible: false, color: Colors.black38),
          const Center(child: CircularProgressIndicator()),
        ],
      ],
    );
  }
}
