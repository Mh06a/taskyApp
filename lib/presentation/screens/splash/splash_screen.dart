import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/presentation/widgets/app_button.dart';
import 'package:tasky/core/constants/app_sizes.dart';
import 'package:tasky/l10n/app_localizations.dart';
import 'package:tasky/presentation/app/app_navigator.dart';
import 'package:tasky/presentation/controllers/splash_controller.dart';
import 'package:tasky/presentation/screens/splash/widgets/splash_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _failed = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _start();
    });
  }

  Future<void> _start() async {
    final navigator = Navigator.of(context);

    try {
      final destination = await context
          .read<SplashController>()
          .resolveDestination();

      if (!mounted) return;

      navigator.pushReplacementNamed(destination.routeName);
      AppNavigator.markStarted();
    } catch (error) {
      debugPrint('Start-up failed: $error');
      if (!mounted) return;
      setState(() => _failed = true);
    }
  }

  void _retry() {
    setState(() => _failed = false);
    _start();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: Center(
        child: !_failed
            ? const SplashLogo()
            : Padding(
                padding: EdgeInsets.all(AppSizes.screenHorizontalPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.somethingWentWrong, textAlign: TextAlign.center),
                    SizedBox(height: AppSizes.s16),
                    AppButton(text: l10n.tryAgain, onPressed: _retry),
                  ],
                ),
              ),
      ),
    );
  }
}
