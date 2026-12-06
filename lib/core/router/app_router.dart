import 'package:go_router/go_router.dart';
import 'package:job_tracker/features/applications/domain/entities/job_application.dart';
import 'package:job_tracker/features/applications/presentation/pages/application_form_page.dart';
import 'package:job_tracker/features/applications/presentation/pages/applications_page.dart';
import 'package:job_tracker/features/applications/presentation/pages/stats_page.dart';

GoRouter buildRouter() => GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const ApplicationsPage(),
          routes: [
            GoRoute(
              path: 'form',
              builder: (context, state) => ApplicationFormPage(
                initial: state.extra as JobApplication?,
              ),
            ),
            GoRoute(
              path: 'stats',
              builder: (context, state) => const StatsPage(),
            ),
          ],
        ),
      ],
    );
