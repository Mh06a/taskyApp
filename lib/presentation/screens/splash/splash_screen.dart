import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tasky/presentation/controllers/splash_controller.dart';
import 'package:tasky/presentation/screens/splash/splash_destination.dart';
import 'package:tasky/presentation/screens/splash/widgets/splash_logo.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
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
    } catch (_) {
      if (!mounted) return;
      navigator.pushReplacementNamed(SplashDestination.onboarding.routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: SplashLogo()));
  }
}
