import 'dart:io'; // For Platform check
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:home_rent/utils/responsive_screen.dart';

// Remove duplicate imports
// import 'package:home_rent/utils/utils.dart';

/// Utility class to check platform
class Utils {
  static bool isAndroidPlatform() {
    return Platform.isAndroid;
  }
}

class ProgressWidget extends StatelessWidget {
  final Widget child;
  final bool isShow;
  final double opacity;
  final Color color;
  final Animation<Color?>? valueColor;

  const ProgressWidget({
    super.key,
    required this.child,
    required this.isShow,
    this.opacity = 0.3,
    this.color = Colors.grey,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    List<Widget> widgetList = [];
    widgetList.add(child);

    if (isShow) {
      final modal = Stack(
        children: [
          Opacity(
            opacity: opacity,
            child: ModalBarrier(dismissible: false, color: color),
          ),
          Center(
            child: Utils.isAndroidPlatform()
                ? CircularProgressIndicator(
                    valueColor: valueColor,
                  )
                : const CupertinoActivityIndicator(
                    animating: true,
                  ),
          ),
        ],
      );
      widgetList.add(modal);
    }

    return Stack(
      children: widgetList,
    );
  }
}
