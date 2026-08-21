import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class AppImage {
  const AppImage._();

  static Image asset(
    String name, {
    BoxFit? fit,
    double? width,
    double? height,
  }) => Image.asset(name, fit: fit, width: width, height: height);

  static SvgPicture svg(
    String assetName, {
    Color? color,
    double? height,
    double? width,
    BoxFit fit = BoxFit.contain,
    Alignment alignment = Alignment.center,
    Widget Function(BuildContext)? placeholderBuilder,
  }) => SvgPicture.asset(
    assetName,
    alignment: alignment,
    height: height,
    width: width,
    fit: fit,
    placeholderBuilder: placeholderBuilder,
    colorFilter: color != null
        ? ColorFilter.mode(color, BlendMode.srcIn)
        : null,
  );
}
