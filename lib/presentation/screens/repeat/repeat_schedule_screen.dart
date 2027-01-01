import 'package:flutter/material.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_assets.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/extensions/date_extensions.dart';
import 'package:tasky/presentation/controllers/repeat_schedule_controller.dart';
import 'package:tasky/presentation/formatters/recurrence_formatter.dart';
import 'package:tasky/presentation/screens/repeat/widgets/repeat_custom_fields.dart';
import 'package:tasky/presentation/screens/repeat/widgets/repeat_end_date_row.dart';
import 'package:tasky/presentation/screens/repeat/widgets/repeat_frequency_picker.dart';
import 'package:tasky/presentation/screens/repeat/widgets/repeat_summary.dart';
import 'package:tasky/presentation/screens/repeat/widgets/weekday_chips.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/app_svg_icon.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';
import 'package:tasky/presentation/widgets/form_heading.dart';
import 'package:tasky/presentation/widgets/grouped_card.dart';
import 'package:tasky/presentation/widgets/nav_row.dart';
import 'package:tasky/presentation/widgets/section_label.dart';

/// Lets the user describe how a task repeats. Pops the chosen
/// recurrence rule when saved, or nothing when cancelled.
class RepeatScheduleScreen extends StatelessWidget {
  const RepeatScheduleScreen({super.key});

  Future<void> _pickEndDate(
    BuildContext context,
    RepeatScheduleController controller,
  ) async {
    // Keeps the keyboard from reopening when the picker closes.
    FocusManager.instance.primaryFocus?.unfocus();
    final firstDate = controller.dueDate.dateOnly;
    final currentEndDate = controller.endDate?.dateOnly;
    final initialDate =
        currentEndDate != null && !currentEndDate.isBefore(firstDate)
        ? currentEndDate
        : firstDate;
    final selected = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: DateTime(2100),
    );

    if (selected == null) return;

    controller.setEndDate(selected);
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<RepeatScheduleController>();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.repeatTask)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          FormHeading(
            overline: AppLocalizations.of(context)!.schedule,
            title: AppLocalizations.of(context)!.setRepeatSchedule,
            subtitle: AppLocalizations.of(context)!.repeatScheduleDescription,
          ),
          SizedBox(height: AppSizes.s24),
          Text(
            AppLocalizations.of(context)!.frequency,
            style: theme.textTheme.titleSmall,
          ),
          SizedBox(height: AppSizes.s8),
          RepeatFrequencyPicker(
            selected: controller.choice,
            onSelected: controller.selectChoice,
          ),
          SizedBox(height: AppSizes.s8),
          GroupedCard(
            children: [
              RepeatEndDateRow(
                endDate: controller.endDate,
                onTap: () => _pickEndDate(context, controller),
                onClear: () => controller.setEndDate(null),
              ),
              if (controller.showsMonthDay)
                NavRow(
                  leading: const AppSvgIcon(assetPath: AppAssets.dateIcon),
                  title: AppLocalizations.of(context)!.dayOfMonth,
                  subtitle: AppLocalizations.of(
                    context,
                  )!.dayOfMonthValue(controller.monthDay),
                ),
            ],
          ),
          if (controller.showsCustomFields) ...[
            SizedBox(height: AppSizes.s16),
            RepeatCustomFields(
              intervalController: controller.intervalController,
              unit: controller.unit,
              onUnitChanged: controller.selectUnit,
              errorText: controller.hasInvalidInterval
                  ? AppLocalizations.of(context)!.intervalRange(
                      RepeatScheduleController.minInterval,
                      RepeatScheduleController.maxInterval,
                    )
                  : null,
            ),
          ],
          if (controller.showsWeekdays) ...[
            SizedBox(height: AppSizes.s16),
            SectionLabel(AppLocalizations.of(context)!.repeatOn),
            WeekdayChips(
              selected: controller.weekdays,
              onToggle: controller.toggleWeekday,
            ),
          ],
          SizedBox(height: AppSizes.s24),
          if (controller.rule case final rule?)
            RepeatSummary(
              text: RecurrenceFormatter.summary(
                rule,
                dueDate: controller.dueDate,
                l10n: AppLocalizations.of(context)!,
                locale: Localizations.localeOf(context).toString(),
              ),
            ),
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          Row(
            children: [
              Expanded(
                child: AppOutlinedButton(
                  text: AppLocalizations.of(context)!.cancel,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
              SizedBox(width: AppSizes.s12),
              Expanded(
                child: AppButton(
                  text: AppLocalizations.of(context)!.saveRepeat,
                  onPressed: controller.canSave
                      ? () => Navigator.of(context).pop(controller.rule)
                      : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
