import 'package:flutter/material.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';

/// The signed-in account shown at the top of the cloud sync screen.
class SyncAccountRow extends StatelessWidget {
  const SyncAccountRow({super.key, required this.name, this.email});

  final String name;
  final String? email;

  @override
  Widget build(BuildContext context) {
    return GroupedCard(
      children: [
        NavRow(
          leading: AppSvgIcon(
            assetPath: AppAssets.profileIcon,
            size: AppSizes.icon24,
          ),
          title: name,
          subtitle: email,
        ),
      ],
    );
  }
}
