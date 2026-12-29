import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/formatters/settings_labels.dart';
import 'package:tasky/presentation/screens/settings/widgets/appearance_sheet.dart';
import 'package:tasky/presentation/screens/settings/widgets/language_sheet.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';
import 'package:tasky/presentation/widgets/section_label.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();
    final navigator = Navigator.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.settings)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          SectionLabel(AppLocalizations.of(context)!.preferences),
          GroupedCard(
            children: [
              NavRow(
                leading: const AppSvgIcon(assetPath: AppAssets.moonIcon),
                title: AppLocalizations.of(context)!.appearance,
                subtitle: SettingsLabels.themeMode(
                  settings.themeMode,
                  AppLocalizations.of(context)!,
                ),
                onTap: () => AppearanceSheet.show(context),
              ),
              NavRow(
                leading: const AppSvgIcon(assetPath: AppAssets.languageIcon),
                title: AppLocalizations.of(context)!.language,
                subtitle: SettingsLabels.language(
                  settings.language,
                  AppLocalizations.of(context)!,
                ),
                onTap: () => LanguageSheet.show(context),
              ),
              NavRow(
                leading: const Icon(Icons.notifications_none_rounded),
                title: AppLocalizations.of(context)!.notifications,
                subtitle: SettingsLabels.reminders(
                  enabled: settings.notificationsEnabled,
                  l10n: AppLocalizations.of(context)!,
                ),
                onTap: () => navigator.pushNamed(AppRoutes.notifications),
              ),
            ],
          ),
          SizedBox(height: AppSizes.s24),
          SectionLabel(AppLocalizations.of(context)!.aboutSection),
          GroupedCard(
            children: [
              NavRow(
                leading: const Icon(Icons.info_outline_rounded),
                title: AppLocalizations.of(context)!.aboutTasky,
                onTap: () => navigator.pushNamed(AppRoutes.about),
              ),
              NavRow(
                leading: const Icon(Icons.shield_outlined),
                title: AppLocalizations.of(context)!.privacyData,
                onTap: () => navigator.pushNamed(AppRoutes.privacy),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
