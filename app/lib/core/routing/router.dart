import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/admin_overview_page.dart';
import '../../features/admin/admin_security_page.dart';
import '../../features/admin/admin_shell.dart';
import '../../features/admin/admin_two_factor_state.dart';
import '../../features/admin/admin_user_page.dart';
import '../../features/admin/admin_user_query.dart';
import '../../features/admin/admin_users_page.dart';
import '../../features/account/coach_profile_page.dart';
import '../../features/auth/confirm_email_change/confirm_email_change_page.dart';
import '../../features/auth/join/join_page.dart';
import '../../features/auth/login/login_page.dart';
import '../../features/auth/password_reset/forgot_password_page.dart';
import '../../features/auth/password_reset/reset_password_page.dart';
import '../../features/auth/register_coach/register_coach_page.dart';
import '../../features/auth/verify_email/verify_email_page.dart';
import '../../features/client/client_shell.dart';
import '../../features/client/home/client_home_page.dart';
import '../../features/client/workouts/client_workouts_page.dart';
import '../../features/client/workouts/client_workout_page.dart';
import '../../features/client_profile/client_own_profile_page.dart';
import '../../features/client_profile/client_profile_page.dart';
import '../../features/coach/clients/clients_page.dart';
import '../../features/coach/clients/client_list_query.dart';
import '../../features/coach/dashboard/coach_dashboard_page.dart';
import '../../features/coach/shell/coach_shell.dart';
import '../../features/coach/workouts/calendar/calendar_dates.dart';
import '../../features/coach/workouts/calendar/calendar_page.dart';
import '../../features/coach/workouts/calendar/calendar_query.dart';
import '../../features/coach/workouts/exercises/exercise_detail_page.dart';
import '../../features/coach/workouts/exercises/exercise_form_page.dart';
import '../../features/coach/workouts/exercises/exercise_list_query.dart';
import '../../features/coach/workouts/exercises/exercises_page.dart';
import '../../features/coach/workouts/library/editor_target.dart';
import '../../features/coach/workouts/library/unsaved_changes.dart';
import '../../features/coach/workouts/library/workout_editor_page.dart';
import '../../features/coach/workouts/library/workout_list_query.dart';
import '../../features/coach/workouts/library/workouts_page.dart';
import '../../features/coach/workouts/plans/plan_list_query.dart';
import '../../features/coach/workouts/plans/plan_page.dart';
import '../../features/coach/workouts/plans/plans_page.dart';
import '../../features/legal/consent_page.dart';
import '../../features/legal/legal_page.dart';
import '../../features/legal/legal_texts.dart';
import '../../features/messages/client_messages_page.dart';
import '../../features/messages/coach_messages_page.dart';
import '../../features/messages/past_conversations_page.dart';
import '../../features/notifications/notifications_page.dart';
import '../../features/nutrition/coach/coach_foods_page.dart';
import '../../features/nutrition/coach/coach_recipes_page.dart';
import '../../features/nutrition/coach/meal_day_editor_page.dart';
import '../../features/nutrition/coach/meal_plan_page.dart';
import '../../features/nutrition/coach/meal_plans_page.dart';
import '../../features/nutrition/coach/recipe_editor_page.dart';
import '../../features/nutrition/meal_plans/meal_plan_list_query.dart';
import '../../features/nutrition/recipes/recipe_list_query.dart';
import '../../features/nutrition/foods/food_list_query.dart';
import '../../features/nutrition/client/client_meals_page.dart';
import '../../features/nutrition/coach/coach_client_meals_page.dart';
import '../../features/nutrition/client/my_foods_page.dart';
import '../../features/progress/progress_page.dart';
import '../../features/tasks/tasks_page.dart';
import '../../features/reviews/weekly_reviews_page.dart';
import '../api/generated/export.dart' hide ClientWorkoutPage, MealPlanPage;
import '../auth/auth_controller.dart';
import '../time.dart';
import 'splash_page.dart';

abstract final class Routes {
  static const root = '/';
  static const loading = '/loading';
  static const login = '/login';
  static const register = '/register';
  static const join = '/join';
  static const verifyEmail = '/verify-email';
  static const confirmEmailChange = '/confirm-email-change';
  static const forgotPassword = '/forgot-password';
  static const resetPassword = '/reset-password';
  static const terms = '/terms';
  static const privacy = '/privacy';
  static const consent = '/consent';
  static const home = '/home';
  static const profile = '/profile';
  static const workouts = '/workouts';
  static const progress = '/progress';
  static const reviews = '/reviews';
  static const tasks = '/tasks';
  static const meals = '/meals';
  static const myFoods = '/meals/foods';
  static String mealsOn(DateTime date) => '$meals?date=${isoDate(date)}';

  /// The client's notifications ([coachNotifications] for a coach).
  static const notifications = '/notifications';
  static const messages = '/messages';
  static const pastConversations = '/messages/past';
  static String message(String conversationId) => '$messages/$conversationId';
  static String workout(String id) => '$workouts/$id';
  static const workoutsHistory = '/workouts?tab=history';
  static const admin = '/admin';
  static const adminCoaches = '/admin/coaches';
  static const adminClients = '/admin/clients';
  static const adminSecurity = '/admin/security';
  static String adminUser(String id) => '/admin/users/$id';
  static const coachDashboard = '/coach/dashboard';
  static const coachProfile = '/coach/profile';
  static const coachClients = '/coach/clients';
  static const coachWorkouts = '/coach/workouts';
  static const coachWorkoutLibrary = '/coach/workouts/library';
  static const coachWorkoutNew = '/coach/workouts/library/new';
  static String coachWorkout(String id) => '$coachWorkoutLibrary/$id';
  static const coachPlans = '/coach/workouts/plans';
  static String coachPlan(String id) => '$coachPlans/$id';
  static String coachPlanWorkout(String planId, String workoutId) =>
      '${coachPlan(planId)}/workouts/$workoutId';
  static const coachCalendar = '/coach/workouts/calendar';

  /// A booked workout; [back] is the calendar view to return to.
  /// [planId] is the client plan it was opened from, if any; [clientId] the
  /// client page (back returns there); [fromDashboard] the dashboard.
  static String coachBooking(
    String id, {
    Uri? back,
    String? planId,
    String? clientId,
    bool fromDashboard = false,
  }) {
    final base = '$coachCalendar/$id';
    final parts = [
      if (back != null && back.query.isNotEmpty) back.query,
      if (planId != null) 'plan=${Uri.encodeQueryComponent(planId)}',
      if (clientId != null) 'clientPage=${Uri.encodeQueryComponent(clientId)}',
      if (fromDashboard) 'from=dashboard',
    ];
    return parts.isEmpty ? base : '$base?${parts.join('&')}';
  }

  static const coachExercises = '/coach/workouts/exercises';
  static const coachExerciseNew = '/coach/workouts/exercises/new';
  static String coachExercise(String id) => '$coachExercises/$id';
  static String coachExerciseEdit(String id) => '$coachExercises/$id/edit';

  static const coachNotifications = '/coach/notifications';
  static const coachMessages = '/coach/messages';

  /// The two-pane view with [conversationId] selected (narrow screens show
  /// its thread).
  static String coachMessagesSelected(String conversationId) => Uri(
    path: coachMessages,
    queryParameters: {'conversation': conversationId},
  ).toString();

  /// A thread on its own (narrow screens).
  static String coachMessage(String conversationId) =>
      '$coachMessages/$conversationId';

  static const coachNutrition = '/coach/nutrition';
  static const coachFoods = '/coach/nutrition/foods';
  static const coachRecipes = '/coach/nutrition/recipes';
  static const coachRecipeNew = '/coach/nutrition/recipes/new';
  static String coachRecipe(String id) => '$coachRecipes/$id';
  static const coachMealPlans = '/coach/nutrition/meal-plans';
  static String coachMealPlan(String id) => '$coachMealPlans/$id';

  /// [dayIndex] is zero-based; the URL shows it one-based.
  static String coachMealPlanDay(String id, int dayIndex) =>
      '${coachMealPlan(id)}/days/${dayIndex + 1}';
  static String coachClient(String id) => '$coachClients/$id';
  static String coachClientProgress(String clientId) =>
      '${coachClient(clientId)}/progress';
  static String coachClientReviews(String clientId) =>
      '${coachClient(clientId)}/reviews';
  static String coachClientTasks(String clientId) =>
      '${coachClient(clientId)}/tasks';
  static String coachClientMeals(String clientId, {DateTime? date}) =>
      date == null
      ? '${coachClient(clientId)}/meals'
      : '${coachClient(clientId)}/meals?date=${isoDate(date)}';

  /// `/login?from=<location>`, the target after sign-in.
  static String loginFrom(String from) =>
      Uri(path: login, queryParameters: {'from': from}).toString();
}

const _signedOutOnly = {Routes.login, Routes.register, Routes.forgotPassword};
const _signedInOnly = {
  Routes.consent,
  Routes.home,
  Routes.profile,
  Routes.workouts,
  Routes.progress,
  Routes.reviews,
  Routes.tasks,
  Routes.meals,
  Routes.myFoods,
  Routes.messages,
  Routes.notifications,
  Routes.coachNotifications,
  Routes.coachDashboard,
  Routes.coachProfile,
  Routes.coachClients,
  Routes.coachWorkouts,
  Routes.coachNutrition,
  Routes.coachFoods,
  Routes.coachRecipes,
  Routes.coachMealPlans,
  Routes.coachMessages,
};
const _known = {
  Routes.terms,
  Routes.privacy,
  Routes.consent,
  Routes.root,
  Routes.loading,
  Routes.login,
  Routes.register,
  Routes.verifyEmail,
  Routes.confirmEmailChange,
  Routes.forgotPassword,
  Routes.resetPassword,
  Routes.home,
  Routes.profile,
  Routes.workouts,
  Routes.progress,
  Routes.reviews,
  Routes.tasks,
  Routes.meals,
  Routes.myFoods,
  Routes.messages,
  Routes.notifications,
  Routes.coachNotifications,
  Routes.coachDashboard,
  Routes.coachProfile,
  Routes.coachClients,
  Routes.coachWorkouts,
  Routes.coachNutrition,
  Routes.coachFoods,
  Routes.coachRecipes,
  Routes.coachMealPlans,
  Routes.coachMessages,
};

/// The admin area: signed-in ADMINs only.
const _adminPages = {
  Routes.admin,
  Routes.adminCoaches,
  Routes.adminClients,
  Routes.adminSecurity,
};
final _adminUserPath = RegExp(r'^/admin/users/[^/]+$');

/// Open to a signed-in user who still has to accept the legal texts.
const _withoutConsent = {
  Routes.terms,
  Routes.privacy,
  Routes.verifyEmail,
  Routes.confirmEmailChange,
  Routes.resetPassword,
};
final _clientWorkoutPath = RegExp(r'^/workouts/[^/]+$');
final _clientMessagesPath = RegExp(r'^/messages/[^/]+$');
final _joinPath = RegExp(r'^/join/[^/]+$');
final _coachClientPath = RegExp(
  r'^/coach/clients/[^/]+(/progress|/meals|/reviews|/tasks)?$',
);
final _workoutPath = RegExp(r'^/coach/workouts/library(/new|/[^/]+)?$');
final _calendarPath = RegExp(r'^/coach/workouts/calendar(/[^/]+)?$');
final _planPath = RegExp(r'^/coach/workouts/plans(/[^/]+(/workouts/[^/]+)?)?$');
final _recipePath = RegExp(r'^/coach/nutrition/recipes(/new|/[^/]+)?$');
final _mealPlanPath = RegExp(
  r'^/coach/nutrition/meal-plans(/[^/]+(/days/[^/]+)?)?$',
);
final _messagesPath = RegExp(r'^/coach/messages/[^/]+$');
final _exercisePath = RegExp(
  r'^/coach/workouts/exercises(/new|/[^/]+(/edit)?)?$',
);

/// [from] when it is an in-app location (a single leading `/`, no scheme,
/// no backslash); otherwise `null`. The only place a `from`/`to` target is
/// validated (no open redirect).
String? safeFrom(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) {
    return null;
  }
  // Browsers treat `\` like `/`, so `/\evil.com` is protocol-relative.
  if (from.contains(r'\')) return null;
  final uri = Uri.tryParse(from);
  if (uri == null || uri.hasScheme || uri.hasAuthority) return null;
  return from;
}

/// The single guard (spec §6). `null` keeps [uri]; go_router re-applies it
/// to every location it returns, so targets pass through the guards too.
@visibleForTesting
String? authRedirect(AuthState auth, Uri uri) {
  final path = uri.path;
  final isClientPage = _coachClientPath.hasMatch(path);
  // The client's own workout or conversation pages.
  final isClientDetail =
      _clientWorkoutPath.hasMatch(path) || _clientMessagesPath.hasMatch(path);
  final isExercisePage =
      _exercisePath.hasMatch(path) ||
      _workoutPath.hasMatch(path) ||
      _calendarPath.hasMatch(path) ||
      _planPath.hasMatch(path) ||
      _messagesPath.hasMatch(path) ||
      _recipePath.hasMatch(path) ||
      _mealPlanPath.hasMatch(path);
  final isAdminPage =
      _adminPages.contains(path) || _adminUserPath.hasMatch(path);
  final known =
      _known.contains(path) ||
      _joinPath.hasMatch(path) ||
      isClientPage ||
      isClientDetail ||
      isExercisePage ||
      isAdminPage;
  if (!known) return Routes.root;

  if (auth is AuthUnknown) {
    if (path == Routes.loading) return null;
    return Uri(
      path: Routes.loading,
      queryParameters: {'to': uri.toString()},
    ).toString();
  }

  final signedIn = auth is SignedIn;
  if (auth is SignedIn) {
    if (path == Routes.consent) {
      if (auth.user.consentRequired) return null;
      return safeFrom(uri.queryParameters['from']) ?? Routes.home;
    }
    if (auth.user.consentRequired &&
        path != Routes.loading &&
        !_withoutConsent.contains(path) &&
        !_joinPath.hasMatch(path)) {
      // Keep only real destinations; the rest would lead back to a start page.
      final keep = path != Routes.root && !_signedOutOnly.contains(path);
      return Uri(
        path: Routes.consent,
        queryParameters: keep ? {'from': uri.toString()} : null,
      ).toString();
    }
  }
  switch (path) {
    case Routes.loading:
      final to = safeFrom(uri.queryParameters['to']);
      if (to == null || Uri.parse(to).path == Routes.loading) {
        return Routes.root;
      }
      return to;
    case Routes.root:
      return signedIn ? Routes.home : Routes.login;
    case Routes.login when signedIn:
      return safeFrom(uri.queryParameters['from']) ?? Routes.home;
  }
  if (signedIn && _signedOutOnly.contains(path)) return Routes.home;
  // Signed-in pages of the coach and client areas (`/home` included).
  final isMemberPage =
      _signedInOnly.contains(path) ||
      isClientPage ||
      isClientDetail ||
      isExercisePage;
  if (!signedIn && (isMemberPage || isAdminPage)) {
    return Routes.loginFrom(uri.toString());
  }
  // Admins only have the admin area; every sign-in goes through `/home`.
  if (auth is SignedIn && auth.user.role == UserResponseRole.admin) {
    return isMemberPage ? Routes.admin : null;
  }
  if (path == Routes.coachWorkouts && signedIn) {
    return Routes.coachWorkoutLibrary;
  }
  if (path == Routes.coachNutrition && signedIn) return Routes.coachFoods;
  if (auth is SignedIn) {
    // Coaches work in the coach area; clients stay out of it.
    final isCoach = auth.user.role == UserResponseRole.coach;
    if (isAdminPage) return isCoach ? Routes.coachDashboard : Routes.home;
    if (isCoach && path == Routes.home) return Routes.coachDashboard;
    if (isCoach && path == Routes.profile) return Routes.coachProfile;
    // One bell link per role.
    if (isCoach && path == Routes.notifications) {
      return Routes.coachNotifications;
    }
    if (!isCoach && path.startsWith('/coach/')) return Routes.home;
    // The client's own workouts: coaches go to their area.
    if (isCoach &&
        (path == Routes.workouts ||
            path == Routes.progress ||
            path == Routes.reviews ||
            path == Routes.tasks ||
            path == Routes.meals ||
            path == Routes.myFoods ||
            path == Routes.messages ||
            isClientDetail)) {
      return Routes.coachDashboard;
    }
  }
  return null;
}

/// Notifies the router whenever the auth state changes.
class _AuthRefresh extends ChangeNotifier {
  void notify() => notifyListeners();
}

/// Created once; auth changes re-run the redirect via `refreshListenable`.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _AuthRefresh();
  ref.listen(authControllerProvider, (_, _) => refresh.notify());

  final router = GoRouter(
    refreshListenable: refresh,
    redirect: (_, state) =>
        authRedirect(ref.read(authControllerProvider), state.uri),
    routes: [
      // Never shown: the guard always sends `/` elsewhere.
      GoRoute(path: Routes.root, builder: (_, _) => const SplashPage()),
      GoRoute(path: Routes.loading, builder: (_, _) => const SplashPage()),
      GoRoute(
        path: Routes.login,
        builder: (_, s) => LoginPage(from: s.uri.queryParameters['from']),
      ),
      GoRoute(
        path: Routes.register,
        builder: (_, _) => const RegisterCoachPage(),
      ),
      GoRoute(
        path: '${Routes.join}/:code',
        builder: (_, s) => JoinPage(code: s.pathParameters['code']!),
      ),
      GoRoute(
        path: Routes.verifyEmail,
        builder: (_, s) =>
            VerifyEmailPage(token: s.uri.queryParameters['token']),
      ),
      GoRoute(
        path: Routes.confirmEmailChange,
        builder: (_, s) =>
            ConfirmEmailChangePage(token: s.uri.queryParameters['token']),
      ),
      GoRoute(
        path: Routes.terms,
        builder: (_, _) => const LegalPage(document: LegalDocument.terms),
      ),
      GoRoute(
        path: Routes.privacy,
        builder: (_, _) => const LegalPage(document: LegalDocument.privacy),
      ),
      GoRoute(path: Routes.consent, builder: (_, _) => const ConsentPage()),
      GoRoute(
        path: Routes.forgotPassword,
        builder: (_, _) => const ForgotPasswordPage(),
      ),
      GoRoute(
        path: Routes.resetPassword,
        builder: (_, s) =>
            ResetPasswordPage(token: s.uri.queryParameters['token']),
      ),
      // The client's pages share one shell. The guard sends coaches and admins
      // away from them; the check covers the moment of signing out.
      ShellRoute(
        builder: (context, s, child) {
          final auth = ref.read(authControllerProvider);
          if (auth is SignedIn && auth.user.role == UserResponseRole.client) {
            return ClientShell(location: s.uri.path, child: child);
          }
          return child;
        },
        routes: [
          GoRoute(
            path: Routes.home,
            builder: (_, _) {
              final auth = ref.read(authControllerProvider);
              final isClient =
                  auth is SignedIn && auth.user.role == UserResponseRole.client;
              return isClient
                  ? const ClientHomePage()
                  : const SizedBox.shrink();
            },
          ),
          GoRoute(
            path: Routes.workouts,
            builder: (_, s) => ClientWorkoutsPage(
              history: s.uri.queryParameters['tab'] == 'history',
            ),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) =>
                    ClientWorkoutPage(id: s.pathParameters['id']!),
              ),
            ],
          ),
          GoRoute(
            path: Routes.meals,
            builder: (_, s) => ClientMealsPage(
              date: parseIsoDate(s.uri.queryParameters['date'] ?? ''),
            ),
            routes: [
              GoRoute(path: 'foods', builder: (_, _) => const MyFoodsPage()),
            ],
          ),
          GoRoute(
            path: Routes.progress,
            builder: (_, _) {
              final auth = ref.read(authControllerProvider);
              return auth is SignedIn
                  ? ProgressPage(clientId: auth.user.id)
                  : const SizedBox.shrink();
            },
          ),
          GoRoute(
            path: Routes.reviews,
            builder: (_, _) {
              final auth = ref.read(authControllerProvider);
              return auth is SignedIn
                  ? WeeklyReviewsPage(clientId: auth.user.id, isCoach: false)
                  : const SizedBox.shrink();
            },
          ),
          GoRoute(
            path: Routes.tasks,
            builder: (_, _) {
              final auth = ref.read(authControllerProvider);
              return auth is SignedIn
                  ? TasksPage(clientId: auth.user.id, isCoach: false)
                  : const SizedBox.shrink();
            },
          ),
          GoRoute(
            path: Routes.messages,
            builder: (_, _) => const ClientMessagesPage(),
            routes: [
              // Before `:conversationId`, which would match it too.
              GoRoute(
                path: 'past',
                builder: (_, _) => const PastConversationsPage(),
              ),
              GoRoute(
                path: ':conversationId',
                builder: (_, s) => ClientMessageThreadPage(
                  conversationId: s.pathParameters['conversationId']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: Routes.notifications,
            builder: (_, _) => const NotificationsPage(),
          ),
          GoRoute(
            path: Routes.profile,
            builder: (_, _) => const ClientOwnProfilePage(),
          ),
        ],
      ),
      ShellRoute(
        builder: (_, s, child) =>
            AdminShell(location: s.uri.path, child: child),
        routes: [
          GoRoute(
            path: Routes.admin,
            builder: (_, _) => const AdminOverviewPage(),
          ),
          GoRoute(
            path: Routes.adminCoaches,
            builder: (_, s) => AdminUsersPage(
              role: AdminUserRole.coach,
              query: AdminUserQuery.fromUri(s.uri),
            ),
          ),
          GoRoute(
            path: Routes.adminClients,
            builder: (_, s) => AdminUsersPage(
              role: AdminUserRole.client,
              query: AdminUserQuery.fromUri(s.uri),
            ),
          ),
          GoRoute(
            path: Routes.adminSecurity,
            // Refused while backup codes would be lost; an ended session
            // always leaves for sign-in.
            onExit: (_, _) =>
                !ref.read(twoFactorHoldProvider).active ||
                ref.read(authControllerProvider) is! SignedIn,
            builder: (_, _) => const AdminSecurityPage(),
          ),
          GoRoute(
            path: '/admin/users/:id',
            builder: (_, s) {
              final id = s.pathParameters['id']!;
              // Keyed: moving to another account must not keep this one's state.
              return AdminAccountPage(key: ValueKey(id), id: id);
            },
          ),
        ],
      ),
      ShellRoute(
        builder: (_, s, child) =>
            CoachShell(location: s.uri.path, child: child),
        routes: [
          GoRoute(
            path: Routes.coachDashboard,
            builder: (_, _) => const CoachDashboardPage(),
          ),
          GoRoute(
            path: Routes.coachClients,
            builder: (_, s) =>
                ClientsPage(query: ClientListQuery.fromUri(s.uri)),
          ),
          GoRoute(
            path: '${Routes.coachClients}/:clientId',
            builder: (_, s) =>
                ClientProfilePage(clientId: s.pathParameters['clientId']!),
            routes: [
              GoRoute(
                path: 'progress',
                builder: (_, s) =>
                    ProgressPage(clientId: s.pathParameters['clientId']!),
              ),
              GoRoute(
                path: 'reviews',
                builder: (_, s) => WeeklyReviewsPage(
                  clientId: s.pathParameters['clientId']!,
                  isCoach: true,
                ),
              ),
              GoRoute(
                path: 'tasks',
                builder: (_, s) => TasksPage(
                  clientId: s.pathParameters['clientId']!,
                  isCoach: true,
                ),
              ),
              GoRoute(
                path: 'meals',
                builder: (_, s) => CoachClientMealsPage(
                  clientId: s.pathParameters['clientId']!,
                  date: parseIsoDate(s.uri.queryParameters['date'] ?? ''),
                ),
              ),
            ],
          ),
          // The guard sends this to the workouts tab; the route only has to exist.
          GoRoute(
            path: Routes.coachWorkouts,
            builder: (_, _) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: Routes.coachWorkoutLibrary,
            builder: (_, s) =>
                WorkoutsPage(query: WorkoutListQuery.fromUri(s.uri)),
            routes: [
              // Declared before `:id` so "new" is not read as an id.
              // Leaving the editor with unsaved changes asks first.
              GoRoute(
                path: 'new',
                onExit: (context, _) => confirmLeave(context),
                builder: (_, _) =>
                    const WorkoutEditorPage(target: LibraryTarget(null)),
              ),
              GoRoute(
                path: ':id',
                onExit: (context, _) => confirmLeave(context),
                builder: (_, s) => WorkoutEditorPage(
                  target: LibraryTarget(s.pathParameters['id']),
                ),
              ),
            ],
          ),
          GoRoute(
            path: Routes.coachPlans,
            builder: (_, s) => PlansPage(query: PlanListQuery.fromUri(s.uri)),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) => PlanPage(id: s.pathParameters['id']!),
                routes: [
                  // A plan's workout copy; leaving with unsaved changes asks.
                  GoRoute(
                    path: 'workouts/:workoutId',
                    onExit: (context, _) => confirmLeave(context),
                    builder: (_, s) => WorkoutEditorPage(
                      target: PlanTarget(
                        s.pathParameters['id']!,
                        s.pathParameters['workoutId']!,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: Routes.coachCalendar,
            builder: (_, s) => CalendarPage(
              query: CalendarQuery.fromUri(
                s.uri,
                dateOnly(ref.read(nowProvider)()),
              ),
            ),
          ),
          GoRoute(
            // A booking in the workout editor; leaving with unsaved changes
            // asks first. The query is the calendar view to return to.
            path: '${Routes.coachCalendar}/:id',
            onExit: (context, _) => confirmLeave(context),
            builder: (_, s) {
              // Opened from a client plan, a client page or the dashboard:
              // back is that.
              final plan = s.uri.queryParameters['plan'];
              final client = s.uri.queryParameters['clientPage'];
              final fromDashboard =
                  s.uri.queryParameters['from'] == 'dashboard';
              return WorkoutEditorPage(
                target: BookingTarget(
                  s.pathParameters['id']!,
                  plan != null
                      ? Uri.parse(Routes.coachPlan(plan))
                      : client != null
                      ? Uri.parse(Routes.coachClient(client))
                      : fromDashboard
                      ? Uri.parse(Routes.coachDashboard)
                      : CalendarQuery.fromUri(
                          s.uri,
                          dateOnly(ref.read(nowProvider)()),
                        ).toUri(),
                ),
              );
            },
          ),
          GoRoute(
            path: Routes.coachProfile,
            builder: (_, _) => const CoachProfilePage(),
          ),
          GoRoute(
            path: Routes.coachNotifications,
            builder: (_, _) => const NotificationsPage(),
          ),
          GoRoute(
            path: Routes.coachMessages,
            builder: (_, s) => CoachMessagesPage(
              conversationId: s.uri.queryParameters['conversation'],
            ),
          ),
          // A sibling, not a child: the list page is not kept underneath.
          GoRoute(
            path: '${Routes.coachMessages}/:conversationId',
            builder: (_, s) => CoachMessagesPage(
              conversationId: s.pathParameters['conversationId'],
            ),
          ),
          // The guard sends this to the foods tab; the route only has to exist.
          GoRoute(
            path: Routes.coachNutrition,
            builder: (_, _) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: Routes.coachFoods,
            builder: (_, s) =>
                CoachFoodsPage(query: FoodListQuery.fromUri(s.uri)),
          ),
          GoRoute(
            path: Routes.coachRecipes,
            builder: (_, s) =>
                CoachRecipesPage(query: RecipeListQuery.fromUri(s.uri)),
            routes: [
              // Declared before `:id` so "new" is not read as an id.
              // Leaving the editor with unsaved changes asks first.
              GoRoute(
                path: 'new',
                onExit: (context, _) => confirmLeave(context),
                builder: (_, _) => const RecipeEditorPage(),
              ),
              GoRoute(
                path: ':id',
                onExit: (context, _) => confirmLeave(context),
                builder: (_, s) => RecipeEditorPage(id: s.pathParameters['id']),
              ),
            ],
          ),
          GoRoute(
            path: Routes.coachMealPlans,
            builder: (_, s) =>
                MealPlansPage(query: MealPlanListQuery.fromUri(s.uri)),
            routes: [
              GoRoute(
                path: ':id',
                builder: (_, s) => MealPlanPage(id: s.pathParameters['id']!),
                routes: [
                  // The URL day is one-based; the page works zero-based.
                  GoRoute(
                    path: 'days/:day',
                    onExit: (context, _) => confirmLeave(context),
                    redirect: (_, s) {
                      final day = int.tryParse(s.pathParameters['day'] ?? '');
                      return day == null || day < 1
                          ? Routes.coachMealPlan(s.pathParameters['id']!)
                          : null;
                    },
                    builder: (_, s) => MealDayEditorPage(
                      id: s.pathParameters['id']!,
                      dayIndex: int.parse(s.pathParameters['day']!) - 1,
                    ),
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: Routes.coachExercises,
            builder: (_, s) =>
                ExercisesPage(query: ExerciseListQuery.fromUri(s.uri)),
            routes: [
              // Declared before `:id` so "new" is not read as an id.
              GoRoute(path: 'new', builder: (_, _) => const ExerciseFormPage()),
              GoRoute(
                path: ':id',
                builder: (_, s) =>
                    ExerciseDetailPage(id: s.pathParameters['id']!),
                routes: [
                  GoRoute(
                    path: 'edit',
                    builder: (_, s) =>
                        ExerciseFormPage(id: s.pathParameters['id']),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});
