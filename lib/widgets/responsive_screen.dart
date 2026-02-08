import 'package:flutter/material.dart';

class Screen {
  final Size screenSize; // make it final to enforce initialization

  // Constructor requires a non-null Size
  Screen(this.screenSize);

  // Optional named constructor for internal use
  Screen._internal(Size size) : screenSize = size;

  double wp(double percentage) {
    return percentage / 100 * screenSize.width;
  }

  double hp(double percentage) {
    return percentage / 100 * screenSize.height;
  }

  double getWidthPx(int pixels) {
    return (pixels / 3.61) / 100 * screenSize.width;
  }
}
