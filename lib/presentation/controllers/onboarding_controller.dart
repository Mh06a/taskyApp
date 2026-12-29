import 'package:flutter/material.dart';
import 'package:tasky/presentation/screens/onboarding/data/onboarding_data.dart';
import 'package:tasky/domain/usecases/onboarding/complete_onboarding.dart';

class OnboardingController extends ChangeNotifier {
  OnboardingController({required CompleteOnboarding completeOnboarding})
    : _completeOnboarding = completeOnboarding;

  final CompleteOnboarding _completeOnboarding;
  final PageController pageController = PageController();

  int _currentPage = 0;
  bool _isFinishing = false;
  bool _disposed = false;

  int get currentPage => _currentPage;
  bool get isFinishing => _isFinishing;
  bool get isLastPage => _currentPage == OnboardingData.imagePaths.length - 1;

  // Update the current onboarding page.
  void updatePage(int index) {
    if (_disposed || _currentPage == index) return;

    _currentPage = index;
    notifyListeners();
  }

  // Complete onboarding and save its status.
  Future<bool> finishOnboarding() async {
    if (_disposed || _isFinishing) return false;

    _isFinishing = true;
    _notify();

    try {
      final result = await _completeOnboarding.call();
      return result.when(ok: (_) => true, err: (_) => false);
    } catch (error) {
      debugPrint('Onboarding completion failed: $error');
      return false;
    } finally {
      _isFinishing = false;
      _notify();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    pageController.dispose();
    super.dispose();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }
}
