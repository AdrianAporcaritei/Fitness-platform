// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, unused_import, invalid_annotation_target, unnecessary_import

import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/add_client_request.dart';
import '../models/add_plan_workout_request.dart';
import '../models/admin_overview.dart';
import '../models/admin_user.dart';
import '../models/admin_user_page.dart';
import '../models/admin_user_role.dart';
import '../models/admin_user_status.dart';
import '../models/assign_meal_plan_request.dart';
import '../models/assign_workout_plan_request.dart';
import '../models/backup_code_list.dart';
import '../models/book_workout_request.dart';
import '../models/calendar_entry.dart';
import '../models/change_email_request.dart';
import '../models/change_health_note_active_request.dart';
import '../models/change_password_request.dart';
import '../models/change_plan_start_request.dart';
import '../models/change_relationship_request.dart';
import '../models/client_list_page.dart';
import '../models/client_list_status.dart';
import '../models/client_meal_day.dart';
import '../models/client_meal_plan.dart';
import '../models/client_meal_request.dart';
import '../models/client_overview.dart';
import '../models/client_profile.dart';
import '../models/client_summary.dart';
import '../models/client_today_response.dart';
import '../models/client_workout_page.dart';
import '../models/client_workout_response.dart';
import '../models/client_workout_set_response.dart';
import '../models/close_goal_request.dart';
import '../models/coach_client_response.dart';
import '../models/coach_dashboard.dart';
import '../models/coach_link_request.dart';
import '../models/coach_link_response.dart';
import '../models/coach_profile_response.dart';
import '../models/coach_signup_setting.dart';
import '../models/confirm_email_change_request.dart';
import '../models/conversation.dart';
import '../models/create_weekly_review_request.dart';
import '../models/delete_account_request.dart';
import '../models/diary_day.dart';
import '../models/diary_entry_patch_request.dart';
import '../models/diary_entry_request.dart';
import '../models/diary_notes_request.dart';
import '../models/diary_range.dart';
import '../models/equipment.dart';
import '../models/exercise.dart';
import '../models/exercise_list_page.dart';
import '../models/exercise_list_scope.dart';
import '../models/exercise_request.dart';
import '../models/finish_workout_request.dart';
import '../models/food.dart';
import '../models/food_list_scope.dart';
import '../models/food_page.dart';
import '../models/food_request.dart';
import '../models/goal.dart';
import '../models/health_note.dart';
import '../models/invitation_link_response.dart';
import '../models/invite_preview_response.dart';
import '../models/legal_consent.dart';
import '../models/log_set_request.dart';
import '../models/login_request.dart';
import '../models/logout_request.dart';
import '../models/meal_day_range.dart';
import '../models/meal_eaten_request.dart';
import '../models/meal_item_ingredient_add.dart';
import '../models/meal_item_ingredient_patch.dart';
import '../models/meal_item_patch.dart';
import '../models/meal_item_request.dart';
import '../models/meal_plan.dart';
import '../models/meal_plan_create_request.dart';
import '../models/meal_plan_day_request.dart';
import '../models/meal_plan_details_request.dart';
import '../models/meal_plan_page.dart';
import '../models/measurement.dart';
import '../models/measurement_list.dart';
import '../models/measurement_request.dart';
import '../models/message.dart';
import '../models/message_page.dart';
import '../models/move_plan_workout_request.dart';
import '../models/muscle_group.dart';
import '../models/my_coach_response.dart';
import '../models/notification_page.dart';
import '../models/nutrition_calculation.dart';
import '../models/nutrition_calculation_request.dart';
import '../models/nutrition_day_review.dart';
import '../models/nutrition_day_reviews.dart';
import '../models/nutrition_target.dart';
import '../models/nutrition_target_request.dart';
import '../models/password_reset_confirm_request.dart';
import '../models/password_reset_request.dart';
import '../models/plan_workout.dart';
import '../models/rate_workout_request.dart';
import '../models/recipe.dart';
import '../models/recipe_page.dart';
import '../models/recipe_request.dart';
import '../models/refresh_request.dart';
import '../models/register_client_request.dart';
import '../models/register_coach_request.dart';
import '../models/save_client_profile_request.dart';
import '../models/save_goal_request.dart';
import '../models/save_health_note_request.dart';
import '../models/scheduled_workout.dart';
import '../models/scheduled_workout_request.dart';
import '../models/send_message_request.dart';
import '../models/set_nutrition_day_review_request.dart';
import '../models/skip_workout_request.dart';
import '../models/task.dart';
import '../models/task_page.dart';
import '../models/task_request.dart';
import '../models/token_response.dart';
import '../models/two_factor_action_request.dart';
import '../models/two_factor_confirm_request.dart';
import '../models/two_factor_setup.dart';
import '../models/two_factor_setup_request.dart';
import '../models/two_factor_status.dart';
import '../models/unread_message_count.dart';
import '../models/unread_notification_count.dart';
import '../models/update_coach_profile_request.dart';
import '../models/update_me_request.dart';
import '../models/update_weekly_review_request.dart';
import '../models/user_response.dart';
import '../models/verify_email_request.dart';
import '../models/weekly_review.dart';
import '../models/weekly_review_page.dart';
import '../models/workout.dart';
import '../models/workout_list_page.dart';
import '../models/workout_plan.dart';
import '../models/workout_plan_kind.dart';
import '../models/workout_plan_page.dart';
import '../models/workout_plan_request.dart';
import '../models/workout_request.dart';

part 'openapi_client.g.dart';

@RestApi()
abstract class OpenapiClient {
  factory OpenapiClient(Dio dio, {String? baseUrl}) = _OpenapiClient;

  /// The authenticated user.
  @GET('/me')
  Future<UserResponse> getMe();

  /// Partially update the authenticated user.
  ///
  /// Every field is optional; an absent or null field is left unchanged. An empty object changes nothing.
  @PATCH('/me')
  Future<UserResponse> updateMe({
    @Body() required UpdateMeRequest body,
  });

  /// Delete the authenticated client's account.
  ///
  /// Permanently deletes the client's account and all their data (domain model §8.2). The access token stops working at once.
  @DELETE('/me')
  Future<void> deleteMe({
    @Body() required DeleteAccountRequest body,
  });

  /// Change the password of the authenticated user.
  ///
  /// Revokes every session except the one identified by refreshToken. If refreshToken is not one of the caller's tokens, all sessions are revoked. A pending email change is cancelled.
  @POST('/me/password')
  Future<void> changePassword({
    @Body() required ChangePasswordRequest body,
  });

  /// Ask to change the email of the authenticated coach or client.
  ///
  /// Sends a single-use link, valid for 1 hour, to the new address and a notice to the current one. The current email stays in use until the link is opened. A new request replaces the previous one. The new email is trimmed and lower-cased. Limited to 3 confirmation emails per account per hour, resends included. Works without the current legal consent.
  @POST('/me/email-change')
  Future<void> requestEmailChange({
    @Body() required ChangeEmailRequest body,
  });

  /// Cancel the pending email change.
  ///
  /// The link stops working. Works without the current legal consent.
  @DELETE('/me/email-change')
  Future<void> cancelEmailChange();

  /// Send a new confirmation link to the pending address.
  ///
  /// The earlier link stops working. Shares the limit of 3 confirmation emails per account per hour with the requests. Works without the current legal consent.
  @POST('/me/email-change/resend')
  Future<void> resendEmailChange();

  /// Accept the current terms and, for a client, the processing of health data.
  ///
  /// For accounts whose `consentRequired` is true (created before consents existed, or the legal texts changed). Until then every endpoint except `/me`, `/me/password`, `/me/consents`, `/auth/**` and `/invites/**` answers 403 `CONSENT_REQUIRED` to a COACH or CLIENT, and the socket refuses the connection. Repeating it changes nothing.
  @POST('/me/consents')
  Future<UserResponse> acceptConsents({
    @Body() required LegalConsent body,
  });

  /// Sign up as a coach. Creates a PENDING account, sends a verification email and returns a session.
  @POST('/auth/register/coach')
  Future<TokenResponse> registerCoach({
    @Body() required RegisterCoachRequest body,
  });

  /// Sign up as a client with a coach invite code.
  ///
  /// One transaction: the invite is locked, a PENDING CLIENT account is created, an ACTIVE coach relationship is created and the invite is marked USED. Any failure leaves the invite PENDING and creates no account.
  @POST('/auth/register/client')
  Future<TokenResponse> registerClient({
    @Body() required RegisterClientRequest body,
  });

  /// Link the authenticated client, who has no current coach, to a coach with an invite code.
  ///
  /// CLIENT only. A PENDING client is allowed. Rate limited per IP (20 per 15 minutes).
  @POST('/me/coach-link')
  Future<CoachLinkResponse> linkCoach({
    @Body() required CoachLinkRequest body,
  });

  /// Sign in with email and password.
  ///
  /// While two-factor login is on for the account, a correct password also needs `code`. Without it the answer is 403 TWO_FACTOR_REQUIRED and no session is created; send the same request again with the code.
  @POST('/auth/login')
  Future<TokenResponse> login({
    @Body() required LoginRequest body,
  });

  /// Exchange a refresh token for a new session (rotation with reuse detection).
  @POST('/auth/refresh')
  Future<TokenResponse> refresh({
    @Body() required RefreshRequest body,
  });

  /// Revoke the session (token family) of the given refresh token.
  @POST('/auth/logout')
  Future<void> logout({
    @Body() required LogoutRequest body,
  });

  /// Revoke every session of the authenticated user.
  @POST('/auth/logout-all')
  Future<void> logoutAll();

  /// Verify an email address with the token from the verification email.
  ///
  /// Sets email_verified_at. PENDING becomes ACTIVE; SUSPENDED stays SUSPENDED. The token is single use.
  @POST('/auth/verify-email')
  Future<void> verifyEmail({
    @Body() required VerifyEmailRequest body,
  });

  /// Send a new verification email to the authenticated user.
  ///
  /// Invalidates earlier verification tokens. A no-op (still 204) unless the user is PENDING. Limited to 3 per user per hour.
  @POST('/auth/verify-email/resend')
  Future<void> resendVerificationEmail();

  /// Change the email with the token sent to the new address.
  ///
  /// Single-use token valid for 1 hour. The new email replaces the old one and counts as verified (PENDING becomes ACTIVE), earlier password reset and verification links stop working, and all refresh tokens are revoked.
  @POST('/auth/confirm-email-change')
  Future<void> confirmEmailChange({
    @Body() required ConfirmEmailChangeRequest body,
  });

  /// Request a password reset email.
  ///
  /// Always 202 with no body, whether or not the email belongs to an account (suspended accounts get no email). Limited to 3 per email and 10 per IP per hour.
  @POST('/auth/password-reset/request')
  Future<void> requestPasswordReset({
    @Body() required PasswordResetRequest body,
  });

  /// Set a new password with the token from the reset email.
  ///
  /// Single-use token valid for 1 hour. Revokes all refresh tokens, cancels a pending email change, verifies a PENDING user (ACTIVE) and returns a new session. While two-factor login is on for the account, `code` is needed too; without a valid one nothing is changed and the token stays usable.
  @POST('/auth/password-reset/confirm')
  Future<TokenResponse> confirmPasswordReset({
    @Body() required PasswordResetConfirmRequest body,
  });

  /// Public lookup of an invite code (used by the join page).
  ///
  /// The code is accepted loosely: case-insensitive, dashes and spaces ignored, O read as 0 and I/L as 1. Rate limited per IP (20 per 15 minutes). An invalid code is an error, so a 200 always has valid=true.
  @GET('/invites/{code}')
  Future<InvitePreviewResponse> previewInvite({
    @Path('code') required String code,
  });

  /// The authenticated client's current coach (ACTIVE or PAUSED).
  ///
  /// CLIENT only.
  @GET('/me/coach')
  Future<MyCoachResponse> getMyCoach();

  /// End the current relationship with the coach.
  ///
  /// CLIENT only. Works for ACTIVE or PAUSED; sets ended_at.
  @DELETE('/me/coach')
  Future<void> leaveCoach();

  /// The coach's clients and pending invitations, paginated, ordered by name.
  ///
  /// One row per invited client (pending invitation, including expired ones) and per linked client. Without `status`, INVITED, ACTIVE and PAUSED rows are returned. ENDED rows are returned only with `status=ENDED`: one row per former client (most recent relationship), never for a client who is currently linked to this coach. Invitation codes and links are never returned.
  ///
  /// [q] - Case-insensitive substring of the name or email.
  ///
  /// [page] - Zero-based page index.
  @GET('/coach/clients')
  Future<ClientListPage> listClients({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
    @Query('q') String? q,
    @Query('status') ClientListStatus? status,
  });

  /// Add a client by creating a single-use invitation (valid 7 days) with the client's name and email.
  ///
  /// No email is sent; the coach shares the returned link. The code and link are returned only in this response; only the code's hash is stored.
  @POST('/coach/clients')
  Future<InvitationLinkResponse> addClient({
    @Body() required AddClientRequest body,
  });

  /// The exercise library - global exercises plus the coach's own, paginated, ordered by name.
  ///
  /// Never includes other coaches' exercises or the coach's own deleted exercises. Available to coaches whose email is not yet verified.
  ///
  /// [q] - Case-insensitive substring of the name.
  ///
  /// [muscle] - Matches the primary or any secondary muscle group.
  ///
  /// [page] - Zero-based page index.
  @GET('/coach/exercises')
  Future<ExerciseListPage> listExercises({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
    @Query('q') String? q,
    @Query('muscle') MuscleGroup? muscle,
    @Query('equipment') Equipment? equipment,
    @Query('scope') ExerciseListScope? scope,
  });

  /// Create one of the coach's own exercises.
  @POST('/coach/exercises')
  Future<Exercise> createExercise({
    @Body() required ExerciseRequest body,
  });

  /// A global exercise or one of the coach's own, including the coach's own deleted ones.
  @GET('/coach/exercises/{id}')
  Future<Exercise> getExercise({
    @Path('id') required String id,
  });

  /// Replace all fields of one of the coach's own exercises.
  @PUT('/coach/exercises/{id}')
  Future<Exercise> updateExercise({
    @Path('id') required String id,
    @Body() required ExerciseRequest body,
  });

  /// Soft-delete one of the coach's own exercises.
  ///
  /// The exercise disappears from the library but stays readable by id, so workouts that use it keep working.
  @DELETE('/coach/exercises/{id}')
  Future<void> deleteExercise({
    @Path('id') required String id,
  });

  /// Copy a global exercise or one of the coach's own into a new own exercise.
  ///
  /// The copy is named "<name> (copy)", cut so the whole name is at most 120 characters.
  @POST('/coach/exercises/{id}/duplicate')
  Future<Exercise> duplicateExercise({
    @Path('id') required String id,
  });

  /// The coach's workout library, paginated, ordered by name.
  ///
  /// Never includes other coaches' workouts. Available to coaches whose email is not yet verified. Never includes plan copies or bookings.
  ///
  /// [q] - Case-insensitive substring of the name.
  ///
  /// [page] - Zero-based page index.
  @GET('/coach/workouts')
  Future<WorkoutListPage> listWorkouts({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
    @Query('q') String? q,
  });

  /// Create a workout in the coach's library.
  @POST('/coach/workouts')
  Future<Workout> createWorkout({
    @Body() required WorkoutRequest body,
  });

  /// One of the coach's workouts.
  ///
  /// Plan copies and bookings are not library workouts, so they answer 404.
  @GET('/coach/workouts/{id}')
  Future<Workout> getWorkout({
    @Path('id') required String id,
  });

  /// Replace the whole workout (name, description, exercises and sets).
  ///
  /// Plan copies and bookings are not library workouts, so they answer 404.
  @PUT('/coach/workouts/{id}')
  Future<Workout> updateWorkout({
    @Path('id') required String id,
    @Body() required WorkoutRequest body,
  });

  /// Permanently delete one of the coach's workouts.
  ///
  /// Plan copies and bookings are not library workouts, so they answer 404.
  @DELETE('/coach/workouts/{id}')
  Future<void> deleteWorkout({
    @Path('id') required String id,
  });

  /// Copy one of the coach's workouts.
  ///
  /// The copy is named "<name> (copy)", cut so the whole name is at most 120 characters. Copies name, description, exercises and sets, with new ids and timestamps. Plan copies and bookings are not library workouts, so they answer 404.
  @POST('/coach/workouts/{id}/duplicate')
  Future<Workout> duplicateWorkout({
    @Path('id') required String id,
  });

  /// The coach's workout plans, paginated.
  ///
  /// With kind TEMPLATE (default) the coach's templates ordered by updatedAt descending, then id. With kind CLIENT the coach's client plans ordered by startDate descending, then name, then id; client plans of clients the coach can no longer read (ENDED relationship) are not listed. Never includes other coaches' plans. Available to coaches whose email is not yet verified.
  ///
  /// [q] - Case-insensitive substring of the name.
  ///
  /// [kind] - Which plans to list. Default TEMPLATE.
  ///
  /// [clientId] - Only this client's plans. Used only with kind CLIENT (ignored for TEMPLATE).
  ///
  /// [page] - Zero-based page index.
  @GET('/coach/workout-plans')
  Future<WorkoutPlanPage> listWorkoutPlans({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
    @Query('q') String? q,
    @Query('kind') WorkoutPlanKind? kind,
    @Query('clientId') String? clientId,
  });

  /// Create an empty one-week plan.
  @POST('/coach/workout-plans')
  Future<WorkoutPlan> createWorkoutPlan({
    @Body() required WorkoutPlanRequest body,
  });

  /// One of the coach's plans with its workouts.
  @GET('/coach/workout-plans/{id}')
  Future<WorkoutPlan> getWorkoutPlan({
    @Path('id') required String id,
  });

  /// Rename the plan or change its description.
  @PUT('/coach/workout-plans/{id}')
  Future<WorkoutPlan> updateWorkoutPlan({
    @Path('id') required String id,
    @Body() required WorkoutPlanRequest body,
  });

  /// Permanently delete a plan and its workouts.
  @DELETE('/coach/workout-plans/{id}')
  Future<void> deleteWorkoutPlan({
    @Path('id') required String id,
  });

  /// Copy one of the coach's plans.
  ///
  /// The copy is named "<name> (copy)", cut so the whole name is at most 120 characters. Copies the description, weeks, workouts, exercises and sets, with new ids and timestamps.
  @POST('/coach/workout-plans/{id}/duplicate')
  Future<WorkoutPlan> duplicateWorkoutPlan({
    @Path('id') required String id,
  });

  /// Assign a template to a client as a dated copy.
  ///
  /// Deep-copies the template (name, description, weeks, workouts, exercises, sets) into a new client plan with status ACTIVE and sourceTemplateId set. Each copied workout is PLANNED with scheduledDate = startDate + dayIndex. The template is unchanged. The client must have an ACTIVE relationship with the coach.
  @POST('/coach/workout-plans/{id}/assign')
  Future<WorkoutPlan> assignWorkoutPlan({
    @Path('id') required String id,
    @Body() required AssignWorkoutPlanRequest body,
  });

  /// End a client plan.
  ///
  /// Deletes the PLANNED workouts dated today or later (today in the client's time zone), keeps earlier and non-PLANNED workouts, and sets status ENDED. weeks and endDate are unchanged. Available only on client plans; a template answers 404.
  @POST('/coach/workout-plans/{id}/end')
  Future<WorkoutPlan> endWorkoutPlan({
    @Path('id') required String id,
  });

  /// Move a client plan to a new start date.
  ///
  /// Sets startDate and re-dates every workout to startDate + dayIndex. Allowed only while every workout is PLANNED. Available only on client plans; a template answers 404.
  @POST('/coach/workout-plans/{id}/start')
  Future<WorkoutPlan> changeWorkoutPlanStart({
    @Path('id') required String id,
    @Body() required ChangePlanStartRequest body,
  });

  /// Add a copy of a library workout to a day of the plan.
  ///
  /// Deep-copies the library workout (name, description, exercises, sets) into the plan. Editing the copy never changes the library workout. dayIndex = (week - 1) * 7 + weekday, where weekday 0 is Monday.
  @POST('/coach/workout-plans/{id}/workouts')
  Future<WorkoutPlan> addPlanWorkout({
    @Path('id') required String id,
    @Body() required AddPlanWorkoutRequest body,
  });

  /// One workout of the plan, with exercises and sets.
  @GET('/coach/workout-plans/{id}/workouts/{workoutId}')
  Future<PlanWorkout> getPlanWorkout({
    @Path('id') required String id,
    @Path('workoutId') required String workoutId,
  });

  /// Replace the whole plan workout (name, description, exercises and sets).
  @PUT('/coach/workout-plans/{id}/workouts/{workoutId}')
  Future<PlanWorkout> updatePlanWorkout({
    @Path('id') required String id,
    @Path('workoutId') required String workoutId,
    @Body() required WorkoutRequest body,
  });

  /// Remove a workout from the plan.
  @DELETE('/coach/workout-plans/{id}/workouts/{workoutId}')
  Future<WorkoutPlan> removePlanWorkout({
    @Path('id') required String id,
    @Path('workoutId') required String workoutId,
  });

  /// Move a workout to another day of the plan.
  @POST('/coach/workout-plans/{id}/workouts/{workoutId}/move')
  Future<WorkoutPlan> movePlanWorkout({
    @Path('id') required String id,
    @Path('workoutId') required String workoutId,
    @Body() required MovePlanWorkoutRequest body,
  });

  /// Append an empty week to the plan.
  @POST('/coach/workout-plans/{id}/weeks')
  Future<WorkoutPlan> addPlanWeek({
    @Path('id') required String id,
  });

  /// Append a copy of a week, with its workouts, to the end of the plan.
  ///
  /// [week] - One-based week number.
  @POST('/coach/workout-plans/{id}/weeks/{week}/duplicate')
  Future<WorkoutPlan> duplicatePlanWeek({
    @Path('id') required String id,
    @Path('week') required int week,
  });

  /// Delete a week and its workouts; later weeks shift down.
  ///
  /// [week] - One-based week number.
  @DELETE('/coach/workout-plans/{id}/weeks/{week}')
  Future<WorkoutPlan> deletePlanWeek({
    @Path('id') required String id,
    @Path('week') required int week,
  });

  /// The coach's home across all their clients (who needs attention, totals, today's workouts).
  ///
  /// Read-only aggregate of the calling coach's own clients (ACTIVE or PAUSED) and PENDING invitations; ENDED clients appear nowhere. PAUSED clients count only in `clients.paused`. Every date is the client's own today (client time zone, UTC when unknown or invalid) and the week is Monday to Sunday of that day. Only workouts the coach created for the client count. `attention` lists the ACTIVE clients with at least one reason, then the expired invitations. Reasons: MISSED_WORKOUTS (a PLANNED workout in the last 14 days), NO_FOOD_LOGGED (a target is in force and no food logged on the last 3 days), OFF_TARGET (over the last 7 days before today, at least 3 days with food and a target, fewer than half within 10 percent of the target), NOTHING_SCHEDULED (no PLANNED workout in the next 7 days, today included) and INVITATION_EXPIRED. Clients are sorted by number of reasons (more first), then oldest `since`, then name; invitations by expiry, oldest first. `today` holds the coach's workouts dated on each ACTIVE client's today, by start time (untimed last), then client name. Available to coaches whose email is not yet verified.
  @GET('/coach/dashboard')
  Future<CoachDashboard> getCoachDashboard();

  /// Scheduled workouts of the coach's clients in a date range.
  ///
  /// Both ends are inclusive and the range is at most 42 days (from to to, counting both days). Includes clients with an ACTIVE or PAUSED relationship; ended relationships are excluded. Ordered by date, then untimed entries first, then startTime, then client last name, first name, workout name and id. Available to coaches whose email is not yet verified.
  ///
  /// [from] - First day, inclusive, as yyyy-MM-dd.
  ///
  /// [to] - Last day, inclusive, as yyyy-MM-dd. At most 42 days after from.
  ///
  /// [clientId] - Only this client's entries. A client who is not one of the coach's current clients yields an empty list.
  @GET('/coach/calendar')
  Future<List<CalendarEntry>> listCalendar({
    @Query('from') required String from,
    @Query('to') required String to,
    @Query('clientId') String? clientId,
  });

  /// Book a library workout for a client on a date.
  ///
  /// Deep-copies the library workout (name, description, exercises, sets) into a new PLANNED workout of the client. Editing the copy never changes the library workout. The client must have an ACTIVE relationship with the coach; a PAUSED client is read-only. Optionally sets startTime and durationMinutes (both or neither; the booking must end by 24:00, ending exactly at 24:00 is allowed). The workout must be a library workout, so a plan copy or another booking answers 404 WORKOUT_NOT_FOUND.
  @POST('/coach/scheduled-workouts')
  Future<ScheduledWorkout> bookWorkout({
    @Body() required BookWorkoutRequest body,
  });

  /// One scheduled workout of the coach's clients.
  @GET('/coach/scheduled-workouts/{id}')
  Future<ScheduledWorkout> getScheduledWorkout({
    @Path('id') required String id,
  });

  /// Replace the whole scheduled workout (date, name, description, exercises and sets).
  ///
  /// Only the client's copy changes, never the library workout. Only a PLANNED workout can be modified (otherwise 409 WORKOUT_NOT_PLANNED). startTime and durationMinutes are replaced too (both or neither), the booking must end by 24:00 (ending exactly at 24:00 is allowed), and omitting both makes the workout untimed. Validation errors are VALIDATION_FAILED with REQUIRED (missing partner field), startTime INVALID (bad format), durationMinutes OUT_OF_RANGE (outside 5-600 or ends after 24:00).
  @PUT('/coach/scheduled-workouts/{id}')
  Future<ScheduledWorkout> updateScheduledWorkout({
    @Path('id') required String id,
    @Body() required ScheduledWorkoutRequest body,
  });

  /// Permanently delete a scheduled workout.
  ///
  /// Only a PLANNED workout can be deleted (otherwise 409 WORKOUT_NOT_PLANNED). Deleting a plan workout removes it from its client plan.
  @DELETE('/coach/scheduled-workouts/{id}')
  Future<void> deleteScheduledWorkout({
    @Path('id') required String id,
  });

  /// The client's workouts for today, missed ones and the one in progress.
  ///
  /// Today is the client's own date (their time zone). inProgress is the client's in-progress workout with their current coach. today lists the workouts dated today except the one in progress, which appears only as inProgress; missed lists PLANNED workouts dated in the 14 days before today. While the client has a current coach (ACTIVE or PAUSED), today and missed hold only that coach's workouts (an earlier coach's work is frozen; it still shows in upcoming and history); with no current coach they hold all of the client's workouts, read-only. canAct is true while the relationship with the coach is ACTIVE.
  @GET('/me/workouts/today')
  Future<ClientTodayResponse> getClientToday();

  /// Upcoming workouts of the client.
  ///
  /// PLANNED workouts dated after today (today's are in /me/workouts/today), soonest first, by date then start time (no time last). Only the current coach's workouts; with no current coach, all of them.
  @GET('/me/workouts/upcoming')
  Future<ClientWorkoutPage> listClientUpcoming({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
  });

  /// History of the client's workouts.
  ///
  /// COMPLETED and SKIPPED workouts, newest first (completion or skip time, then date). Only the current coach's workouts; with no current coach, all of them.
  @GET('/me/workouts/history')
  Future<ClientWorkoutPage> listClientHistory({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
  });

  /// One workout of the client, with exercises, sets and the last-time values.
  ///
  /// canAct is false when the relationship with the coach is not ACTIVE. Each exercise carries lastTime, the sets of the client's previous completed workout with that exercise, when there is one.
  @GET('/me/workouts/{id}')
  Future<ClientWorkoutResponse> getClientWorkout({
    @Path('id') required String id,
  });

  /// Start a workout.
  ///
  /// PLANNED to IN_PROGRESS. Returns the current content; use its set ids for logging, not those of an earlier preview.
  @POST('/me/workouts/{id}/start')
  Future<ClientWorkoutResponse> startClientWorkout({
    @Path('id') required String id,
  });

  /// Cancel a started workout.
  ///
  /// IN_PROGRESS back to PLANNED. Only allowed while no set is logged.
  @POST('/me/workouts/{id}/cancel')
  Future<ClientWorkoutResponse> cancelClientWorkout({
    @Path('id') required String id,
  });

  /// Skip a workout.
  ///
  /// PLANNED to SKIPPED, with an optional reason (at most 2000 characters, stored in the client notes).
  @POST('/me/workouts/{id}/skip')
  Future<ClientWorkoutResponse> skipClientWorkout({
    @Path('id') required String id,
    @Body() SkipWorkoutRequest? body,
  });

  /// Finish a workout.
  ///
  /// IN_PROGRESS to COMPLETED. At least one set must be logged. Optionally records perceived exertion (1-10), a rating (1-5) and a comment (at most 2000 characters). The workout can never be modified afterwards.
  @POST('/me/workouts/{id}/finish')
  Future<ClientWorkoutResponse> finishClientWorkout({
    @Path('id') required String id,
    @Body() FinishWorkoutRequest? body,
  });

  /// Rate a completed workout.
  ///
  /// Only the client rates, once per workout, 1 to 5 stars.
  @POST('/me/workouts/{id}/feedback')
  Future<ClientWorkoutResponse> rateClientWorkout({
    @Path('id') required String id,
    @Body() required RateWorkoutRequest body,
  });

  /// Log or untick one set.
  ///
  /// Only while the workout is IN_PROGRESS. done = true requires actualReps (0-100); actualWeightKg is 0-1000 and actualRpe 1-10 in steps of 0.5. done = false clears the logged values. Ticking an already ticked set keeps its completion time.
  @PUT('/me/workouts/{id}/sets/{setId}')
  Future<ClientWorkoutSetResponse> logClientWorkoutSet({
    @Path('id') required String id,
    @Path('setId') required String setId,
    @Body() required LogSetRequest body,
  });

  /// Pause, resume or end the relationship with a client.
  ///
  /// ENDED sets ended_at and is final.
  @PATCH('/coach/clients/{clientId}/relationship')
  Future<CoachClientResponse> changeRelationship({
    @Path('clientId') required String clientId,
    @Body() required ChangeRelationshipRequest body,
  });

  /// The coach's public profile.
  @GET('/coach/profile')
  Future<CoachProfileResponse> getCoachProfile();

  /// Update the coach profile.
  ///
  /// Absent or null fields are left unchanged.
  @PATCH('/coach/profile')
  Future<CoachProfileResponse> updateCoachProfile({
    @Body() required UpdateCoachProfileRequest body,
  });

  /// Replace the code of a pending (possibly expired) invitation and extend it by 7 days.
  ///
  /// The old link stops working. The new code and link are returned only in this response.
  @POST('/coach/invites/{id}/regenerate')
  Future<InvitationLinkResponse> regenerateInvitation({
    @Path('id') required String id,
  });

  /// Cancel a pending (possibly expired) invitation.
  @DELETE('/coach/invites/{id}')
  Future<void> cancelInvitation({
    @Path('id') required String id,
  });

  /// Name and access flags of a client.
  ///
  /// Callable by the client themselves or a coach with an ACTIVE or PAUSED relationship. `relationshipStatus` is null for the client. `canWrite` is false for a PAUSED coach.
  @GET('/clients/{clientId}')
  Future<ClientSummary> getClientSummary({
    @Path('clientId') required String clientId,
  });

  /// The client's profile.
  @GET('/clients/{clientId}/profile')
  Future<ClientProfile> getClientProfile({
    @Path('clientId') required String clientId,
  });

  /// Create or fully replace the client's profile.
  ///
  /// Callable by the client or a coach with an ACTIVE relationship. `bmrFormula`: a coach may set any value; omitted keeps the current one (MIFFLIN_ST_JEOR on create). A client may omit it or resend the current value.
  @PUT('/clients/{clientId}/profile')
  Future<ClientProfile> saveClientProfile({
    @Path('clientId') required String clientId,
    @Body() required SaveClientProfileRequest body,
  });

  /// The client's health notes.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship. Active notes first, then inactive; each group by `updatedAt`, newest first. Notes written by a previous coach stay visible to the current one. `canEdit` and `canChangeStatus` are false for a PAUSED coach.
  @GET('/clients/{clientId}/health-notes')
  Future<List<HealthNote>> listHealthNotes({
    @Path('clientId') required String clientId,
  });

  /// Add a health note.
  ///
  /// Callable by the client or a coach with an ACTIVE relationship. The caller becomes the author; the note starts active.
  @POST('/clients/{clientId}/health-notes')
  Future<HealthNote> createHealthNote({
    @Path('clientId') required String clientId,
    @Body() required SaveHealthNoteRequest body,
  });

  /// Replace a health note (author only).
  ///
  /// Full replacement of `type`, `description` and `sinceDate`; a null or omitted `sinceDate` clears it. Only the author may edit; `active` is unchanged.
  @PUT('/clients/{clientId}/health-notes/{id}')
  Future<HealthNote> updateHealthNote({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required SaveHealthNoteRequest body,
  });

  /// Mark a health note active or inactive.
  ///
  /// Either the client or a coach with an ACTIVE relationship, regardless of who wrote the note.
  @PATCH('/clients/{clientId}/health-notes/{id}')
  Future<HealthNote> changeHealthNoteActive({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required ChangeHealthNoteActiveRequest body,
  });

  /// The client's goals.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship. ACTIVE goals first (newest `createdAt` first), then closed goals (newest `closedAt` first). Goals set by a previous coach stay visible to the current one. `canEdit` and `canChangeStatus` are false for a closed goal and for a PAUSED coach.
  @GET('/clients/{clientId}/goals')
  Future<List<Goal>> listGoals({
    @Path('clientId') required String clientId,
  });

  /// Add a goal.
  ///
  /// Callable by the client or a coach with an ACTIVE relationship. The caller becomes the author; the goal starts ACTIVE.
  @POST('/clients/{clientId}/goals')
  Future<Goal> createGoal({
    @Path('clientId') required String clientId,
    @Body() required SaveGoalRequest body,
  });

  /// Replace a goal (author only).
  ///
  /// Full replacement of the create fields; omitted or null optional fields are cleared. Only the author may edit, and only while the goal is ACTIVE.
  @PUT('/clients/{clientId}/goals/{id}')
  Future<Goal> updateGoal({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required SaveGoalRequest body,
  });

  /// Mark a goal achieved or abandoned.
  ///
  /// Either the client or a coach with an ACTIVE relationship, regardless of who set the goal. Closing is final. `status: ACTIVE` is rejected with INVALID_STATUS_TRANSITION.
  @PATCH('/clients/{clientId}/goals/{id}')
  Future<Goal> closeGoal({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required CloseGoalRequest body,
  });

  /// The client's body measurements.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship. Newest first (`measuredOn` desc, then `createdAt` desc). Entries recorded by a previous coach stay visible to the current one.
  ///
  /// [from] - Only entries with `measuredOn` on or after this date, as yyyy-MM-dd.
  @GET('/clients/{clientId}/measurements')
  Future<MeasurementList> listMeasurements({
    @Path('clientId') required String clientId,
    @Query('from') String? from,
  });

  /// Add a measurement.
  ///
  /// Callable by the client (always, for their own record) or a coach with an ACTIVE relationship. The caller becomes the author (`recordedBy`). At least one of the seven values must be set.
  @POST('/clients/{clientId}/measurements')
  Future<Measurement> createMeasurement({
    @Path('clientId') required String clientId,
    @Body() required MeasurementRequest body,
  });

  /// Replace a measurement (author only).
  ///
  /// Full replacement of the request fields; omitted or null values are cleared. Order of checks: write access, existence, author.
  @PUT('/clients/{clientId}/measurements/{id}')
  Future<Measurement> updateMeasurement({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required MeasurementRequest body,
  });

  /// Delete a measurement (author only).
  @DELETE('/clients/{clientId}/measurements/{id}')
  Future<void> deleteMeasurement({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// The client's weekly reviews from their coaches.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship (ClientAccessPolicy read access; ADMIN and everyone else get 404). The client sees all their own reviews from every coach, also while PAUSED, after ENDED and without a coach; a coach sees the full history, including earlier coaches' reviews (read-only). Sorted by `weekStart` descending, then `createdAt` descending. `currentWeekStart` is the Monday of the client's current week in their time zone; `firstWeekStart` is the Monday of the week the current relationship started (null without a current relationship). The app uses both for the week picker.
  ///
  /// [page] - Zero-based page index.
  @GET('/clients/{clientId}/weekly-reviews')
  Future<WeeklyReviewPage> listWeeklyReviews({
    @Path('clientId') required String clientId,
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
  });

  /// Write the review for a week.
  ///
  /// Callable only by a coach with an ACTIVE relationship (ClientAccessPolicy write access plus the COACH role; the client, a PAUSED or ENDED coach and ADMIN get 404 CLIENT_NOT_FOUND). The caller becomes the author. Checks in order: `weekStart` is a Monday (WEEK_NOT_MONDAY), is not after the client's current week (WEEK_IN_FUTURE), and the week overlaps the current relationship, i.e. is not before `firstWeekStart` (WEEK_BEFORE_RELATIONSHIP). One review per client, coach and week: a second one is 409 WEEKLY_REVIEW_EXISTS and the problem carries `existingId`. Not audited.
  @POST('/clients/{clientId}/weekly-reviews')
  Future<WeeklyReview> createWeeklyReview({
    @Path('clientId') required String clientId,
    @Body() required CreateWeeklyReviewRequest body,
  });

  /// Change a review's rating and message (author only).
  ///
  /// Callable only by the review's author while their relationship with the client is ACTIVE. The week cannot be changed. Every access failure is 404: no write access or not a coach (CLIENT_NOT_FOUND), or a review that is missing, belongs to another client or was written by another coach (WEEKLY_REVIEW_NOT_FOUND).
  @PUT('/clients/{clientId}/weekly-reviews/{id}')
  Future<WeeklyReview> updateWeeklyReview({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required UpdateWeeklyReviewRequest body,
  });

  /// Delete a review (author only).
  ///
  /// Same access rules as updating; every failure is 404.
  @DELETE('/clients/{clientId}/weekly-reviews/{id}')
  Future<void> deleteWeeklyReview({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// The coaches' nutrition feedback for one day.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship (ClientAccessPolicy read access; ADMIN and everyone else get 404). The client sees all their own feedback from every coach, also while PAUSED, after ENDED and without a coach; a coach also sees earlier coaches' feedback (read-only). `items` holds every coach's feedback for `date`, oldest `createdAt` first. `canWrite` is true only for a COACH with write access (ACTIVE) when the day is not in the future and not before the current relationship started.
  ///
  /// [date] - The day in the client's calendar, as yyyy-MM-dd.
  @GET('/clients/{clientId}/nutrition-day-reviews')
  Future<NutritionDayReviews> listNutritionDayReviews({
    @Path('clientId') required String clientId,
    @Query('date') required String date,
  });

  /// Give or replace the caller's nutrition feedback for a day.
  ///
  /// Callable only by a coach with an ACTIVE relationship (ClientAccessPolicy write access plus the COACH role; the client, a PAUSED or ENDED coach and ADMIN get 404 CLIENT_NOT_FOUND). Creates the caller's feedback for the day or replaces it (upsert, always 200; there is no 409). Checks in order: the day is not after the client's today (DAY_IN_FUTURE) and not before the date the current relationship started in the client's time zone (DAY_BEFORE_RELATIONSHIP). Whether the client logged anything that day does not matter. Not audited.
  ///
  /// [date] - The day in the client's calendar, as yyyy-MM-dd.
  @PUT('/clients/{clientId}/nutrition-day-reviews/{date}')
  Future<NutritionDayReview> setNutritionDayReview({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
    @Body() required SetNutritionDayReviewRequest body,
  });

  /// Delete the caller's nutrition feedback for a day.
  ///
  /// Same access rules as setting it; every failure is 404.
  ///
  /// [date] - The day in the client's calendar, as yyyy-MM-dd.
  @DELETE('/clients/{clientId}/nutrition-day-reviews/{date}')
  Future<void> deleteNutritionDayReview({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
  });

  /// Calculate a nutrition target without saving it.
  ///
  /// Callable by a coach with an ACTIVE relationship. Calculates kcal and macros from the client's profile (BMR formula chosen per client), latest weight and, for KATCH_MCARDLE and CUNNINGHAM, latest body fat, all on or before the client's today. Absent parameters default to the goal-based adjustment (newest ACTIVE goal: WEIGHT_LOSS -20, MUSCLE_GAIN +10, otherwise 0), 1.8 g/kg protein and 0.8 g/kg fat. The response returns the values used. Nothing is saved.
  @POST('/clients/{clientId}/nutrition-targets/preview')
  Future<NutritionCalculation> previewNutritionTarget({
    @Path('clientId') required String clientId,
    @Body() required NutritionCalculationRequest body,
  });

  /// Set the client's nutrition target.
  ///
  /// Callable by a coach with an ACTIVE relationship. The new target takes effect on the client's today and the caller becomes its author (`setBy`). A current target from an earlier day is closed the day before; a current target that already started today is replaced. Targets starting on or after the client's today (possible after a timezone change) are replaced, and the newest earlier target is closed the day before. With `calculation` the server recalculates (same errors as the preview) and stores the calculation; `origin` is CALCULATED when kcal, protein, carbs and fat equal the calculated values, otherwise MANUAL_OVERRIDE. Without `calculation` the target is a MANUAL_OVERRIDE. Hand-typed numbers need not satisfy 4P + 4C + 9F = kcal.
  @POST('/clients/{clientId}/nutrition-targets')
  Future<NutritionTarget> createNutritionTarget({
    @Path('clientId') required String clientId,
    @Body() required NutritionTargetRequest body,
  });

  /// The client's nutrition targets.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship. All of the client's targets, whoever set them, newest `validFrom` first.
  @GET('/clients/{clientId}/nutrition-targets')
  Future<List<NutritionTarget>> listNutritionTargets({
    @Path('clientId') required String clientId,
  });

  /// The foods the caller can see, paginated.
  ///
  /// A CLIENT sees their own foods plus the foods of their current coach (relationship ACTIVE or PAUSED). A COACH sees their own foods, and with clientId also that client's foods. Deleted foods are never listed. scope MINE returns only the caller's own foods. Library foods (built-in) are included in scope ALL; scope LIBRARY returns only them. The name and portionName of library foods are in the request's language (Accept-Language, else the user's saved locale). q matches the English or the Romanian name. Order: name (case-insensitive) then id when q is set; without q, non-library foods newest createdAt first, then library foods by name.
  ///
  /// [q] - Case-insensitive substring of the English or the Romanian name; Romanian diacritics are optional.
  ///
  /// [clientId] - A coach also sees this client's foods (ACTIVE or PAUSED relationship).
  ///
  /// [page] - Zero-based page index.
  @GET('/foods')
  Future<FoodPage> listFoods({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
    @Query('q') String? q,
    @Query('clientId') String? clientId,
    @Query('scope') FoodListScope? scope,
  });

  /// Create one of the caller's own foods.
  @POST('/foods')
  Future<Food> createFood({
    @Body() required FoodRequest body,
  });

  /// Replace one of the caller's own foods.
  @PUT('/foods/{id}')
  Future<Food> updateFood({
    @Path('id') required String id,
    @Body() required FoodRequest body,
  });

  /// Delete one of the caller's own foods.
  ///
  /// A coach's food is soft-deleted; a client's food is permanently deleted.
  @DELETE('/foods/{id}')
  Future<void> deleteFood({
    @Path('id') required String id,
  });

  /// Copy a built-in food into the caller's own foods.
  ///
  /// The copy keeps the name and portion name in the request's language (Accept-Language, else the user's saved locale) and is returned with owner OWN.
  @POST('/foods/{id}/copy')
  Future<Food> copyFood({
    @Path('id') required String id,
  });

  /// The recipes the caller can see, paginated.
  ///
  /// A COACH sees their own non-deleted recipes. A CLIENT sees the non-deleted SHARED_WITH_CLIENTS recipes of their current coach (relationship ACTIVE or PAUSED). Deleted recipes are never listed. q matches the title. Order: title (case-insensitive) then id when q is set; without q, newest updatedAt first.
  ///
  /// [q] - Case-insensitive substring of the title; Romanian diacritics are optional.
  ///
  /// [page] - Zero-based page index.
  @GET('/recipes')
  Future<RecipePage> listRecipes({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
    @Query('q') String? q,
  });

  /// Create one of the coach's own recipes.
  ///
  /// Coach only. The recipe's language is taken from the request's language and never changes. Each ingredient gives exactly one of quantityG or portionCount. The allowed foods are the coach's own non-deleted foods and the library foods. The per-serving totals are computed by the server.
  @POST('/recipes')
  Future<Recipe> createRecipe({
    @Body() required RecipeRequest body,
  });

  /// One recipe with its ingredients.
  ///
  /// A COACH reads their own non-deleted recipes; a CLIENT reads the non-deleted SHARED_WITH_CLIENTS recipes of their current coach. Ingredient food names are in the request's language.
  @GET('/recipes/{id}')
  Future<Recipe> getRecipe({
    @Path('id') required String id,
  });

  /// Replace one of the coach's own recipes.
  ///
  /// Coach only. Full replacement, including the ingredients. Foods already used by this recipe stay allowed even if they were deleted since.
  @PUT('/recipes/{id}')
  Future<Recipe> updateRecipe({
    @Path('id') required String id,
    @Body() required RecipeRequest body,
  });

  /// Delete one of the coach's own recipes.
  ///
  /// Coach only. The recipe is soft-deleted.
  @DELETE('/recipes/{id}')
  Future<void> deleteRecipe({
    @Path('id') required String id,
  });

  /// The coach's own meal-plan templates, paginated.
  ///
  /// Coach only. Lists the caller's own templates. q matches the name. Order: name (case-insensitive) then id when q is set; without q, newest updatedAt first.
  ///
  /// [q] - Case-insensitive substring of the name; Romanian diacritics are optional.
  ///
  /// [page] - Zero-based page index.
  @GET('/meal-plans')
  Future<MealPlanPage> listMealPlans({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
    @Query('q') String? q,
  });

  /// Create a meal-plan template.
  ///
  /// Coach only. Creates a template with cycleDays empty days (default 7).
  @POST('/meal-plans')
  Future<MealPlan> createMealPlan({
    @Body() required MealPlanCreateRequest body,
  });

  /// One meal-plan template with all its days.
  ///
  /// Coach only. Reads one of the caller's own templates. Food names and portion names are in the request's language; recipe titles are returned as written.
  @GET('/meal-plans/{id}')
  Future<MealPlan> getMealPlan({
    @Path('id') required String id,
  });

  /// Change a template's name and description.
  ///
  /// Coach only. Replaces name and description. The days and cycleDays are not touched.
  @PUT('/meal-plans/{id}')
  Future<MealPlan> updateMealPlan({
    @Path('id') required String id,
    @Body() required MealPlanDetailsRequest body,
  });

  /// Delete a template.
  ///
  /// Coach only. Hard delete of the template with its days, meals and items. Copies already made for clients keep their content.
  @DELETE('/meal-plans/{id}')
  Future<void> deleteMealPlan({
    @Path('id') required String id,
  });

  /// Duplicate a template.
  ///
  /// Coach only. Creates a copy named "<name> (copy)" (cut so the name is at most 120 characters) with the description and every day, meal, item and ingredient with its stored values.
  @POST('/meal-plans/{id}/duplicate')
  Future<MealPlan> duplicateMealPlan({
    @Path('id') required String id,
  });

  /// Append an empty day.
  ///
  /// Coach only. Appends one empty day and increases cycleDays by one.
  @POST('/meal-plans/{id}/days')
  Future<MealPlan> addMealPlanDay({
    @Path('id') required String id,
  });

  /// Append a copy of a day.
  ///
  /// Coach only. Appends a deep copy of the day (notes, meals, items, ingredients, with the stored values) and increases cycleDays by one.
  ///
  /// [dayIndex] - Zero-based day index, 0 to cycleDays - 1.
  @POST('/meal-plans/{id}/days/{dayIndex}/duplicate')
  Future<MealPlan> duplicateMealPlanDay({
    @Path('id') required String id,
    @Path('dayIndex') required int dayIndex,
  });

  /// Replace the content of one day.
  ///
  /// Coach only. Full replacement of the day's notes, meals and items. Every item gets a fresh snapshot of the current food or recipe, so editing a food or recipe later does not change a saved day until the day is saved again. FOOD items give foodId plus exactly one of quantityG or portionCount; RECIPE items give recipeId plus servings. Fields of the other kind must be null (NOT_ALLOWED). The allowed foods are the coach's own non-deleted foods, the library foods, and any food already used in this day. The allowed recipes are the coach's own non-deleted recipes and any recipe already used in this day.
  ///
  /// [dayIndex] - Zero-based day index, 0 to cycleDays - 1.
  @PUT('/meal-plans/{id}/days/{dayIndex}')
  Future<MealPlan> saveMealPlanDay({
    @Path('id') required String id,
    @Path('dayIndex') required int dayIndex,
    @Body() required MealPlanDayRequest body,
  });

  /// Delete a day.
  ///
  /// Coach only. Deletes the day, shifts the later days down by one and decreases cycleDays by one.
  ///
  /// [dayIndex] - Zero-based day index, 0 to cycleDays - 1.
  @DELETE('/meal-plans/{id}/days/{dayIndex}')
  Future<MealPlan> deleteMealPlanDay({
    @Path('id') required String id,
    @Path('dayIndex') required int dayIndex,
  });

  /// Assign a template to a client.
  ///
  /// Coach only, ACTIVE relationship. Deep-copies the template into a dated client plan that starts on `startDate` and runs `lengthDays` days (1-90); the template's cycle repeats over those days (day d copies template day d mod cycleDays). Every item and ingredient keeps its stored values and remembers them as the original planned amounts. `startDate` cannot be before the client's today (the client's timezone). The range cannot overlap any other plan of the client (ACTIVE or ENDED, from any coach); ranges that only touch are allowed. Later edits to the template do not reach the copy.
  @POST('/meal-plans/{id}/assign')
  Future<ClientMealPlan> assignMealPlan({
    @Path('id') required String id,
    @Body() required AssignMealPlanRequest body,
  });

  /// The client's meal plans.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship. A coach sees only the plans they assigned (a previous coach's plans are hidden); the client sees all their plans. Newest `startDate` first, no paging.
  @GET('/clients/{clientId}/meal-plans')
  Future<List<ClientMealPlan>> listClientMealPlans({
    @Path('clientId') required String clientId,
  });

  /// Daily totals over a date range.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship. With neither `from` nor `to` the range is Monday to Sunday of the client's today. Only one of them is a 400 (REQUIRED on the missing one). The range is at most 62 days inclusive. `days` holds only the dates that have a plan day visible to the caller (same visibility as the plan list), ascending, with the totals of the items that are not removed.
  ///
  /// [from] - First date of the range, as yyyy-MM-dd. Send together with `to`.
  ///
  /// [to] - Last date of the range (inclusive), as yyyy-MM-dd. Send together with `from`.
  @GET('/clients/{clientId}/meal-days')
  Future<MealDayRange> listClientMealDays({
    @Path('clientId') required String clientId,
    @Query('from') String? from,
    @Query('to') String? to,
  });

  /// One day of the client's meal plan.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship. Returns the day with its meals, items and ingredients.
  ///
  /// [date] - The day, as yyyy-MM-dd.
  @GET('/clients/{clientId}/meal-days/{date}')
  Future<ClientMealDay> getClientMealDay({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
  });

  /// End a client plan.
  ///
  /// Coach only, ACTIVE relationship. Ends a plan that has started: the days after the client's today are deleted, `lengthDays` becomes today - startDate + 1, the status becomes ENDED and `endedAt` is set.
  @POST('/clients/{clientId}/meal-plans/{id}/end')
  Future<ClientMealPlan> endClientMealPlan({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// Delete a client plan that has not started.
  ///
  /// Coach only, ACTIVE relationship. Only while `startDate` is after the client's today; a plan that has started must be ended instead. Deletes the plan and all its days.
  @DELETE('/clients/{clientId}/meal-plans/{id}')
  Future<void> deleteClientMealPlan({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// Change one value of a meal item.
  ///
  /// Send exactly one of quantityG, portionCount, servings or removed (ONE_FIELD otherwise). A FOOD item takes quantityG or portionCount, a RECIPE item takes servings; other fields give NOT_ALLOWED. A recipe servings change rescales the non-removed ingredients. `removed` is for the client on planned items only; a coach never sends it. A coach's change on a planned item also replaces the original values. Write access is checked first: a PAUSED or ENDED coach, or a client or coach not linked to the client, gets CLIENT_NOT_FOUND. The target must belong to a plan of this client (and, for a coach, to a plan they assigned). A client needs an ACTIVE relationship with the plan's coach (RELATIONSHIP_NOT_ACTIVE). Edit window: the client may edit dates from yesterday on, the coach from today on (DAY_LOCKED). Returns the updated day.
  @PATCH('/clients/{clientId}/meal-items/{id}')
  Future<ClientMealDay> patchClientMealItem({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required MealItemPatch body,
  });

  /// Delete a meal item.
  ///
  /// A coach deletes any item. A client deletes only items they added; a planned item must be removed instead (MEAL_ITEM_PLANNED). Write access is checked first: a PAUSED or ENDED coach, or a client or coach not linked to the client, gets CLIENT_NOT_FOUND. The target must belong to a plan of this client (and, for a coach, to a plan they assigned). A client needs an ACTIVE relationship with the plan's coach (RELATIONSHIP_NOT_ACTIVE). Edit window: the client may edit dates from yesterday on, the coach from today on (DAY_LOCKED). Returns the updated day.
  @DELETE('/clients/{clientId}/meal-items/{id}')
  Future<ClientMealDay> deleteClientMealItem({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// Add an item to a meal.
  ///
  /// Adds a FOOD or RECIPE item as the last item of the meal. A client's item is marked addedByClient; a coach's item becomes part of the plan. The food or recipe must be allowed (FOOD_NOT_ALLOWED, RECIPE_NOT_ALLOWED); a meal holds at most 30 items (TOO_MANY on `items`). Write access is checked first: a PAUSED or ENDED coach, or a client or coach not linked to the client, gets CLIENT_NOT_FOUND. The target must belong to a plan of this client (and, for a coach, to a plan they assigned). A client needs an ACTIVE relationship with the plan's coach (RELATIONSHIP_NOT_ACTIVE). Edit window: the client may edit dates from yesterday on, the coach from today on (DAY_LOCKED). Returns the updated day.
  @POST('/clients/{clientId}/meals/{mealId}/items')
  Future<ClientMealDay> addClientMealItem({
    @Path('clientId') required String clientId,
    @Path('mealId') required String mealId,
    @Body() required MealItemRequest body,
  });

  /// Change one value of a recipe ingredient.
  ///
  /// Send exactly one of quantityG, portionCount or removed (ONE_FIELD otherwise). Recomputes the item's values from its non-removed ingredients. `removed` is for the client on planned ingredients only; a coach never sends it. Write access is checked first: a PAUSED or ENDED coach, or a client or coach not linked to the client, gets CLIENT_NOT_FOUND. The target must belong to a plan of this client (and, for a coach, to a plan they assigned). A client needs an ACTIVE relationship with the plan's coach (RELATIONSHIP_NOT_ACTIVE). Edit window: the client may edit dates from yesterday on, the coach from today on (DAY_LOCKED). Returns the updated day.
  @PATCH('/clients/{clientId}/meal-item-ingredients/{id}')
  Future<ClientMealDay> patchClientMealItemIngredient({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required MealItemIngredientPatch body,
  });

  /// Delete a recipe ingredient.
  ///
  /// A coach deletes any ingredient. A client deletes only ingredients they added; a planned one must be removed instead (MEAL_ITEM_PLANNED). Write access is checked first: a PAUSED or ENDED coach, or a client or coach not linked to the client, gets CLIENT_NOT_FOUND. The target must belong to a plan of this client (and, for a coach, to a plan they assigned). A client needs an ACTIVE relationship with the plan's coach (RELATIONSHIP_NOT_ACTIVE). Edit window: the client may edit dates from yesterday on, the coach from today on (DAY_LOCKED). Returns the updated day.
  @DELETE('/clients/{clientId}/meal-item-ingredients/{id}')
  Future<ClientMealDay> deleteClientMealItemIngredient({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// Add an ingredient to a recipe item.
  ///
  /// Adds a food to a RECIPE item and recomputes the item's values. A recipe item holds at most 50 ingredients (TOO_MANY on `ingredients`). Write access is checked first: a PAUSED or ENDED coach, or a client or coach not linked to the client, gets CLIENT_NOT_FOUND. The target must belong to a plan of this client (and, for a coach, to a plan they assigned). A client needs an ACTIVE relationship with the plan's coach (RELATIONSHIP_NOT_ACTIVE). Edit window: the client may edit dates from yesterday on, the coach from today on (DAY_LOCKED). Returns the updated day.
  @POST('/clients/{clientId}/meal-items/{id}/ingredients')
  Future<ClientMealDay> addClientMealItemIngredient({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required MealItemIngredientAdd body,
  });

  /// Add a meal to a day.
  ///
  /// Coach only. Adds an empty meal as the last meal of the day (at most 8 meals, TOO_MANY on `meals`). A coach's write access and the day's edit window (today or later) are required. Returns the updated day.
  ///
  /// [date] - The day, as yyyy-MM-dd.
  @POST('/clients/{clientId}/meal-days/{date}/meals')
  Future<ClientMealDay> addClientMeal({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
    @Body() required ClientMealRequest body,
  });

  /// One day of the food diary.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship; any date. Combines the plan day (if any), the ticked meals, the extras, the notes and the totals eaten and planned.
  ///
  /// [date] - The day, as yyyy-MM-dd.
  @GET('/clients/{clientId}/diary/{date}')
  Future<DiaryDay> getDiaryDay({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
  });

  /// Daily eaten totals over a date range.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship. With neither `from` nor `to` the range is Monday to Sunday of the client's today. Only one of them is a 400 (REQUIRED on the missing one). The range is at most 62 days inclusive. `days` holds only the dates that have a diary row or a ticked meal, ascending.
  ///
  /// [from] - First date of the range, as yyyy-MM-dd. Send together with `to`.
  ///
  /// [to] - Last date of the range (inclusive), as yyyy-MM-dd. Send together with `from`.
  @GET('/clients/{clientId}/diary')
  Future<DiaryRange> listDiaryDays({
    @Path('clientId') required String clientId,
    @Query('from') String? from,
    @Query('to') String? to,
  });

  /// One day and its week at a glance (nutrition, workouts, weight).
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship. Everything uses the client's today and week (Monday to Sunday). `date` defaults to the client's today and cannot be after it. The workouts are the ones the viewer sees elsewhere: the client sees the current coach's workouts (all of them without a coach), a coach only the workouts they created for the client. Read-only; `canAct` tells the app whether to offer the client's workout actions.
  ///
  /// [date] - The chosen day, as yyyy-MM-dd. Defaults to the client's today.
  @GET('/clients/{clientId}/overview')
  Future<ClientOverview> getClientOverview({
    @Path('clientId') required String clientId,
    @Query('date') String? date,
  });

  /// Log an extra food or recipe.
  ///
  /// Client only. Needs `today - 7 <= date <= today` (DAY_NOT_LOGGABLE otherwise). Returns the whole day. The entry stores a snapshot of the nutrients and the name in the client's language. At most 60 extras per day. Exactly one of `foodId`/`recipeId`; for a food exactly one of `quantityG`/`portionCount`; for a recipe `servings`.
  ///
  /// [date] - The day, as yyyy-MM-dd.
  @POST('/clients/{clientId}/diary/{date}/entries')
  Future<DiaryDay> addDiaryEntry({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
    @Body() required DiaryEntryRequest body,
  });

  /// Change an extra.
  ///
  /// Client only. Needs `today - 7 <= date <= today` (DAY_NOT_LOGGABLE otherwise). Returns the whole day. Any of `mealType`, `quantityG`, `portionCount`, `servings` (at least one). An amount change recalculates the snapshot from the current source; moving to another meal type always works and appends at the end of that type.
  ///
  /// [date] - The day, as yyyy-MM-dd.
  @PATCH('/clients/{clientId}/diary/{date}/entries/{entryId}')
  Future<DiaryDay> patchDiaryEntry({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
    @Path('entryId') required String entryId,
    @Body() required DiaryEntryPatchRequest body,
  });

  /// Delete an extra.
  ///
  /// Client only. Needs `today - 7 <= date <= today` (DAY_NOT_LOGGABLE otherwise). Returns the whole day.
  ///
  /// [date] - The day, as yyyy-MM-dd.
  @DELETE('/clients/{clientId}/diary/{date}/entries/{entryId}')
  Future<DiaryDay> deleteDiaryEntry({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
    @Path('entryId') required String entryId,
  });

  /// Save the day's notes.
  ///
  /// Client only. Needs `today - 7 <= date <= today` (DAY_NOT_LOGGABLE otherwise). Returns the whole day. Notes are trimmed; blank or null clears them.
  ///
  /// [date] - The day, as yyyy-MM-dd.
  @PUT('/clients/{clientId}/diary/{date}/notes')
  Future<DiaryDay> saveDiaryNotes({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
    @Body() required DiaryNotesRequest body,
  });

  /// Tick or untick a meal as eaten.
  ///
  /// Client only. Sets `eatenAt` to now (UTC) or clears it, on a meal of the client's plan copy on that date. Needs the client's current relationship to be ACTIVE with the plan's coach. The 6b edit window does not apply. Ticking an already ticked meal keeps its time. Returns the whole diary day.
  ///
  /// [date] - The day, as yyyy-MM-dd.
  @PUT('/clients/{clientId}/meal-days/{date}/meals/{mealId}/eaten')
  Future<DiaryDay> setMealEaten({
    @Path('clientId') required String clientId,
    @Path('date') required String date,
    @Path('mealId') required String mealId,
    @Body() required MealEatenRequest body,
  });

  /// Change a meal.
  ///
  /// Coach only. Replaces the meal's type, name and time; its items are untouched. Returns the updated day.
  @PATCH('/clients/{clientId}/meals/{id}')
  Future<ClientMealDay> updateClientMeal({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required ClientMealRequest body,
  });

  /// Delete a meal.
  ///
  /// Coach only. Deletes the meal with its items. Returns the updated day.
  @DELETE('/clients/{clientId}/meals/{id}')
  Future<ClientMealDay> deleteClientMeal({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// The caller's conversations.
  ///
  /// One conversation per `coach_client` relationship of the caller (the conversation id is the `coach_client` id): relationships in ACTIVE or PAUSED, plus ENDED ones that have at least one message. PENDING invitations are not conversations. Callable by COACH and CLIENT; ADMIN gets 403. Coach order: not ended before ended; within each, latest message first, then conversations without messages by the other person's name, then id. Client order: the current relationship first, then past ones by latest message. STOMP events on `/user/queue/chat` mirror changes to these conversations.
  @GET('/conversations')
  Future<List<Conversation>> listConversations();

  /// Total unread messages across the caller's conversations.
  ///
  /// Counts messages from the other person with no `readAt`, in every relationship the caller belongs to (any status). Callable by COACH and CLIENT; ADMIN gets 403. Used for the menu badge.
  @GET('/conversations/unread-count')
  Future<UnreadMessageCount> getUnreadMessageCount();

  /// A page of messages in a conversation, newest first.
  ///
  /// Callable by the coach or the client of the relationship, in every status including ENDED (a deliberate exception to "ENDED gives no access", for this conversation only). Everyone else, ADMIN included, gets 404 CONVERSATION_NOT_FOUND. Ordered by `(sentAt, id)` descending. `before` is the id of a message in this conversation; the page holds the messages strictly older than it in the same order. "Load older" passes the oldest loaded message id. A `before` id that is not in this conversation is 404 MESSAGE_NOT_FOUND.
  ///
  /// [before] - Id of a message in this conversation; returns only older messages.
  @GET('/conversations/{conversationId}/messages')
  Future<MessagePage> listMessages({
    @Path('conversationId') required String conversationId,
    @Query('size') int? size = 50,
    @Query('before') String? before,
  });

  /// Send a message.
  ///
  /// Callable by the coach or the client of the relationship while it is ACTIVE or PAUSED (the chat stays open while paused). In an ENDED conversation the person can still read it, so sending is 409 CONVERSATION_ENDED rather than 404. Everyone else, ADMIN included, gets 404 CONVERSATION_NOT_FOUND. The body is trimmed, then must be 1 to 2000 Unicode code points (blank is `REQUIRED`, longer is `TOO_LONG`, on field `body`). Limited to 30 messages per minute per user. Messages cannot be edited or deleted. After the commit, a STOMP `MESSAGE` event is pushed to both people on `/user/queue/chat`.
  @POST('/conversations/{conversationId}/messages')
  Future<Message> sendMessage({
    @Path('conversationId') required String conversationId,
    @Body() required SendMessageRequest body,
  });

  /// Mark the other person's messages as read.
  ///
  /// Sets `readAt` on every unread message from the other person, also in an ENDED conversation. Callable by the coach or the client of the relationship; everyone else, ADMIN included, gets 404 CONVERSATION_NOT_FOUND. Idempotent. When at least one message changed, a STOMP `READ` event is pushed to the other person on `/user/queue/chat`.
  @POST('/conversations/{conversationId}/read')
  Future<void> markConversationRead({
    @Path('conversationId') required String conversationId,
  });

  /// A page of the caller's notifications, newest first.
  ///
  /// Callable by COACH and CLIENT; ADMIN gets 403. `available` is false when the target was deleted or the caller no longer has access to it.
  ///
  /// [page] - Zero-based page index.
  @GET('/notifications')
  Future<NotificationPage> listNotifications({
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
  });

  /// The number of the caller's unread notifications.
  ///
  /// Callable by COACH and CLIENT; ADMIN gets 403. Used for the bell badge.
  @GET('/notifications/unread-count')
  Future<UnreadNotificationCount> getUnreadNotificationCount();

  /// Mark one notification read.
  ///
  /// Idempotent: an already read notification keeps its `readAt`. Callable by COACH and CLIENT; ADMIN gets 403.
  @POST('/notifications/{id}/read')
  Future<void> markNotificationRead({
    @Path('id') required String id,
  });

  /// Mark all the caller's notifications read.
  ///
  /// Callable by COACH and CLIENT; ADMIN gets 403.
  @POST('/notifications/read-all')
  Future<void> markAllNotificationsRead();

  /// The client's open tasks.
  ///
  /// Callable by the client or a coach with an ACTIVE or PAUSED relationship (ADMIN 403, everyone else 404). Every open task of the client from any coach (at most 50): those with a due day first, earliest first; then those without, newest first.
  @GET('/clients/{clientId}/tasks')
  Future<List<Task>> listOpenTasks({
    @Path('clientId') required String clientId,
  });

  /// Give the client a task.
  ///
  /// Callable only by a coach with an ACTIVE relationship, who becomes the author. A due day cannot be before the client's today in their time zone. At most 50 OPEN tasks per client.
  @POST('/clients/{clientId}/tasks')
  Future<Task> createTask({
    @Path('clientId') required String clientId,
    @Body() required TaskRequest body,
  });

  /// The client's done and cancelled tasks, paged.
  ///
  /// Same access as the open list. Newest first by `completedAt`, or by the time of cancellation.
  ///
  /// [page] - Zero-based page index.
  @GET('/clients/{clientId}/tasks/history')
  Future<TaskPage> listTaskHistory({
    @Path('clientId') required String clientId,
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
  });

  /// Replace an open task's title, description and due day (author only).
  ///
  /// Callable only by the task's author while their relationship with the client is ACTIVE. An unchanged due day may be in the past; a changed one cannot be before the client's today.
  @PUT('/clients/{clientId}/tasks/{id}')
  Future<Task> updateTask({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
    @Body() required TaskRequest body,
  });

  /// Cancel an open task (author only).
  ///
  /// `OPEN` to `CANCELLED`, which is final. Same access rules as updating.
  @POST('/clients/{clientId}/tasks/{id}/cancel')
  Future<Task> cancelTask({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// Tick a task (client only).
  ///
  /// `OPEN` to `DONE`, setting `completedAt`; ticking a done task changes nothing. Callable only by the client while their relationship with the task's coach is ACTIVE.
  @PUT('/clients/{clientId}/tasks/{id}/done')
  Future<Task> completeTask({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// Undo a tick (client only).
  ///
  /// `DONE` to `OPEN`, clearing `completedAt`; undoing an open task changes nothing. Same access rules as ticking.
  @DELETE('/clients/{clientId}/tasks/{id}/done')
  Future<Task> reopenTask({
    @Path('clientId') required String clientId,
    @Path('id') required String id,
  });

  /// Open or close signup for new coaches. ADMIN only.
  ///
  /// Takes effect at once. The first change is stored and from then on wins over the server's environment setting. Client signup by invite is not affected. Setting the value that already applies changes nothing; a real change is audited.
  @PUT('/admin/settings/coach-signup')
  Future<CoachSignupSetting> setCoachSignup({
    @Body() required CoachSignupSetting body,
  });

  /// Account counts and the coach signup switch. ADMIN only.
  ///
  /// Counts coach and client accounts, never ADMIN ones. `pending`, `suspended` and the signup counts cover coaches and clients together. The signup windows are rolling (the last 7 and 30 times 24 hours).
  @GET('/admin/overview')
  Future<AdminOverview> getAdminOverview();

  /// Coach or client accounts, paginated, newest signup first. ADMIN only.
  ///
  /// [q] - Case-insensitive substring of the name or email.
  ///
  /// [page] - Zero-based page index.
  @GET('/admin/users')
  Future<AdminUserPage> listAdminUsers({
    @Query('role') required AdminUserRole role,
    @Query('page') int? page = 0,
    @Query('size') int? size = 20,
    @Query('q') String? q,
    @Query('status') AdminUserStatus? status,
  });

  /// One coach or client account. ADMIN only.
  @GET('/admin/users/{id}')
  Future<AdminUser> getAdminUser({
    @Path('id') required String id,
  });

  /// Permanently delete a client account. ADMIN only.
  ///
  /// Deletes the account and all its data exactly like DELETE /me (domain model §8.2), whatever the account's status. Confirmed with the ADMIN's own password. The client gets an email. Audited without naming the client.
  @DELETE('/admin/users/{id}')
  Future<void> deleteClientAccount({
    @Path('id') required String id,
    @Body() required DeleteAccountRequest body,
  });

  /// Suspend a coach or client account. ADMIN only.
  ///
  /// Takes effect at once: every session is revoked, issued access tokens stop working and open chat sockets are closed. A coach's clients keep their relationships, plans, history and chat; the coach's invites answer 409 COACH_UNAVAILABLE meanwhile. No email is sent. Suspending a suspended account changes nothing; a real change is audited.
  @PUT('/admin/users/{id}/suspension')
  Future<AdminUser> suspendUser({
    @Path('id') required String id,
  });

  /// Lift the suspension of an account. ADMIN only.
  ///
  /// A SUSPENDED account becomes ACTIVE if its email address was confirmed, else PENDING; the user signs in again. Any other account is left unchanged. A real change is audited.
  @DELETE('/admin/users/{id}/suspension')
  Future<AdminUser> reactivateUser({
    @Path('id') required String id,
  });

  /// Send a new verification email to a PENDING account. ADMIN only.
  ///
  /// Invalidates earlier verification tokens. Shares the user's own limit of 3 per account per hour. Audited.
  @POST('/admin/users/{id}/verification-email')
  Future<void> resendUserVerification({
    @Path('id') required String id,
  });

  /// The caller's two-factor login state. ADMIN only.
  ///
  /// A setup that was not confirmed yet counts as off.
  @GET('/admin/two-factor')
  Future<TwoFactorStatus> getTwoFactor();

  /// Create a new authenticator key for the caller. ADMIN only.
  ///
  /// Changes nothing about sign-in until the key is confirmed with a first code. Calling it again replaces an unconfirmed key.
  @POST('/admin/two-factor/setup')
  Future<TwoFactorSetup> setUpTwoFactor({
    @Body() required TwoFactorSetupRequest body,
  });

  /// Turn two-factor login on with the first code. ADMIN only.
  ///
  /// Uses the code up, creates the backup codes and closes every session except the one of the given refresh token. If that token is not the caller's, all sessions are closed. The caller gets an email. Audited.
  @POST('/admin/two-factor/confirm')
  Future<BackupCodeList> confirmTwoFactor({
    @Body() required TwoFactorConfirmRequest body,
  });

  /// Replace all backup codes. ADMIN only.
  ///
  /// The earlier codes stop working. Needs the password and a code from the app or an unused backup code. Audited.
  @POST('/admin/two-factor/backup-codes')
  Future<BackupCodeList> replaceBackupCodes({
    @Body() required TwoFactorActionRequest body,
  });

  /// Turn two-factor login off. ADMIN only.
  ///
  /// Deletes the key and the backup codes. Needs the password and a code from the app or an unused backup code. The caller gets an email. Audited.
  @POST('/admin/two-factor/disable')
  Future<void> disableTwoFactor({
    @Body() required TwoFactorActionRequest body,
  });
}
