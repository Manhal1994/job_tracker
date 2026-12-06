import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:job_tracker/core/config/flavor_config.dart';
import 'package:job_tracker/core/database/app_database.dart';
import 'package:job_tracker/core/database/connection.dart';
import 'package:job_tracker/core/sync/sync_service.dart';
import 'package:job_tracker/features/applications/data/drift_application_repository.dart';
import 'package:job_tracker/features/applications/data/local_notification_reminder_scheduler.dart';
import 'package:job_tracker/features/applications/data/reminder_application_repository.dart';
import 'package:job_tracker/features/applications/data/remote/fake_remote_data_source.dart';
import 'package:job_tracker/features/applications/data/remote/remote_application_data_source.dart';
import 'package:job_tracker/features/applications/data/remote/supabase_remote_data_source.dart';
import 'package:job_tracker/features/applications/domain/reminder_scheduler.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies(FlavorConfig config) async {
  final scheduler = LocalNotificationReminderScheduler();
  await scheduler.init();

  RemoteApplicationDataSource remote;
  if (config.hasSupabase) {
    await Supabase.initialize(
      url: config.supabaseUrl,
      anonKey: config.supabaseAnonKey,
    );
    final auth = Supabase.instance.client.auth;
    if (auth.currentSession == null) await auth.signInAnonymously();
    remote = SupabaseRemoteDataSource(Supabase.instance.client);
  } else {
    // No backend configured: the app still works fully offline.
    remote = FakeRemoteDataSource();
  }

  getIt
    ..registerSingleton<FlavorConfig>(config)
    ..registerSingleton<AppDatabase>(
      AppDatabase(openConnection()),
      dispose: (db) => db.close(),
    )
    ..registerSingleton<ReminderScheduler>(scheduler)
    ..registerSingleton<RemoteApplicationDataSource>(remote)
    ..registerSingleton<ApplicationRepository>(
      ReminderApplicationRepository(
        DriftApplicationRepository(
          getIt<AppDatabase>(),
          getIt<RemoteApplicationDataSource>(),
          // Resolved lazily to avoid a circular dependency.
          onChanged: () => getIt<SyncService>().requestSync(),
        ),
        getIt<ReminderScheduler>(),
      ),
    )
    ..registerSingleton<SyncService>(
      SyncService(
        getIt<ApplicationRepository>(),
        Connectivity().onConnectivityChanged,
      ),
    );
}
