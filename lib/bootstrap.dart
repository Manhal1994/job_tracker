import 'package:flutter/material.dart';
import 'package:job_tracker/app.dart';
import 'package:job_tracker/core/config/flavor_config.dart';
import 'package:job_tracker/core/di/injection.dart';
import 'package:job_tracker/core/sync/sync_service.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';

Future<void> bootstrap(FlavorConfig config) async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies(config);
  getIt<SyncService>().start();
  runApp(App(repository: getIt<ApplicationRepository>()));
}
