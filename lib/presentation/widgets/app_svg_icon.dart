import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class AppSvgIcon extends StatelessWidget {
  const AppSvgIcon({
    super.key,
    required this.assetPath,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final String assetPath;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final iconSize = size ?? iconTheme.size ?? AppSizes.icon24;
    final iconColor =
        color ?? iconTheme.color ?? Theme.of(context).colorScheme.onSurface;

    return SvgPicture.asset(
      assetPath,
      width: iconSize,
      height: iconSize,
      semanticsLabel: semanticLabel,
      colorFilter: ColorFilter.mode(iconColor, BlendMode.srcIn),
    );
  }
}
