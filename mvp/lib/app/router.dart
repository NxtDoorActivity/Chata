import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/time/clock.dart';
import '../features/dashboard/presentation/dashboard_screen.dart';
import '../features/entitlement/domain/entitlement.dart';
import '../features/entitlement/presentation/access_screen.dart';
import '../features/exams/presentation/exam_result_screen.dart';
import '../features/exams/presentation/exam_session_screen.dart';
import '../features/exams/presentation/exam_setup_screen.dart';
import '../features/exams/presentation/exams_screen.dart';
import '../features/learn/presentation/lesson_screen.dart';
import '../features/learn/presentation/subjects_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/onboarding/presentation/onboarding_screen.dart';
import '../features/practice/presentation/case_intro_screen.dart';
import '../features/practice/presentation/review_screen.dart';
import '../features/profile/presentation/achievements_screen.dart';
import '../features/profile/presentation/mastery_screen.dart';
import '../features/practice/presentation/practice_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/settings_screen.dart';
import '../features/research/presentation/research_screen.dart';
import '../features/simulator/presentation/case_report_screen.dart';
import '../features/simulator/presentation/encounter_screen.dart';
import '../features/splash/splash_screen.dart';
import 'app_shell.dart';
import 'app_state.dart';

/// Route paths. Notification deep links use these (spec §10, §28).
abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const access = '/access';
  static const learn = '/learn';
  static const subjects = '/learn/subjects';
  static String subject(String id) => '/learn/subjects/$id';
  static String lesson(String id) => '/learn/lesson/$id';
  static const practice = '/practice';
  static String clinicalCase(String id) => '/practice/case/$id';
  static String encounter(String caseId) => '/practice/case/$caseId/encounter';
  static String caseReport(String caseId, String sessionId) =>
      '/practice/case/$caseId/report/${Uri.encodeComponent(sessionId)}';
  static const review = '/practice/review';
  static const exams = '/exams';
  static String examSetup({String? format, String? domain}) => Uri(
    path: '/exams/new',
    queryParameters: {'format': ?format, 'domain': ?domain},
  ).toString();
  static String examSession(String id) =>
      '/exams/session/${Uri.encodeComponent(id)}';
  static String examResult(String id) =>
      '/exams/result/${Uri.encodeComponent(id)}';
  static const research = '/research';
  static const profile = '/profile';
  static const mastery = '/profile/mastery';
  static const achievements = '/profile/achievements';
  static const settings = '/profile/settings';
  static const notifications = '/notifications';
}

/// Re-runs router redirects when startup, profile or access state changes.
class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(bootstrapProvider, (_, _) => notifyListeners());
    ref.listen(profileProvider, (_, _) => notifyListeners());
    ref.listen(entitlementProvider, (_, _) => notifyListeners());
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  String? redirect(BuildContext context, GoRouterState state) {
    final loc = state.matchedLocation;
    final boot = ref.read(bootstrapProvider);
    final profile = ref.read(profileProvider);
    final entitlement = ref.read(entitlementProvider);

    if (!boot.hasValue || !profile.hasValue || !entitlement.hasValue) {
      return loc == Routes.splash ? null : Routes.splash;
    }
    if (profile.value == null) {
      return loc == Routes.onboarding ? null : Routes.onboarding;
    }
    final now = ref.read(clockProvider)();
    final expired =
        entitlement.value!.statusAt(now) == AccessStatus.trialExpired;
    if (expired) return loc == Routes.access ? null : Routes.access;
    if (loc == Routes.splash ||
        loc == Routes.onboarding ||
        loc == Routes.access) {
      return Routes.learn;
    }
    return null;
  }

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: redirect,
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(
        path: Routes.onboarding,
        builder: (_, _) => const OnboardingScreen(),
      ),
      GoRoute(path: Routes.access, builder: (_, _) => const AccessScreen()),
      GoRoute(
        path: Routes.notifications,
        parentNavigatorKey: rootKey,
        builder: (_, _) => const NotificationsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.learn,
                builder: (_, _) => const DashboardScreen(),
                routes: [
                  GoRoute(
                    path: 'subjects',
                    builder: (_, _) => const SubjectsScreen(),
                    routes: [
                      GoRoute(
                        path: ':subjectId',
                        builder: (_, s) => SubjectDetailScreen(
                          subjectId: s.pathParameters['subjectId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'lesson/:lessonId',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) =>
                        LessonScreen(lessonId: s.pathParameters['lessonId']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.practice,
                builder: (_, _) => const PracticeScreen(),
                routes: [
                  GoRoute(
                    path: 'case/:caseId',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) =>
                        CaseIntroScreen(caseId: s.pathParameters['caseId']!),
                    routes: [
                      GoRoute(
                        path: 'encounter',
                        parentNavigatorKey: rootKey,
                        builder: (_, s) => EncounterScreen(
                          caseId: s.pathParameters['caseId']!,
                        ),
                      ),
                      GoRoute(
                        path: 'report/:sessionId',
                        parentNavigatorKey: rootKey,
                        builder: (_, s) => CaseReportScreen(
                          sessionId: s.pathParameters['sessionId']!,
                        ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'review',
                    parentNavigatorKey: rootKey,
                    builder: (_, _) => const ReviewScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.exams,
                builder: (_, _) => const ExamsScreen(),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) => ExamSetupScreen(
                      format: s.uri.queryParameters['format'],
                      domain: s.uri.queryParameters['domain'],
                    ),
                  ),
                  GoRoute(
                    path: 'session/:id',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) =>
                        ExamSessionScreen(sessionId: s.pathParameters['id']!),
                  ),
                  GoRoute(
                    path: 'result/:id',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) =>
                        ExamResultScreen(sessionId: s.pathParameters['id']!),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.research,
                builder: (_, _) => const ResearchScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.profile,
                builder: (_, _) => const ProfileScreen(),
                routes: [
                  GoRoute(
                    path: 'mastery',
                    builder: (_, _) => const MasteryScreen(),
                  ),
                  GoRoute(
                    path: 'achievements',
                    builder: (_, _) => const AchievementsScreen(),
                  ),
                  GoRoute(
                    path: 'settings',
                    builder: (_, _) => const SettingsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
