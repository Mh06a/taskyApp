import 'dart:io';
import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_sizes.dart';

class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, this.path, this.size, this.fallback});

  final String? path;
  final double? size;
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final resolvedSize = size ?? AppSizes.avatarMedium;
    final imagePath = path;

    return SizedBox.square(
      dimension: resolvedSize,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: theme.colorScheme.surface,
          border: Border.all(
            color: theme.colorScheme.outlineVariant,
            width: AppSizes.stroke1_5,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(AppSizes.s2),
          child: ClipOval(
            child: ColoredBox(
              color: theme.colorScheme.primaryContainer,
              child: SizedBox.expand(
                child: imagePath == null || imagePath.isEmpty
                    ? (fallback ?? _fallbackIcon(theme, resolvedSize))
                    : Image.file(
                        File(imagePath),
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            fallback ?? _fallbackIcon(theme, resolvedSize),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _fallbackIcon(ThemeData theme, double avatarSize) {
    return Center(
      child: Icon(
        Icons.person_rounded,
        size: avatarSize * 0.5,
        color: theme.colorScheme.onPrimaryContainer,
      ),
    );
  }
}
