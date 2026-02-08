import 'package:flutter/widgets.dart';

enum VisibilityFlag {
  visible,
  invisible,
  offscreen,
  gone,
}

class VisibleWidget extends StatelessWidget {
  final VisibilityFlag visibility;
  final Widget child;
  final Widget removedChild;

  // Use 'required' for null-safety
  const VisibleWidget({
    required this.child,
    required this.visibility,
    this.removedChild = const SizedBox.shrink(),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    switch (visibility) {
      case VisibilityFlag.visible:
        return child;
      case VisibilityFlag.invisible:
        return IgnorePointer(
          ignoring: true,
          child: Opacity(
            opacity: 0.0,
            child: child,
          ),
        );
      case VisibilityFlag.offscreen:
        return Offstage(
          offstage: true,
          child: child,
        );
      case VisibilityFlag.gone:
        return removedChild;
    }
  }
}
