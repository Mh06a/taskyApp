import 'package:flutter/material.dart';
import 'package:tasky/presentation/formatters/message_text.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/core/constants/limits.dart';
import 'package:tasky/presentation/controllers/edit_profile_controller.dart';
import 'package:tasky/presentation/screens/profile/widgets/edit_profile_avatar.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/presentation/widgets/app_outlined_button.dart';
import 'package:tasky/presentation/widgets/bottom_action_bar.dart';
import 'package:tasky/presentation/widgets/info_banner.dart';
import 'package:tasky/presentation/widgets/info_banner_tone.dart';
import 'package:tasky/presentation/widgets/labeled_text_field.dart';

class EditProfileScreen extends StatelessWidget {
  const EditProfileScreen({super.key});

  Future<void> _save(
    BuildContext context,
    EditProfileController controller,
  ) async {
    final navigator = Navigator.of(context);

    if (await controller.save()) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<EditProfileController>();
    final error = controller.errorMessage;

    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context)!.editProfile)),
      body: ListView(
        padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
        children: [
          EditProfileAvatar(
            avatarPath: controller.avatarPath,
            hasAvatar: controller.hasAvatar,
            isPicking: controller.isPickingAvatar,
            isBusy: controller.isBusy,
            onPick: controller.pickAvatar,
            onRemove: controller.removeAvatar,
          ),
          SizedBox(height: AppSizes.s24),
          LabeledTextField(
            label: AppLocalizations.of(context)!.displayName,
            initialValue: controller.name,
            hintText: AppLocalizations.of(context)!.yourName,
            helperText: AppLocalizations.of(context)!.shownInGreeting,
            maxLength: Limits.userName,
            textCapitalization: TextCapitalization.words,
            enabled: !controller.isBusy,
            onChanged: controller.updateName,
            errorText: fieldErrorText(
              AppLocalizations.of(context)!,
              controller.nameError,
            ),
          ),
          SizedBox(height: AppSizes.s16),
          LabeledTextField(
            label: AppLocalizations.of(context)!.quoteOptional,
            initialValue: controller.quote,
            hintText: AppLocalizations.of(context)!.defaultQuote,
            maxLength: Limits.quote,
            maxLines: 3,
            enabled: !controller.isBusy,
            onChanged: controller.updateQuote,
            errorText: fieldErrorText(
              AppLocalizations.of(context)!,
              controller.quoteError,
            ),
          ),
          if (error != null) ...[
            SizedBox(height: AppSizes.s16),
            InfoBanner(
              message: error.text(AppLocalizations.of(context)!),
              tone: InfoBannerTone.error,
            ),
          ],
        ],
      ),
      bottomNavigationBar: BottomActionBar(
        children: [
          AppButton(
            text: AppLocalizations.of(context)!.saveProfile,
            isLoading: controller.isSaving,
            onPressed: controller.isBusy
                ? null
                : () => _save(context, controller),
          ),
          AppOutlinedButton(
            text: AppLocalizations.of(context)!.cancel,
            onPressed: controller.isBusy
                ? null
                : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
