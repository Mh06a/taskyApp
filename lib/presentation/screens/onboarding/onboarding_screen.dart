import 'package:flutter/material.dart';
import 'package:tasky/presentation/widgets/app_snack_bar.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:tasky/core/constants/app_routes.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/presentation/controllers/onboarding_controller.dart';
import 'package:tasky/presentation/screens/onboarding/data/onboarding_data.dart';
import 'package:tasky/presentation/screens/onboarding/models/onboarding_item.dart';
import 'package:tasky/presentation/screens/onboarding/widgets/onboarding_content.dart';
import 'package:tasky/presentation/screens/onboarding/widgets/onboarding_header.dart';
import 'package:tasky/presentation/screens/onboarding/widgets/onboarding_indicator.dart';
import 'package:tasky/presentation/widgets/app_button.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  Future<void> _finishOnboarding(BuildContext context) async {
    final controller = context.read<OnboardingController>();
    final success = await controller.finishOnboarding();

    if (!context.mounted) return;

    if (success) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.welcome);
      return;
    }

    AppSnackBar.show(
      ScaffoldMessenger.of(context),
      message: AppLocalizations.of(context)!.somethingWentWrong,
      type: AppSnackBarType.error,
    );
  }

  void _nextPage(BuildContext context) {
    final controller = context.read<OnboardingController>();
    if (controller.isLastPage) {
      _finishOnboarding(context);
      return;
    }

    controller.pageController.nextPage(
      duration: AppSizes.durationNormal,
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<OnboardingController>();
    final isLastPage = controller.isLastPage;
    final l10n = AppLocalizations.of(context)!;
    final imagePaths = OnboardingData.imagePathsFor(
      Localizations.localeOf(context),
    );
    final pages = [
      OnboardingItem(
        title: l10n.onboardingCaptureTitle,
        description: l10n.onboardingCaptureDescription,
        imagePath: imagePaths[0],
      ),
      OnboardingItem(
        title: l10n.onboardingOverviewTitle,
        description: l10n.onboardingOverviewDescription,
        imagePath: imagePaths[1],
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: AppSizes.screenHorizontalPadding,
            vertical: AppSizes.screenVerticalPadding,
          ),
          child: Column(
            children: [
              OnboardingHeader(
                currentPage: controller.currentPage,
                totalPages: pages.length,
                onSkip: () => _finishOnboarding(context),
                isFinishing: controller.isFinishing,
                showSkip: controller.currentPage != 1,
              ),
              SizedBox(height: AppSizes.s16),
              Expanded(
                child: PageView.builder(
                  controller: controller.pageController,
                  itemCount: pages.length,
                  onPageChanged: controller.updatePage,
                  itemBuilder: (context, index) {
                    return OnboardingContent(item: pages[index]);
                  },
                ),
              ),
              SizedBox(height: AppSizes.s24),
              OnboardingIndicator(
                controller: controller.pageController,
                count: pages.length,
              ),
              SizedBox(height: AppSizes.s24),
              AppButton(
                text: isLastPage ? l10n.getStarted : l10n.next,
                onPressed: controller.isFinishing
                    ? null
                    : () => _nextPage(context),
                isLoading: controller.isFinishing,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
