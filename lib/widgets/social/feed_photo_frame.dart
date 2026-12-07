import 'package:flutter/material.dart';

/// Deja la foto en su proporción, sin pasar de 4:5 cuando es vertical.
class FeedPhotoFrame extends StatelessWidget {
  const FeedPhotoFrame({super.key, required this.child});

  static const maxPortraitAspect = 4 / 5;

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ConstrainedBox(
        constraints: BoxConstraints(maxHeight: constraints.maxWidth / maxPortraitAspect),
        child: child,
      ),
    );
  }
}
