import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/profile_avatar.dart';

/// Avatar with the user's name and either guest mode or their email.
class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    required this.name,
    required this.subtitle,
    this.avatarPath,
  });

  final String name;
  final String subtitle;
  final String? avatarPath;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        ProfileAvatar(
          path: avatarPath,
          size: AppSizes.avatarSummary,
          fallback: AppSvgIcon(
            assetPath: AppAssets.profileIcon,
            size: AppSizes.icon18,
            color: theme.colorScheme.primary,
          ),
        ),
        SizedBox(width: AppSizes.s16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                subtitle,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
