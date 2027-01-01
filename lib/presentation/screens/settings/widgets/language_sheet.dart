import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/enums/app_language.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/presentation/formatters/settings_labels.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/radio_option_tile.dart';
import 'package:tasky/presentation/widgets/sheet_header.dart';

/// Bottom sheet for choosing the app language.
class LanguageSheet extends StatelessWidget {
  const LanguageSheet({super.key});

  static Future<void> show(BuildContext context) {
    final controller = context.read<SettingsController>();

    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => ChangeNotifierProvider<SettingsController>.value(
        value: controller,
        child: const LanguageSheet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SettingsController>();

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          AppSizes.s20,
          0,
          AppSizes.s20,
          AppSizes.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(title: AppLocalizations.of(context)!.language),
            SizedBox(height: AppSizes.s8),
            for (final language in AppLanguage.values)
              RadioOptionTile(
                title: SettingsLabels.language(
                  language,
                  AppLocalizations.of(context)!,
                ),
                selected: controller.language == language,
                onTap: () => controller.changeLanguage(language),
              ),
            SizedBox(height: AppSizes.s8),
            AppButton(
              text: AppLocalizations.of(context)!.done,
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }
}
