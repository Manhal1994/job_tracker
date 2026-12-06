import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:job_tracker/core/router/app_router.dart';
import 'package:job_tracker/features/applications/domain/repositories/application_repository.dart';
import 'package:job_tracker/features/applications/domain/usecases/change_status.dart';
import 'package:job_tracker/features/applications/presentation/cubit/applications_cubit.dart';
import 'package:job_tracker/l10n/app_localizations.dart';

class App extends StatefulWidget {
  const App({required this.repository, this.locale, super.key});

  final ApplicationRepository repository;

  /// Forces a locale (used in tests); null follows the device language.
  final Locale? locale;

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  late final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ApplicationsCubit(
        widget.repository,
        ChangeStatus(widget.repository),
      )..start(),
      child: MaterialApp.router(
        onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
        routerConfig: _router,
        locale: widget.locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        darkTheme: ThemeData(
          colorSchemeSeed: Colors.indigo,
          brightness: Brightness.dark,
          useMaterial3: true,
        ),
      ),
    );
  }
}
