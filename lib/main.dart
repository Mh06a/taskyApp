import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tasky/app/di/app_dependencies.dart';
import 'package:tasky/presentation/app/tasky_app.dart';

Future<void> main() async {
  // debugPrint also prints in release builds, where errors can carry user and
  // task IDs into the device log.
  if (kReleaseMode) debugPrint = (String? message, {int? wrapWidth}) {};

  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  final dependencies = await AppDependencies.create();

  runApp(TaskyApp(dependencies: dependencies));
}
