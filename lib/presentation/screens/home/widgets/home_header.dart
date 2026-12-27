import 'package:flutter/material.dart';
import 'package:tasky/core/extensions/context_extensions.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/formatters/greeting_helper.dart';
import 'package:tasky/presentation/widgets/profile_avatar.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({
    super.key,
    required this.name,
    required this.date,
    required this.now,
    this.avatarPath,
  });

  final String name;
  final String date;
  final String? avatarPath;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final greeting = GreetingHelper.getGreeting(
      now,
      AppLocalizations.of(context)!,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                date.toUpperCase(),
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  letterSpacing: context.tracking(1),
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: AppSizes.s8),
              Text(
                '$greeting,\n$name.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        SizedBox(width: AppSizes.s12),
        ProfileAvatar(path: avatarPath, size: AppSizes.avatarSmall),
      ],
    );
  }
}
