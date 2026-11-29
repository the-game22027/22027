import 'dart:ui';

/// Maps the preview's 390 × 844 artboard onto the real screen: x and sizes follow the width,
/// y follows the height, so circles stay round and a world fills any phone.
class DesignSpace {
  DesignSpace(Size size)
    : widthScale = size.width / artboardWidth,
      heightScale = size.height / artboardHeight;

  static const artboardWidth = 390.0;
  static const artboardHeight = 844.0;

  final double widthScale;
  final double heightScale;

  double x(double artboardX) => artboardX * widthScale;
  double y(double artboardY) => artboardY * heightScale;

  /// A length (radius, width, stroke) on the artboard.
  double length(double artboardLength) => artboardLength * widthScale;

  Offset point(double artboardX, double artboardY) =>
      Offset(x(artboardX), y(artboardY));

  /// A rectangle as the artboard's CSS gives it: left, top, width, height.
  Rect rect(double left, double top, double width, double height) =>
      Rect.fromLTWH(x(left), y(top), length(width), y(top + height) - y(top));
}
