import 'package:flutter/material.dart';
import 'package:tasky/presentation/widgets/info_banner_tone.dart';
import 'package:tasky/presentation/controllers/settings_controller.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/presentation/widgets/app_snack_bar.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/constants/limits.dart';
import 'package:tasky/presentation/app/app_navigator.dart';
import 'package:tasky/presentation/controllers/task_form_controller.dart';
import 'package:tasky/presentation/screens/tasks/widgets/task_schedule_card.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';
import 'package:tasky/presentation/widgets/form_heading.dart';
import 'package:tasky/presentation/widgets/info_banner.dart';
import 'package:tasky/presentation/widgets/labeled_text_field.dart';
import 'package:tasky/presentation/widgets/section_label.dart';

/// Create a new task, or edit an existing one.
class AddTaskScreen extends StatelessWidget {
  const AddTaskScreen({super.key});

  /// Drops the focus before another route opens. Otherwise the text field
  /// gets it back on return and the keyboard covers the schedule and Save.
  void _closeKeyboard() => FocusManager.instance.primaryFocus?.unfocus();

  Future<void> _pickDate(
    BuildContext context,
    TaskFormController controller,
  ) async {
    _closeKeyboard();
    final selected = await showDatePicker(
      context: context,
      initialDate: controller.dueDate ?? controller.now,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (selected == null) return;

    controller.setDate(selected);
  }

  Future<void> _pickTime(
    BuildContext context,
    TaskFormController controller,
  ) async {
    _closeKeyboard();
    final selected = await showTimePicker(
      context: context,
      initialTime: controller.time ?? TimeOfDay.fromDateTime(controller.now),
    );

    if (selected == null) return;

    controller.setTime(selected);
  }

  Future<void> _pickRepeat(
    BuildContext context,
    TaskFormController controller,
  ) async {
    final dueDate = controller.dueDate;
    if (dueDate == null) return;
    _closeKeyboard();

    final rule = await AppNavigator.openRepeatSchedule(
      context,
      dueDate: dueDate,
      rule: controller.recurrenceRule,
    );

    if (rule == null) return;

    controller.setRecurrenceRule(rule);
  }

  Future<void> _save(
    BuildContext context,
    TaskFormController controller,
  ) async {
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    final saved = await controller.submit();
    if (!context.mounted) return;

    if (saved) {
      navigator.pop();
      return;
    }

    final error = controller.errorMessage;

    if (error != null) {
      AppSnackBar.show(
        messenger,
        message: error.text(AppLocalizations.of(context)!),
        type: AppSnackBarType.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TaskFormController>();
    final isEditing = controller.isEditing;
    final isSeries = isEditing && controller.recurrenceRule != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing
              ? AppLocalizations.of(context)!.editTask
              : AppLocalizations.of(context)!.newTask,
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          FormHeading(
            title: isEditing
                ? AppLocalizations.of(context)!.updateTask
                : AppLocalizations.of(context)!.captureTask,
            subtitle: isEditing
                ? null
                : AppLocalizations.of(context)!.captureTaskSubtitle,
          ),
          if (isSeries) ...[
            SizedBox(height: AppSizes.s16),
            InfoBanner(
              message: AppLocalizations.of(context)!.repeatSeriesChanges,
            ),
          ],
          SizedBox(height: AppSizes.s24),
          LabeledTextField(
            label: AppLocalizations.of(context)!.titleRequired,
            controller: controller.titleController,
            hintText: AppLocalizations.of(context)!.taskExample,
            maxLength: Limits.taskTitle,
            autofocus: !isEditing,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.next,
            errorText: fieldErrorText(
              AppLocalizations.of(context)!,
              controller.titleError,
            ),
          ),
          SizedBox(height: AppSizes.s16),
          LabeledTextField(
            label: AppLocalizations.of(context)!.descriptionOptional,
            controller: controller.descriptionController,
            hintText: AppLocalizations.of(context)!.addNotes,
            maxLength: Limits.taskDescription,
            maxLines: 4,
            textCapitalization: TextCapitalization.sentences,
            errorText: fieldErrorText(
              AppLocalizations.of(context)!,
              controller.descriptionError,
            ),
          ),
          SizedBox(height: AppSizes.s16),
          SwitchListTile.adaptive(
            contentPadding: EdgeInsets.zero,
            title: Text(AppLocalizations.of(context)!.important),
            subtitle: Text(AppLocalizations.of(context)!.highlightTask),
            value: controller.isImportant,
            onChanged: controller.setImportant,
            secondary: Icon(
              controller.isImportant
                  ? Icons.star_rounded
                  : Icons.star_outline_rounded,
              color: controller.isImportant
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: AppSizes.s24),
          SectionLabel(AppLocalizations.of(context)!.schedule),
          TaskScheduleCard(
            controller: controller,
            onPickDate: () => _pickDate(context, controller),
            onPickTime: () => _pickTime(context, controller),
            onPickRepeat: () => _pickRepeat(context, controller),
          ),
          if (controller.hasDueTime &&
              !context.select<SettingsController, bool>(
                (settings) => settings.notificationsEnabled,
              )) ...[
            SizedBox(height: AppSizes.s12),
            InfoBanner(
              message: AppLocalizations.of(context)!.remindersOffNotice,
              icon: Icons.notifications_off_outlined,
              tone: InfoBannerTone.warning,
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).pushNamed(AppRoutes.notifications),
              child: Text(AppLocalizations.of(context)!.allowNotifications),
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          Row(
            children: [
              Expanded(
                child: AppOutlinedButton(
                  text: AppLocalizations.of(context)!.cancel,
                  onPressed: controller.isSaving
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ),
              SizedBox(width: AppSizes.s12),
              Expanded(
                child: AppButton(
                  text: isEditing
                      ? AppLocalizations.of(context)!.saveChanges
                      : AppLocalizations.of(context)!.saveTask,
                  isLoading: controller.isSaving,
                  onPressed: () => _save(context, controller),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
