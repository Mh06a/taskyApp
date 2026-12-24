import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/profile_avatar.dart';

/// Large avatar with the change photo and "Remove photo" actions.
class EditProfileAvatar extends StatelessWidget {
  const EditProfileAvatar({
    super.key,
    required this.avatarPath,
    required this.hasAvatar,
    required this.isPicking,
    required this.isBusy,
    required this.onPick,
    required this.onRemove,
  });

  final String? avatarPath;
  final bool hasAvatar;
  final bool isPicking;
  final bool isBusy;
  final VoidCallback onPick;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ProfileAvatar(
                path: avatarPath,
                size: AppSizes.avatarLarge,
                fallback: AppSvgIcon(
                  assetPath: AppAssets.profileIcon,
                  size: AppSizes.icon32,
                  color: colorScheme.primary,
                ),
              ),
              PositionedDirectional(
                end: 0,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Theme.of(context).colorScheme.surface,
                      width: AppSizes.stroke2,
                    ),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(AppSizes.s8),
                    child: isPicking
                        ? SizedBox.square(
                            dimension: AppSizes.icon16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colorScheme.onPrimary,
                            ),
                          )
                        : Icon(
                            Icons.camera_alt_rounded,
                            size: AppSizes.icon16,
                            color: colorScheme.onPrimary,
                          ),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: AppSizes.s8),
          TextButton(
            onPressed: isBusy ? null : onPick,
            child: Text(
              isPicking
                  ? AppLocalizations.of(context)!.selectingPhoto
                  : AppLocalizations.of(context)!.changePhoto,
            ),
          ),
          if (hasAvatar)
            TextButton(
              onPressed: isBusy ? null : onRemove,
              child: Text(
                AppLocalizations.of(context)!.removePhoto,
                style: TextStyle(color: colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
