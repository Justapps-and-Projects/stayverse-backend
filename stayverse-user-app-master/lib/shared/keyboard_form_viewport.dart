import 'package:flutter/material.dart';

/// Keeps short forms full-height and lets them scroll when the keyboard opens.
class KeyboardFormViewport extends StatelessWidget {
  const KeyboardFormViewport({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
      builder: (context, bounds) => SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: bounds.maxHeight),
              child: IntrinsicHeight(child: child),
            ),
          ));
}
