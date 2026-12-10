import 'package:flutter/material.dart';
import 'islamic_ai_floating_button.dart';

class IslamicAiOverlay extends StatelessWidget {
  final Widget child;

  const IslamicAiOverlay({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Underlying screen content (Navigator and all sub-routes)
          child,

          // Fixed persistent bottom-right floating round AI button
          Positioned(
            right: 16,
            bottom: bottomPadding + 68,
            child: const IslamicAiFloatingButton(),
          ),
        ],
      ),
    );
  }
}
