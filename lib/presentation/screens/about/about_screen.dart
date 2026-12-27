import 'package:flutter/material.dart';
import 'package:tasky/presentation/widgets/app_snack_bar.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:flutter/services.dart';
import 'package:tasky/core/constants/app_info.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/screens/about/widgets/about_header_card.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';
import 'package:tasky/presentation/widgets/section_label.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _contactSupport(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;

    final uri = Uri(
      scheme: 'mailto',
      path: AppInfo.supportEmail,
      queryParameters: {'subject': '${AppInfo.name} Support'},
    );

    if (await launchUrl(uri)) return;

    await Clipboard.setData(const ClipboardData(text: AppInfo.supportEmail));

    AppSnackBar.show(messenger, message: l10n.supportCopied);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.aboutTasky)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          const AboutHeaderCard(),
          SizedBox(height: AppSizes.s24),
          SectionLabel(AppLocalizations.of(context)!.appInformation),
          GroupedCard(
            children: [
              NavRow(
                leading: const Icon(Icons.info_outline_rounded),
                title: AppLocalizations.of(context)!.version,
                trailing: Text(
                  AppInfo.version,
                  style: theme.textTheme.bodySmall,
                ),
              ),
              NavRow(
                leading: const Icon(Icons.shield_outlined),
                title: AppLocalizations.of(context)!.privacyData,
                subtitle: AppLocalizations.of(context)!.localStorageCloud,
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.privacy),
              ),
              NavRow(
                leading: const Icon(Icons.mail_outline_rounded),
                title: AppLocalizations.of(context)!.contactSupport,
                subtitle: AppInfo.supportEmail,
                onTap: () => _contactSupport(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
