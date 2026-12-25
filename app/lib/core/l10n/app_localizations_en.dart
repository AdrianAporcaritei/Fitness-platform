// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Ana Fit Lab';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get firstNameLabel => 'First name';

  @override
  String get lastNameLabel => 'Last name';

  @override
  String get passwordHint => '10–64 characters';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get goToLogin => 'Go to login';

  @override
  String get goHome => 'Go home';

  @override
  String get retry => 'Retry';

  @override
  String get cantReachServer => 'Can\'t reach the server';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get loginButton => 'Sign in';

  @override
  String get forgotPasswordLink => 'Forgot password?';

  @override
  String get newCoachPrompt => 'New coach?';

  @override
  String get createAccountLink => 'Create an account';

  @override
  String get sessionEndedNotice => 'Your session ended. Please sign in again.';

  @override
  String get accountSuspendedNotice => 'Your account is suspended.';

  @override
  String get registerTitle => 'Create your coach account';

  @override
  String get registerButton => 'Create account';

  @override
  String get haveAccountPrompt => 'Already have an account?';

  @override
  String get signInLink => 'Sign in';

  @override
  String joinTitle(String coachName) {
    return 'You\'re joining $coachName\'s coaching';
  }

  @override
  String get joinButton => 'Create account and join';

  @override
  String joinSignedIn(String email) {
    return 'You\'re signed in as $email';
  }

  @override
  String get joinSignOut => 'Sign out to create a new account';

  @override
  String get verifyingEmail => 'Confirming your email…';

  @override
  String get emailConfirmedTitle => 'Email confirmed';

  @override
  String get emailConfirmedText => 'Your account is ready.';

  @override
  String get forgotTitle => 'Reset your password';

  @override
  String get forgotText => 'Enter your email and we\'ll send you a link.';

  @override
  String get forgotButton => 'Send reset link';

  @override
  String get forgotSent =>
      'If an account exists for that email, we\'ve sent a link to reset the password.';

  @override
  String get resetTitle => 'Set a new password';

  @override
  String get resetButton => 'Set new password';

  @override
  String get roleCoach => 'Coach';

  @override
  String get roleClient => 'Client';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get signOut => 'Sign out';

  @override
  String pendingBanner(String email) {
    return 'Confirm your email – we sent a link to $email';
  }

  @override
  String get resend => 'Resend';

  @override
  String get resent => 'Sent';

  @override
  String get linkInviteExpiredTitle => 'This invite has expired';

  @override
  String get linkInviteExpiredText => 'Ask your coach for a new one.';

  @override
  String get linkInviteUsedTitle => 'This invite was already used';

  @override
  String get linkInviteUsedText => 'If it was you, sign in.';

  @override
  String get linkInviteRevokedTitle => 'This invite is no longer valid';

  @override
  String get linkInviteRevokedText => 'Ask your coach for a new one.';

  @override
  String get linkInviteNotFoundTitle => 'We couldn\'t find this invite';

  @override
  String get linkInviteNotFoundText => 'Check the link and try again.';

  @override
  String get linkCoachUnavailableTitle =>
      'Your coach isn\'t available right now';

  @override
  String get linkCoachUnavailableText =>
      'Try again later or contact your coach.';

  @override
  String get linkVerifyInvalidTitle =>
      'This confirmation link is invalid or has expired';

  @override
  String get linkVerifyAlreadyConfirmed => 'Your email is already confirmed.';

  @override
  String get linkVerifyResendText => 'We can send you a new link.';

  @override
  String get linkResetInvalidTitle =>
      'This reset link is invalid or has expired';

  @override
  String get linkResetAction => 'Request a new link';

  @override
  String get error_UNKNOWN => 'Something went wrong. Please try again.';

  @override
  String get error_NETWORK => 'Can\'t reach the server. Check your connection.';

  @override
  String get error_INTERNAL_ERROR =>
      'Something went wrong on our side. Please try again later.';

  @override
  String get error_INVALID_CREDENTIALS => 'Email or password is incorrect.';

  @override
  String get error_ACCOUNT_SUSPENDED => 'Your account is suspended.';

  @override
  String error_RATE_LIMITED(int minutes) {
    return 'Too many attempts. Try again in $minutes min.';
  }

  @override
  String get error_COACH_SIGNUP_CLOSED =>
      'New coach accounts are closed at the moment. If you are a client, use the invite link from your coach.';

  @override
  String get legalTerms => 'Terms of use';

  @override
  String get legalPrivacy => 'Privacy policy';

  @override
  String legalVersionLine(String version) {
    return 'Version of $version';
  }

  @override
  String get consentTerms =>
      'I accept the terms of use, I have read the privacy policy, and I am at least 18.';

  @override
  String get consentHealthData =>
      'I agree that my health data (such as weight, measurements and injuries) is processed and shared with my coach.';

  @override
  String get consentMissing =>
      'Tick the box to continue. Every box shown is needed to use the app.';

  @override
  String get consentTitle => 'Before you continue';

  @override
  String get consentIntro =>
      'Please read our terms and privacy policy and confirm that you agree.';

  @override
  String get consentContinue => 'Continue';

  @override
  String get legalSectionTitle => 'Privacy and consent';

  @override
  String get legalSectionText =>
      'You can withdraw your consent for health data at any time. The app can\'t work without this data, so withdrawing means deleting your account below.';

  @override
  String get error_CONSENT_REQUIRED =>
      'Accept the terms and the required consents to continue.';

  @override
  String get error_CONSENT_OUTDATED =>
      'The terms have changed. Reload the page and read the new version.';

  @override
  String get error_EMAIL_TAKEN => 'An account with this email already exists.';

  @override
  String get error_ALREADY_HAS_COACH => 'This account already has a coach.';

  @override
  String get error_REQUIRED => 'Required';

  @override
  String get error_TOO_LONG => 'Too long';

  @override
  String get error_INVALID_EMAIL => 'Enter a valid email';

  @override
  String get error_PASSWORD_POLICY => 'Use 10–64 characters';

  @override
  String get error_PASSWORDS_DONT_MATCH => 'Passwords don\'t match';

  @override
  String get error_INVALID_LOCALE => 'This language is not supported.';

  @override
  String get error_INVALID_TIMEZONE => 'This time zone is not supported.';

  @override
  String get error_INVALID_AVATAR => 'This avatar is not valid.';

  @override
  String get error_EMAIL_UNCHANGED => 'This is already your email address.';

  @override
  String get error_NO_PENDING_EMAIL_CHANGE =>
      'There is no email change waiting for confirmation.';

  @override
  String get error_INVITE_EXPIRED => 'This invite has expired.';

  @override
  String get error_INVITE_USED => 'This invite was already used.';

  @override
  String get error_INVITE_REVOKED => 'This invite is no longer valid.';

  @override
  String get error_INVITE_NOT_FOUND => 'We couldn\'t find this invite.';

  @override
  String get error_COACH_UNAVAILABLE =>
      'Your coach isn\'t available right now.';

  @override
  String get error_INVALID_TOKEN => 'This link is invalid or has expired.';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navClients => 'Clients';

  @override
  String get navWorkouts => 'Workouts';

  @override
  String get navNutrition => 'Nutrition';

  @override
  String get nutritionTabRecipes => 'Recipes';

  @override
  String get nutritionTabFoods => 'Foods';

  @override
  String get foodsLoadError => 'Couldn\'t load the foods.';

  @override
  String get navMessages => 'Messages';

  @override
  String get clientNavHome => 'Home';

  @override
  String get clientNavWorkouts => 'Workouts';

  @override
  String get mealsBackToMeals => 'Back to meals';

  @override
  String get clientNavMeals => 'Meals';

  @override
  String get clientNavProgress => 'Progress';

  @override
  String get progressTitle => 'Progress';

  @override
  String get progressAdd => 'Add measurement';

  @override
  String get progressEmpty => 'No measurements yet';

  @override
  String get progressEmptyRange => 'No measurements in this period';

  @override
  String get progressNeedTwo => 'Add one more measurement to see a chart';

  @override
  String get progressMetricWeight => 'Weight';

  @override
  String get progressMetricBodyFat => 'Body fat';

  @override
  String get progressMetricFatMass => 'Fat mass';

  @override
  String get progressMetricMusclePct => 'Muscle mass (%)';

  @override
  String get progressMetricMuscleMass => 'Muscle mass (kg)';

  @override
  String get progressHistoryMuscle => 'Muscle mass';

  @override
  String get progressMetricWaist => 'Waist';

  @override
  String get progressMetricHips => 'Hips';

  @override
  String get progressMetricChest => 'Chest';

  @override
  String get progressMetricArm => 'Arm';

  @override
  String get progressMetricThigh => 'Thigh';

  @override
  String get progressRange3m => '3M';

  @override
  String get progressRange6m => '6M';

  @override
  String get progressRange1y => '1Y';

  @override
  String get progressRangeAll => 'All';

  @override
  String progressChangeInRange(String change, String range) {
    return '$change in $range';
  }

  @override
  String get progressRangeWords3m => '3 months';

  @override
  String get progressRangeWords6m => '6 months';

  @override
  String get progressRangeWords1y => '1 year';

  @override
  String get progressRangeWordsAll => 'total';

  @override
  String progressBy(String name) {
    return 'by $name';
  }

  @override
  String get progressByYou => 'by you';

  @override
  String get progressByDeleted => 'by a deleted account';

  @override
  String get progressEdit => 'Edit';

  @override
  String get progressDelete => 'Delete';

  @override
  String get progressCardTitle => 'Progress';

  @override
  String get progressView => 'View progress';

  @override
  String progressLatestWeight(String value, String date) {
    return '$value · $date';
  }

  @override
  String progressSinceFirst(String change, String date) {
    return '$change since $date';
  }

  @override
  String progressLastEntry(String date) {
    return 'Last measurement: $date';
  }

  @override
  String get progressDeleteConfirm => 'Delete this measurement?';

  @override
  String get measurementDate => 'Date';

  @override
  String get measurementWeight => 'Weight (kg)';

  @override
  String get measurementBodyFat => 'Body fat (%)';

  @override
  String get measurementBodyComposition => 'Body composition';

  @override
  String get measurementFatMass => 'Fat mass (kg)';

  @override
  String get measurementMusclePct => 'Muscle mass (%)';

  @override
  String get measurementMuscleMass => 'Muscle mass (kg)';

  @override
  String get measurementCircumferences => 'Circumferences (cm)';

  @override
  String get measurementNotes => 'Notes';

  @override
  String get measurementNeedValue => 'Enter at least one value';

  @override
  String get measurementInvalidNumber => 'Enter a number';

  @override
  String get clientNavProfile => 'Profile';

  @override
  String get clientNavMessages => 'Messages';

  @override
  String get openMenu => 'Open menu';

  @override
  String get clientsTitle => 'Clients';

  @override
  String get addClientButton => '+ Add client';

  @override
  String get addClientNeedsVerifiedEmail =>
      'Confirm your email to add clients.';

  @override
  String get clientsSearchHint => 'Search by name or email';

  @override
  String get clientsStatusAll => 'All statuses';

  @override
  String get clientsStatusFilter => 'Status';

  @override
  String get clientStatusInvited => 'Invited';

  @override
  String get clientStatusActive => 'Active';

  @override
  String get clientStatusPaused => 'Paused';

  @override
  String get clientStatusEnded => 'Ended';

  @override
  String get clientsColumnName => 'Name';

  @override
  String get clientsColumnEmail => 'Email';

  @override
  String get clientsColumnStatus => 'Status';

  @override
  String get clientsColumnInvited => 'Invited on';

  @override
  String clientsInvitationExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get clientsInvitationExpired => 'Invitation expired';

  @override
  String get clientsNoName => '(no name)';

  @override
  String get clientsEmptyTitle => 'No clients yet';

  @override
  String get clientsEmptyBody =>
      'Add a client and send them the invitation link. Once they join, they show up here.';

  @override
  String get clientsInviteFirst => 'Invite your first client';

  @override
  String get clientsNoMatchTitle => 'No clients match these filters';

  @override
  String get clientsClearFilters => 'Clear filters';

  @override
  String get clientsLoadError => 'Couldn\'t load your clients.';

  @override
  String get exercisesLoadError => 'Couldn\'t load the exercises.';

  @override
  String clientsRange(int from, int to, int total) {
    return '$from–$to of $total';
  }

  @override
  String get previousPage => 'Previous page';

  @override
  String get nextPage => 'Next page';

  @override
  String get invitationActions => 'Invitation actions';

  @override
  String get addClientTitle => 'Add client';

  @override
  String get addClientIntro =>
      'We\'ll create a personal invitation link for them. No email is sent – you share the link yourself.';

  @override
  String get fullNameLabel => 'Full name';

  @override
  String get cancel => 'Cancel';

  @override
  String get createInvitation => 'Create invitation';

  @override
  String invitationLinkTitle(String name) {
    return 'Invitation link for $name';
  }

  @override
  String get invitationLinkOnce =>
      'Copy the link now and send it to your client. You won\'t be able to see it again after closing this window.';

  @override
  String invitationLinkExpires(String date) {
    return 'Valid until $date.';
  }

  @override
  String get copyLink => 'Copy link';

  @override
  String get linkCopied => 'Copied';

  @override
  String get done => 'Done';

  @override
  String get regenerateLink => 'Regenerate link';

  @override
  String get regenerateConfirmTitle => 'Regenerate the link?';

  @override
  String regenerateConfirmBody(String name) {
    return 'The current link for $name stops working and a new one, valid for 7 days, is created.';
  }

  @override
  String get regenerate => 'Regenerate';

  @override
  String get cancelInvitation => 'Cancel invitation';

  @override
  String get cancelInvitationConfirmTitle => 'Cancel the invitation?';

  @override
  String cancelInvitationConfirmBody(String name) {
    return '$name won\'t be able to join with this link anymore.';
  }

  @override
  String get keepInvitation => 'Keep it';

  @override
  String get invitationCancelled => 'Invitation cancelled.';

  @override
  String get error_INVITE_NOT_PENDING =>
      'This invitation is no longer pending.';

  @override
  String get error_INVITE_ALREADY_PENDING =>
      'You already have a pending invitation for this email.';

  @override
  String get error_ALREADY_YOUR_CLIENT => 'This person is already your client.';

  @override
  String get error_EMAIL_NOT_VERIFIED => 'Confirm your email first.';

  @override
  String get clientActions => 'Client actions';

  @override
  String get pauseClient => 'Pause';

  @override
  String get resumeClient => 'Resume';

  @override
  String get endRelationship => 'End relationship';

  @override
  String endRelationshipConfirmTitle(String name) {
    return 'End the relationship with $name?';
  }

  @override
  String get endRelationshipConfirmBody =>
      'This can\'t be undone. You\'ll lose access to this client\'s data, and they will be able to join another coach.';

  @override
  String get keepClient => 'Keep client';

  @override
  String relationshipPaused(String name) {
    return 'Relationship with $name paused.';
  }

  @override
  String relationshipResumed(String name) {
    return 'Relationship with $name resumed.';
  }

  @override
  String relationshipEnded(String name) {
    return 'Relationship with $name ended.';
  }

  @override
  String get error_INVALID_RELATIONSHIP_TRANSITION =>
      'This client\'s status changed in the meantime. The list is up to date now.';

  @override
  String get error_CLIENT_NOT_FOUND =>
      'This client is no longer linked to you.';

  @override
  String get sex_MALE => 'Male';

  @override
  String get sex_FEMALE => 'Female';

  @override
  String get activityLevel_SEDENTARY => 'Sedentary';

  @override
  String get activityLevel_LIGHT => 'Lightly active';

  @override
  String get activityLevel_MODERATE => 'Moderately active';

  @override
  String get activityLevel_ACTIVE => 'Active';

  @override
  String get activityLevel_VERY_ACTIVE => 'Very active';

  @override
  String get bmrFormula_MIFFLIN_ST_JEOR => 'Mifflin-St Jeor';

  @override
  String get bmrFormula_HARRIS_BENEDICT_ORIGINAL =>
      'Harris-Benedict (original)';

  @override
  String get bmrFormula_HARRIS_BENEDICT_REVISED => 'Harris-Benedict (revised)';

  @override
  String get bmrFormula_KATCH_MCARDLE => 'Katch-McArdle';

  @override
  String get bmrFormula_CUNNINGHAM => 'Cunningham';

  @override
  String get bmrFormula_SCHOFIELD => 'Schofield';

  @override
  String get bmrFormula_OXFORD => 'Oxford';

  @override
  String get diet_VEGETARIAN => 'Vegetarian';

  @override
  String get diet_VEGAN => 'Vegan';

  @override
  String get diet_PESCATARIAN => 'Pescatarian';

  @override
  String get healthNoteType_INJURY => 'Injury';

  @override
  String get healthNoteType_LIMITATION => 'Limitation';

  @override
  String get healthNoteType_OTHER => 'Other';

  @override
  String get goalType_WEIGHT_LOSS => 'Weight loss';

  @override
  String get goalType_MUSCLE_GAIN => 'Muscle gain';

  @override
  String get goalType_MAINTENANCE => 'Maintenance';

  @override
  String get goalType_PERFORMANCE => 'Performance';

  @override
  String get goalType_CUSTOM => 'Custom';

  @override
  String get goalUnit_KG => 'kg';

  @override
  String get goalUnit_CM => 'cm';

  @override
  String get goalUnit_PERCENT => '%';

  @override
  String get goalStatus_ACTIVE => 'Active';

  @override
  String get goalStatus_ACHIEVED => 'Achieved';

  @override
  String get goalStatus_ABANDONED => 'Abandoned';

  @override
  String get error_CLIENT_PROFILE_NOT_FOUND =>
      'This client hasn\'t completed their profile yet.';

  @override
  String get error_BMR_FORMULA_COACH_ONLY =>
      'Only the coach can change the BMR formula.';

  @override
  String get error_NOT_AUTHOR => 'Only the author can edit this entry.';

  @override
  String get error_HEALTH_NOTE_NOT_FOUND =>
      'This health note no longer exists.';

  @override
  String get error_GOAL_NOT_FOUND => 'This goal no longer exists.';

  @override
  String get error_GOAL_CLOSED =>
      'This goal is already closed and can\'t be changed.';

  @override
  String get error_MEASUREMENT_NOT_FOUND => 'Measurement not found.';

  @override
  String get error_OUT_OF_RANGE => 'This value is out of the allowed range.';

  @override
  String get error_IN_FUTURE => 'This date can\'t be in the future.';

  @override
  String get error_IN_PAST => 'The date can\'t be in the past.';

  @override
  String get error_UNIT_INCOMPLETE =>
      'Enter the target value together with its unit.';

  @override
  String get error_DESCRIPTION_REQUIRED => 'Add a description.';

  @override
  String get error_INVALID_STATUS_TRANSITION =>
      'This status change isn\'t allowed.';

  @override
  String get clientBackToClients => 'Clients';

  @override
  String get clientReadOnlyBadge => 'Read-only';

  @override
  String get profileSectionTitle => 'Profile';

  @override
  String get healthNotesSectionTitle => 'Health notes';

  @override
  String get goalsSectionTitle => 'Goals';

  @override
  String get profileNotCompleted =>
      'This client hasn\'t completed their profile yet.';

  @override
  String get profileNotCompletedOwn =>
      'You haven\'t completed your profile yet.';

  @override
  String get completeProfile => 'Complete profile';

  @override
  String get editProfile => 'Edit';

  @override
  String get profileFormTitle => 'Client profile';

  @override
  String get profileFormTitleOwn => 'My profile';

  @override
  String get profileBirthDate => 'Date of birth';

  @override
  String get profileSex => 'Sex';

  @override
  String get profileHeight => 'Height (cm)';

  @override
  String get profileActivityLevel => 'Activity level';

  @override
  String get profileDiet => 'Dietary preference';

  @override
  String get profileDietNone => 'None';

  @override
  String get profileBmrFormula => 'BMR formula';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get clearDate => 'Clear date';

  @override
  String authorLine(String name, String role) {
    return '$name · $role';
  }

  @override
  String get authorFormerUser => 'Former user';

  @override
  String get addHealthNote => 'Add note';

  @override
  String get healthNotesEmpty => 'No health notes yet.';

  @override
  String get healthNoteFormTitleAdd => 'Add health note';

  @override
  String get healthNoteFormTitleEdit => 'Edit health note';

  @override
  String get healthNoteFieldType => 'Type';

  @override
  String get healthNoteFieldDescription => 'Description';

  @override
  String get healthNoteFieldSince => 'Since';

  @override
  String healthNoteSince(String date) {
    return 'Since $date';
  }

  @override
  String get healthNoteInactive => 'Inactive';

  @override
  String get healthNoteDeactivate => 'Mark inactive';

  @override
  String get healthNoteReactivate => 'Mark active';

  @override
  String get addGoal => 'Add goal';

  @override
  String get goalsEmpty => 'No goals yet.';

  @override
  String get goalFormTitleAdd => 'Add goal';

  @override
  String get goalFormTitleEdit => 'Edit goal';

  @override
  String get goalFieldType => 'Type';

  @override
  String get goalFieldDescription => 'Description';

  @override
  String get goalFieldStart => 'Start value';

  @override
  String get goalFieldTarget => 'Target value';

  @override
  String get goalFieldUnit => 'Unit';

  @override
  String get goalFieldTargetDate => 'Target date';

  @override
  String get goalUnitNone => 'None';

  @override
  String goalTargetDate(String date) {
    return 'Target date: $date';
  }

  @override
  String get goalMarkAchieved => 'Mark achieved';

  @override
  String get goalAbandon => 'Abandon';

  @override
  String get goalAchieveConfirmTitle => 'Mark this goal as achieved?';

  @override
  String get goalAbandonConfirmTitle => 'Abandon this goal?';

  @override
  String get goalCloseConfirmBody =>
      'The goal will be closed and can\'t be changed afterwards.';

  @override
  String get homeCompleteProfileTitle => 'Complete your profile';

  @override
  String get homeCompleteProfileBody =>
      'Your coach needs a few details to build your plan.';

  @override
  String get homeMyProfile => 'My profile';

  @override
  String get muscle_CHEST => 'Chest';

  @override
  String get muscle_BACK => 'Back';

  @override
  String get muscle_SHOULDERS => 'Shoulders';

  @override
  String get muscle_BICEPS => 'Biceps';

  @override
  String get muscle_TRICEPS => 'Triceps';

  @override
  String get muscle_FOREARMS => 'Forearms';

  @override
  String get muscle_ABS => 'Abs';

  @override
  String get muscle_OBLIQUES => 'Obliques';

  @override
  String get muscle_GLUTES => 'Glutes';

  @override
  String get muscle_QUADRICEPS => 'Quadriceps';

  @override
  String get muscle_HAMSTRINGS => 'Hamstrings';

  @override
  String get muscle_CALVES => 'Calves';

  @override
  String get muscle_ADDUCTORS => 'Adductors';

  @override
  String get muscle_ABDUCTORS => 'Abductors';

  @override
  String get muscle_FULL_BODY => 'Full body';

  @override
  String get equipment_BARBELL => 'Barbell';

  @override
  String get equipment_DUMBBELL => 'Dumbbell';

  @override
  String get equipment_KETTLEBELL => 'Kettlebell';

  @override
  String get equipment_MACHINE => 'Machine';

  @override
  String get equipment_CABLE => 'Cable';

  @override
  String get equipment_BODYWEIGHT => 'Bodyweight';

  @override
  String get equipment_BAND => 'Resistance band';

  @override
  String get equipment_SMITH_MACHINE => 'Smith machine';

  @override
  String get equipment_EZ_BAR => 'EZ bar';

  @override
  String get equipment_OTHER => 'Other';

  @override
  String get exerciseValueUnknown => 'Unknown';

  @override
  String get workoutsTabExercises => 'Exercises';

  @override
  String get exercisesSearchHint => 'Search exercises';

  @override
  String get exercisesFilterMuscle => 'Muscle group';

  @override
  String get exercisesFilterEquipment => 'Equipment';

  @override
  String get exercisesFilterAny => 'Any';

  @override
  String get exercisesScopeAll => 'All';

  @override
  String get exercisesScopeGlobal => 'Library';

  @override
  String get exercisesScopeMine => 'My exercises';

  @override
  String get exercisesNew => 'New exercise';

  @override
  String get exercisesEmpty => 'You have no exercises yet.';

  @override
  String get exercisesEmptyFiltered => 'No exercises match your filters.';

  @override
  String get exercisesClearFilters => 'Clear filters';

  @override
  String get exerciseMineBadge => 'Mine';

  @override
  String get exerciseDuplicate => 'Duplicate';

  @override
  String get exerciseEdit => 'Edit';

  @override
  String get exerciseDelete => 'Delete';

  @override
  String get exerciseDeleteConfirmTitle => 'Delete this exercise?';

  @override
  String get exerciseDeleteConfirmBody =>
      'It disappears from your library. Workouts that already use it keep working.';

  @override
  String get exerciseDeleted => 'Exercise deleted.';

  @override
  String get exerciseDeletedNote =>
      'This exercise was deleted. It stays visible here because workouts may still use it.';

  @override
  String get exerciseNotFound =>
      'This exercise does not exist or is not available to you.';

  @override
  String get exerciseBackToList => 'Back to exercises';

  @override
  String get exerciseBackToExercise => 'Back to exercise';

  @override
  String get exerciseNoMedia => 'No video or image yet.';

  @override
  String get exerciseNoInstructions => 'No instructions yet.';

  @override
  String get exerciseFormNewTitle => 'New exercise';

  @override
  String get exerciseFormEditTitle => 'Edit exercise';

  @override
  String get exerciseFieldName => 'Name';

  @override
  String get exerciseFieldPrimary => 'Primary muscle group';

  @override
  String get exerciseFieldSecondary => 'Secondary muscle groups';

  @override
  String get exerciseFieldEquipment => 'Equipment';

  @override
  String get exerciseEquipmentNone => 'No equipment';

  @override
  String get exerciseFieldInstructions => 'Instructions';

  @override
  String get exerciseSave => 'Save';

  @override
  String get error_EXERCISE_NOT_FOUND =>
      'This exercise does not exist or is not available to you.';

  @override
  String get error_EXERCISE_READ_ONLY =>
      'Library exercises cannot be changed. Duplicate it to make your own copy.';

  @override
  String get error_SECONDARY_INCLUDES_PRIMARY =>
      'The secondary groups cannot include the primary group.';

  @override
  String get error_DUPLICATE_VALUES => 'Each value can be chosen only once.';

  @override
  String get workoutsTabWorkouts => 'Workouts';

  @override
  String get workoutsSearchHint => 'Search workouts';

  @override
  String get workoutsCreate => 'Create workout';

  @override
  String get workoutsEmptyTitle => 'You haven\'t created a workout yet.';

  @override
  String get workoutsEmptyBody =>
      'Build workouts from scratch; later you can use them as templates for your clients\' plans.';

  @override
  String get workoutsNoMatches => 'No workouts match your search.';

  @override
  String get workoutsClearSearch => 'Clear search';

  @override
  String workoutExerciseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises',
      one: '1 exercise',
    );
    return '$_temp0';
  }

  @override
  String workoutUpdated(String date) {
    return 'Updated $date';
  }

  @override
  String get workoutDuplicate => 'Duplicate';

  @override
  String get workoutDelete => 'Delete';

  @override
  String get workoutDeleteConfirmTitle => 'Delete workout?';

  @override
  String workoutDeleteConfirmBody(String name) {
    return '\"$name\" will be deleted permanently.';
  }

  @override
  String get workoutDeleted => 'Workout deleted.';

  @override
  String get workoutDuplicated => 'Copy created.';

  @override
  String get workoutNewTitle => 'New workout';

  @override
  String get workoutFieldName => 'Workout name';

  @override
  String get workoutFieldDescription => 'Description';

  @override
  String get workoutSave => 'Save';

  @override
  String get workoutSaved => 'Workout saved.';

  @override
  String get workoutCancel => 'Cancel';

  @override
  String workoutExercisesAdded(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count exercises added',
      one: '1 exercise added',
      zero: 'No exercises added',
    );
    return '$_temp0';
  }

  @override
  String get workoutEmptyEditor => 'Add exercises from the library.';

  @override
  String get workoutAddExercise => 'Add exercise';

  @override
  String get workoutPickerTitle => 'Exercise library';

  @override
  String get workoutPickerLoadMore => 'Load more';

  @override
  String get workoutCollapseAll => 'Collapse all';

  @override
  String get workoutExpandAll => 'Expand all';

  @override
  String get workoutRest => 'Rest (s)';

  @override
  String get workoutCoachNotes => 'Notes for the client';

  @override
  String get workoutSetNumber => '#';

  @override
  String get workoutSetType => 'Type';

  @override
  String get workoutReps => 'Reps';

  @override
  String get workoutWeight => 'kg';

  @override
  String get workoutRpe => 'RPE';

  @override
  String get workoutAddSet => 'Add set';

  @override
  String get workoutRemoveSet => 'Remove set';

  @override
  String get workoutRemoveExercise => 'Remove exercise';

  @override
  String get workoutGroupWithNext => 'Group with next';

  @override
  String get workoutUngroup => 'Ungroup';

  @override
  String get workoutSuperset => 'Superset';

  @override
  String workoutSetsSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get workoutExerciseDeleted => 'Deleted';

  @override
  String get workoutNotFound => 'Workout not found.';

  @override
  String get workoutBackToList => 'Back to workouts';

  @override
  String get workoutDiscardTitle => 'Discard changes?';

  @override
  String get workoutDiscardBody => 'Your unsaved changes will be lost.';

  @override
  String get workoutDiscard => 'Discard';

  @override
  String get workoutKeepEditing => 'Keep editing';

  @override
  String get workoutCollapse => 'Collapse';

  @override
  String get workoutExpand => 'Expand';

  @override
  String get workoutReorder => 'Drag to reorder';

  @override
  String get setType_WARMUP => 'Warm-up';

  @override
  String get setType_WORKING => 'Working';

  @override
  String get setType_DROP => 'Drop';

  @override
  String get setType_FAILURE => 'To failure';

  @override
  String get error_WORKOUT_NOT_FOUND => 'Workout not found.';

  @override
  String get error_EXERCISE_NOT_AVAILABLE => 'This exercise can\'t be added.';

  @override
  String get error_SUPERSET_INVALID =>
      'A superset needs at least two exercises next to each other.';

  @override
  String get error_TOO_MANY => 'Too many items.';

  @override
  String get workoutsTabPlans => 'Plans';

  @override
  String get plansNew => 'New plan';

  @override
  String get plansSearchHint => 'Search plans';

  @override
  String get plansEmpty =>
      'You haven\'t created a plan yet. Plans arrange your workouts over weeks and can later be assigned to clients.';

  @override
  String get plansNoMatches => 'No plans match your search.';

  @override
  String planSummary(int weeks, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: '$weeks weeks',
      one: '1 week',
    );
    String _temp1 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count workouts',
      one: '1 workout',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get planName => 'Plan name';

  @override
  String get planDescription => 'Description';

  @override
  String get planDetailsTitleNew => 'New plan';

  @override
  String get planDetailsTitleEdit => 'Plan details';

  @override
  String get planEditDetails => 'Edit details';

  @override
  String get planDeleteTitle => 'Delete plan?';

  @override
  String planDeleteBody(String name) {
    return '\"$name\" and all its workouts will be deleted.';
  }

  @override
  String get planDuplicated => 'Plan duplicated';

  @override
  String get planDeleted => 'Plan deleted';

  @override
  String planWeekTitle(int n) {
    return 'Week $n';
  }

  @override
  String get planAddWeek => 'Add week';

  @override
  String get planDuplicateWeek => 'Duplicate week';

  @override
  String get planDeleteWeek => 'Delete week';

  @override
  String planDeleteWeekTitle(int n) {
    return 'Delete week $n?';
  }

  @override
  String get planDeleteWeekBody =>
      'Its workouts will be deleted and later weeks move up.';

  @override
  String get planAddWorkout => 'Add workout';

  @override
  String get planMoveTo => 'Move to…';

  @override
  String get planMove => 'Move';

  @override
  String get planRemove => 'Remove';

  @override
  String get planRemoveTitle => 'Remove workout?';

  @override
  String get planRemoveBody => 'Changes made to this copy will be lost.';

  @override
  String get planEmptyHint => 'Add workouts with +.';

  @override
  String planWeekDayLabel(int week, String weekday) {
    return 'Week $week, $weekday';
  }

  @override
  String get planBackToList => 'Back to plans';

  @override
  String get planBackToPlan => 'Back to plan';

  @override
  String get planKindTemplates => 'Templates';

  @override
  String get planKindClients => 'Clients';

  @override
  String get planPhaseUpcoming => 'Upcoming';

  @override
  String get planPhaseCurrent => 'Current';

  @override
  String get planPhaseFinished => 'Finished';

  @override
  String get planPhaseEnded => 'Ended';

  @override
  String get planPaused => 'Paused';

  @override
  String get planAssign => 'Assign to client';

  @override
  String planAssignTitle(String name) {
    return 'Assign \"$name\"';
  }

  @override
  String get planStartDate => 'Start (Monday)';

  @override
  String planEndsOn(String date) {
    return 'Ends $date';
  }

  @override
  String planOverlapWarning(String names) {
    return 'This client already has a plan in these weeks: $names';
  }

  @override
  String get planHasHistory =>
      'This plan has completed workouts; end it instead.';

  @override
  String get planClientFilterAll => 'All clients';

  @override
  String get error_PLAN_DAY_FULL => 'This day already has 5 workouts.';

  @override
  String get error_PLAN_MAX_WEEKS => 'A plan can have at most 52 weeks.';

  @override
  String get error_PLAN_LAST_WEEK => 'A plan needs at least one week.';

  @override
  String get error_WORKOUT_PLAN_NOT_FOUND => 'This plan no longer exists.';

  @override
  String get error_PLAN_ENDED =>
      'This plan has ended and can no longer be changed.';

  @override
  String get error_WORKOUT_NOT_PLANNED =>
      'The client already started or finished this workout, so it can\'t be changed.';

  @override
  String get error_PLAN_NOT_TEMPLATE =>
      'Only templates can be assigned or duplicated.';

  @override
  String get workoutsTabCalendar => 'Calendar';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarWeek => 'Week';

  @override
  String get calendarMonth => 'Month';

  @override
  String get calendarPrevious => 'Previous';

  @override
  String get calendarNext => 'Next';

  @override
  String get calendarLoadError => 'Couldn\'t load the calendar.';

  @override
  String calendarMore(int count) {
    return '+$count more';
  }

  @override
  String get calendarAnyTime => 'Any time';

  @override
  String get calendarPreviousDay => 'Previous day';

  @override
  String get calendarNextDay => 'Next day';

  @override
  String get calendarPaused => 'Paused';

  @override
  String get calendarEmptyHint => 'No workouts booked in this period.';

  @override
  String get calendarNoClients => 'Add a client to start booking workouts.';

  @override
  String get workoutStatusInProgress => 'In progress';

  @override
  String get workoutStatusCompleted => 'Completed';

  @override
  String get workoutStatusSkipped => 'Skipped';

  @override
  String get calendarBook => 'Book workout';

  @override
  String get calendarAllClients => 'All clients';

  @override
  String get bookClient => 'Client';

  @override
  String get bookDate => 'Date';

  @override
  String get bookWorkout => 'Workout';

  @override
  String get bookSubmit => 'Book';

  @override
  String get bookEmptyLibrary => 'Your workout library is empty.';

  @override
  String get bookCreateWorkout => 'Create workout';

  @override
  String get bookSetTime => 'Set a time';

  @override
  String get bookStartTime => 'Start time';

  @override
  String get bookDuration => 'Duration';

  @override
  String bookDurationMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get bookEndsAfterMidnight => 'Ends after midnight.';

  @override
  String bookDoneAt(String workout, String client, String date, String time) {
    return 'Booked $workout for $client on $date at $time';
  }

  @override
  String bookDone(String workout, String client, String date) {
    return 'Booked $workout for $client on $date';
  }

  @override
  String get bookOpen => 'Open';

  @override
  String get bookClientGone => 'This client can no longer be booked.';

  @override
  String get bookingDelete => 'Delete booking';

  @override
  String bookingDeleteConfirm(String workout, String client, String date) {
    return 'Remove $workout from $client\'s calendar on $date?';
  }

  @override
  String get bookingDeleted => 'Booking deleted.';

  @override
  String get bookingCompletedBanner => 'Completed workouts can\'t be changed.';

  @override
  String get bookingSkippedBanner => 'The client skipped this workout.';

  @override
  String get bookingInProgressBanner => 'The client is doing this workout now.';

  @override
  String get bookingPausedBanner =>
      'This client is paused: the booking is read-only.';

  @override
  String get bookingGone => 'This booking can no longer be edited.';

  @override
  String get bookingChangeDate => 'Change date';

  @override
  String get bookingBackToCalendar => 'Back to calendar';

  @override
  String get bookingTimeLabel => 'Time';

  @override
  String bookingClientTime(String zone) {
    return 'client time ($zone)';
  }

  @override
  String get planChangeStart => 'Change start…';

  @override
  String get planEnd => 'End plan…';

  @override
  String get planEndTitle => 'End plan?';

  @override
  String get planEndAction => 'End plan';

  @override
  String get planEndConfirm =>
      'Planned workouts from today on will be removed.';

  @override
  String get planDelete => 'Delete plan…';

  @override
  String get planEndedBanner =>
      'This plan has ended and can no longer be changed.';

  @override
  String get planPausedBanner =>
      'The relationship with this client is paused; the plan is read-only.';

  @override
  String planWeekDates(int n, String range) {
    return 'Week $n · $range';
  }

  @override
  String get bookingDateOutOfPlan => 'Pick a day inside the plan';

  @override
  String bookingFromPlan(String name) {
    return 'From plan $name';
  }

  @override
  String get error_WORKOUT_SET_NOT_FOUND => 'Set not found.';

  @override
  String get error_RELATIONSHIP_NOT_ACTIVE =>
      'Your coaching relationship is not active, so this can\'t be changed right now.';

  @override
  String get error_WORKOUT_STATUS_CONFLICT =>
      'This isn\'t possible for the workout in its current state. Refresh and try again.';

  @override
  String get error_WORKOUT_NOT_STARTED_YET =>
      'This workout is scheduled for a later day.';

  @override
  String get error_ANOTHER_WORKOUT_IN_PROGRESS =>
      'You already have a workout in progress. Finish or cancel it first.';

  @override
  String get error_SETS_LOGGED =>
      'You already logged sets, so the workout can\'t be cancelled. Finish it instead.';

  @override
  String get error_NO_SETS_LOGGED =>
      'Log at least one set before finishing the workout.';

  @override
  String get error_ALREADY_RATED => 'You already rated this workout.';

  @override
  String get clientHomeInProgress => 'In progress';

  @override
  String get clientContinue => 'Continue';

  @override
  String clientSetsProgress(int done, int total) {
    return '$done/$total sets';
  }

  @override
  String get clientToday => 'Today';

  @override
  String get clientMissed => 'Missed';

  @override
  String get clientStart => 'Start';

  @override
  String get clientDoItNow => 'Do it now';

  @override
  String get clientSkip => 'Skip';

  @override
  String get clientView => 'View';

  @override
  String get clientNothingToday => 'No workout today. Rest well!';

  @override
  String get clientNotActiveBanner =>
      'Your coaching is paused or ended, so your workouts are view-only.';

  @override
  String get clientUpcoming => 'Upcoming';

  @override
  String get clientHistory => 'History';

  @override
  String get clientSkipTitle => 'Skip this workout?';

  @override
  String get clientSkipReason => 'Reason (optional)';

  @override
  String get workoutStatusMissed => 'Missed';

  @override
  String get clientFinish => 'Finish';

  @override
  String get clientCancelWorkout => 'Cancel workout';

  @override
  String clientRest(int seconds) {
    return 'Rest $seconds s';
  }

  @override
  String clientLastTime(String sets) {
    return 'Last time: $sets';
  }

  @override
  String get clientEffort => 'How hard was it? (1–10)';

  @override
  String get clientRating => 'Rate this workout';

  @override
  String get clientComment => 'Note for your coach (optional)';

  @override
  String get clientFinishNoSets =>
      'You haven\'t ticked any set. Skip the workout instead?';

  @override
  String get clientRate => 'Rate';

  @override
  String get resultsNotDone => 'Not done';

  @override
  String get resultsSkipReason => 'Skip reason';

  @override
  String get resultsNote => 'Client note';

  @override
  String resultsEffort(int value) {
    return 'Effort $value/10';
  }

  @override
  String get clientFutureWorkout => 'You can start this workout on its day.';

  @override
  String get myFoodsTitle => 'My foods';

  @override
  String get foodNew => 'New food';

  @override
  String get foodEdit => 'Edit food';

  @override
  String get foodName => 'Name';

  @override
  String get foodPer100g => 'per 100 g';

  @override
  String get foodKcal => 'Calories (kcal)';

  @override
  String get foodProtein => 'Protein (g)';

  @override
  String get foodCarbs => 'Carbs (g)';

  @override
  String get foodFat => 'Fat (g)';

  @override
  String get foodFibre => 'Fibre (g, optional)';

  @override
  String get foodPortion => 'Portion (optional)';

  @override
  String get foodPortionName => 'Name';

  @override
  String get foodPortionHint => 'e.g. bar, egg, slice';

  @override
  String get foodPortionGrams => 'Grams';

  @override
  String get foodDelete => 'Delete food';

  @override
  String foodDeleteConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String get foodOwnerCoach => 'Coach';

  @override
  String get foodOwnerClient => 'Client';

  @override
  String get foodOwnerLibrary => 'Library';

  @override
  String get foodScopeAll => 'All';

  @override
  String get foodScopeMine => 'Mine';

  @override
  String get foodScopeLibrary => 'Library';

  @override
  String get foodCopyToMine => 'Copy to my foods';

  @override
  String get foodCopied => 'Copied to your foods';

  @override
  String get foodSearch => 'Search foods';

  @override
  String get foodPickerTitle => 'Choose a food';

  @override
  String get foodsEmpty => 'No foods yet. Add the foods you use most.';

  @override
  String get foodsNoMatch => 'No food matches your search.';

  @override
  String get macroP => 'P';

  @override
  String get macroC => 'C';

  @override
  String get macroF => 'F';

  @override
  String get macroFib => 'Fib';

  @override
  String get error_FOOD_NOT_FOUND => 'Food not found.';

  @override
  String get error_FOOD_IN_USE =>
      'This food is used in a meal plan, so it can\'t be deleted.';

  @override
  String get error_MACROS_OVER_100 =>
      'Protein, carbs and fat together can\'t exceed 100 g per 100 g.';

  @override
  String get recipeNew => 'New recipe';

  @override
  String get recipePickerTitle => 'Choose a recipe';

  @override
  String get recipeSearch => 'Search recipes';

  @override
  String get recipeShared => 'Shared';

  @override
  String recipeServingsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count servings',
      one: '1 serving',
    );
    return '$_temp0';
  }

  @override
  String recipeKcalPerServing(String kcal) {
    return '$kcal kcal per serving';
  }

  @override
  String get recipeDelete => 'Delete recipe';

  @override
  String recipeDeleteConfirm(String title) {
    return 'Delete $title?';
  }

  @override
  String get recipesEmpty =>
      'No recipes yet. Build one from your foods and the library.';

  @override
  String get recipesNoMatch => 'No recipe matches your search.';

  @override
  String get recipesLoadError => 'Couldn\'t load the recipes.';

  @override
  String get error_RECIPE_NOT_FOUND => 'Recipe not found.';

  @override
  String get error_FOOD_NOT_ALLOWED => 'This food can\'t be used here.';

  @override
  String get error_ONE_AMOUNT => 'Enter grams or portions, not both.';

  @override
  String get error_NO_PORTION => 'This food has no portion; enter grams.';

  @override
  String get recipeEdit => 'Edit recipe';

  @override
  String get recipeTitle => 'Title';

  @override
  String get recipeServings => 'Servings';

  @override
  String get recipePrepMinutes => 'Prep (min)';

  @override
  String get recipeCookMinutes => 'Cooking (min)';

  @override
  String get recipeDescription => 'Description (optional)';

  @override
  String get recipeInstructions => 'Instructions (optional)';

  @override
  String get recipeSharedSwitch => 'Visible to my clients';

  @override
  String get recipeIngredients => 'Ingredients';

  @override
  String get recipeAddIngredient => 'Add ingredient';

  @override
  String get recipePerServing => 'Per serving';

  @override
  String get recipeTotalsOnSave => 'Totals are calculated when you save.';

  @override
  String get recipeFoodDeleted => 'Deleted food';

  @override
  String get recipeSaved => 'Recipe saved';

  @override
  String get recipeRemoveIngredient => 'Remove ingredient';

  @override
  String get recipeMoveUp => 'Move up';

  @override
  String get recipeMoveDown => 'Move down';

  @override
  String get recipeNoIngredients => 'Add at least one ingredient.';

  @override
  String get recipeBackToList => 'Back to recipes';

  @override
  String get nutritionTabMealPlans => 'Meal plans';

  @override
  String get mealPlanNew => 'New meal plan';

  @override
  String get mealPlanSearch => 'Search meal plans';

  @override
  String get mealPlanName => 'Name';

  @override
  String get mealPlanDescription => 'Description (optional)';

  @override
  String get mealPlanCycleDays => 'Cycle length';

  @override
  String mealPlanDaysCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get mealPlanDuplicate => 'Duplicate';

  @override
  String get mealPlanDuplicated => 'Copy created';

  @override
  String get mealPlanDelete => 'Delete meal plan';

  @override
  String mealPlanDeleteConfirm(String name) {
    return 'Delete $name?';
  }

  @override
  String get mealPlansEmpty =>
      'No meal plans yet. Create a template and assign it to clients later.';

  @override
  String get mealPlansNoMatch => 'No meal plan matches your search.';

  @override
  String get mealPlansLoadError => 'Couldn\'t load the meal plans.';

  @override
  String get mealTypeBreakfast => 'Breakfast';

  @override
  String get mealTypeLunch => 'Lunch';

  @override
  String get mealTypeDinner => 'Dinner';

  @override
  String get mealTypeSnack => 'Snack';

  @override
  String get error_MEAL_PLAN_NOT_FOUND => 'Meal plan not found.';

  @override
  String get error_MEAL_PLAN_MAX_DAYS =>
      'A meal plan can have at most 14 days.';

  @override
  String get error_MEAL_PLAN_LAST_DAY => 'A meal plan needs at least one day.';

  @override
  String get error_RECIPE_NOT_ALLOWED => 'This recipe can\'t be used here.';

  @override
  String get error_NOT_ALLOWED => 'This field isn\'t allowed here.';

  @override
  String get error_MEAL_PLAN_OVERLAP =>
      'The client already has a meal plan on some of these days.';

  @override
  String get error_MEAL_DAY_NOT_FOUND => 'There is no meal plan for this day.';

  @override
  String get error_PLAN_STARTED =>
      'This plan has already started. End it instead.';

  @override
  String get error_PLAN_NOT_STARTED =>
      'This plan hasn\'t started yet. Delete it instead.';

  @override
  String mealPlanDayLabel(int n) {
    return 'Day $n';
  }

  @override
  String get mealPlanAddDay => 'Add day';

  @override
  String get mealPlanEditDay => 'Edit day';

  @override
  String get mealPlanDuplicateDay => 'Duplicate day';

  @override
  String get mealPlanDeleteDay => 'Delete day';

  @override
  String mealPlanDeleteDayConfirm(int n) {
    return 'Delete day $n? Later days move up.';
  }

  @override
  String get mealPlanDayEmpty => 'No meals yet.';

  @override
  String get mealPlanDayTotal => 'Day total';

  @override
  String get mealPlanEditDetails => 'Edit details';

  @override
  String mealItemServings(String count) {
    return '$count servings';
  }

  @override
  String get mealItemRecipe => 'Recipe';

  @override
  String get mealItemRecipeDeleted => 'Deleted recipe';

  @override
  String get mealAssignStart => 'Start date';

  @override
  String get mealAssignLength => 'Length (days)';

  @override
  String get mealAssignLengthInvalid => 'Enter a whole number from 1 to 90.';

  @override
  String mealAssigned(String client) {
    return 'Assigned to $client';
  }

  @override
  String get mealAssignedView => 'View';

  @override
  String get mealPlanBackToList => 'Back to meal plans';

  @override
  String get mealItemServingsOne => '1 serving';

  @override
  String mealDayEditorTitle(int n, String plan) {
    return 'Day $n · $plan';
  }

  @override
  String get mealDayNotes => 'Notes (optional)';

  @override
  String get mealAdd => 'Add meal';

  @override
  String get mealRemove => 'Remove meal';

  @override
  String get mealType => 'Meal';

  @override
  String get mealName => 'Name (optional)';

  @override
  String get mealTime => 'Time (HH:mm)';

  @override
  String get mealTimeInvalid => 'Use HH:mm, e.g. 08:30';

  @override
  String get mealAddFood => 'Add food';

  @override
  String get mealAddRecipe => 'Add recipe';

  @override
  String get mealItemRemove => 'Remove';

  @override
  String get mealItemServingsField => 'Servings';

  @override
  String get mealDaySaved => 'Day saved';

  @override
  String get mealDayTotalsOnSave => 'Totals are calculated when you save.';

  @override
  String get mealDayBackToPlan => 'Back to plan';

  @override
  String get mealDayNone => 'No meal plan for this day';

  @override
  String get mealWeekPrevious => 'Previous week';

  @override
  String get mealWeekNext => 'Next week';

  @override
  String get mealWeekPickDate => 'Pick a date';

  @override
  String get mealMacroProtein => 'Protein';

  @override
  String get mealMacroCarbs => 'Carbs';

  @override
  String get mealMacroFat => 'Fat';

  @override
  String get mealMacroFibre => 'Fibre';

  @override
  String get mealMacroProteinShort => 'Prot.';

  @override
  String get mealMacroCarbsShort => 'Carbs';

  @override
  String get mealMacroFatShort => 'Fat';

  @override
  String get clientMealPlansTitle => 'Meal plans';

  @override
  String get clientMealPlansEmpty =>
      'No meal plans yet. Assign one from Nutrition > Meal plans.';

  @override
  String get clientMealPlansViewDays => 'View days';

  @override
  String clientMealPlanDates(String from, String to) {
    return '$from – $to';
  }

  @override
  String get clientMealPlanUpcoming => 'Upcoming';

  @override
  String get clientMealPlanActive => 'Active';

  @override
  String get clientMealPlanEnded => 'Ended';

  @override
  String get clientMealPlanEndedSnack => 'Plan ended';

  @override
  String get clientMealPlanDeletedSnack => 'Plan deleted';

  @override
  String get clientMealPlanEnd => 'End';

  @override
  String get clientMealPlanDelete => 'Delete';

  @override
  String clientMealPlanEndConfirm(String name) {
    return 'End \"$name\" today? The days after today are removed.';
  }

  @override
  String clientMealPlanDeleteConfirm(String name) {
    return 'Delete \"$name\"? It hasn\'t started, so nothing is lost for the client.';
  }

  @override
  String coachClientMealsTitle(String name) {
    return 'Meals · $name';
  }

  @override
  String get coachClientMealsBack => 'Back to client';

  @override
  String get error_DAY_LOCKED => 'This day can no longer be changed.';

  @override
  String get error_MEAL_ITEM_NOT_FOUND => 'This item no longer exists.';

  @override
  String get error_MEAL_NOT_FOUND => 'This meal no longer exists.';

  @override
  String get error_DAY_NOT_LOGGABLE => 'This day can\'t be logged.';

  @override
  String get error_DIARY_DAY_FULL => 'This day already has 60 extras.';

  @override
  String get error_DIARY_ENTRY_LOCKED =>
      'This food or recipe is no longer available, so its amount can\'t change.';

  @override
  String get error_DIARY_ENTRY_NOT_FOUND => 'This entry no longer exists.';

  @override
  String get error_MEAL_ITEM_PLANNED =>
      'This is part of the plan. Remove it instead.';

  @override
  String get error_ONE_FIELD => 'Change one value at a time.';

  @override
  String get mealChangeAddedByClient => 'Added by client';

  @override
  String get mealChangeAddedByYou => 'Added by you';

  @override
  String get mealChangeRemovedByClient => 'Removed by client';

  @override
  String get mealChangeRemoved => 'Removed';

  @override
  String get mealDayLocked => 'This day can\'t be changed.';

  @override
  String get addToMealTitle => 'Add to meal';

  @override
  String get mealCardAddItem => 'Add food or recipe';

  @override
  String get mealSheetRemoveFromMeal => 'Remove from meal';

  @override
  String get mealSheetPutBack => 'Put back';

  @override
  String get mealSheetDelete => 'Delete';

  @override
  String get mealSheetDeleteTitle => 'Delete this item?';

  @override
  String mealSheetDeleteBody(String name) {
    return '\"$name\" will be deleted from the meal.';
  }

  @override
  String get mealSheetAddIngredient => '+ Ingredient';

  @override
  String get mealSheetIncludeIngredient => 'Include this ingredient';

  @override
  String mealSheetAmountTitle(String food) {
    return 'Amount of $food';
  }

  @override
  String get mealSheetAdd => 'Add';

  @override
  String get mealDetailsEditTitle => 'Edit meal';

  @override
  String get mealDeleteTitle => 'Delete meal?';

  @override
  String mealDeleteBody(String meal) {
    return '$meal and its items will be removed from this day.';
  }

  @override
  String get error_PROFILE_REQUIRED =>
      'Fill in the client\'s profile first (birth date, sex, height, activity).';

  @override
  String get error_WEIGHT_REQUIRED =>
      'Add a measurement with the client\'s weight first.';

  @override
  String get error_BODY_FAT_REQUIRED =>
      'This formula needs body fat %. Add it in a measurement or choose another formula.';

  @override
  String get error_MACROS_EXCEED_KCAL =>
      'Protein and fat already exceed these kcal. Lower them or raise the kcal.';

  @override
  String get nutritionTargetTitle => 'Nutrition target';

  @override
  String get nutritionTargetEmpty => 'No nutrition target yet.';

  @override
  String nutritionTargetKcal(int kcal) {
    return '$kcal kcal';
  }

  @override
  String nutritionTargetMacros(String protein, String carbs, String fat) {
    return 'P $protein g · C $carbs g · F $fat g';
  }

  @override
  String nutritionTargetSince(String date) {
    return 'since $date';
  }

  @override
  String nutritionTargetRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get nutritionTargetCalculated => 'Calculated';

  @override
  String get nutritionTargetManual => 'Set manually';

  @override
  String get nutritionTargetCalculate => 'Calculate';

  @override
  String get nutritionTargetSetManually => 'Set manually';

  @override
  String get nutritionTargetHistory => 'History';

  @override
  String get nutritionTargetShowAll => 'Show all';

  @override
  String get nutritionTargetCalculatorTitle => 'Calculate nutrition target';

  @override
  String get nutritionTargetManualTitle => 'Set target manually';

  @override
  String nutritionTargetFormula(String name) {
    return 'Formula: $name';
  }

  @override
  String nutritionTargetInputWeight(String kg, String date) {
    return 'Weight: $kg kg ($date)';
  }

  @override
  String nutritionTargetInputBodyFat(String pct, String date) {
    return 'Body fat: $pct % ($date)';
  }

  @override
  String nutritionTargetInputHeight(String cm) {
    return 'Height: $cm cm';
  }

  @override
  String nutritionTargetInputAge(int years) {
    return 'Age: $years';
  }

  @override
  String nutritionTargetInputSex(String sex) {
    return 'Sex: $sex';
  }

  @override
  String nutritionTargetInputActivity(String level) {
    return 'Activity: $level';
  }

  @override
  String get nutritionTargetAdjustmentPct => 'Adjustment (%)';

  @override
  String get nutritionTargetProteinPerKg => 'Protein (g/kg)';

  @override
  String get nutritionTargetFatPerKg => 'Fat (g/kg)';

  @override
  String get nutritionTargetBmr => 'BMR';

  @override
  String get nutritionTargetTdee => 'TDEE';

  @override
  String get nutritionTargetAdjustment => 'Adjustment';

  @override
  String get nutritionTargetResult => 'Target';

  @override
  String get nutritionTargetFinal => 'Final target';

  @override
  String get nutritionTargetKcalField => 'Calories (kcal)';

  @override
  String get nutritionTargetSavedAsManual => 'Saved as set manually';

  @override
  String get nutritionTargetResetToCalculated => 'Reset to calculated';

  @override
  String get nutritionTargetHintProfile => 'Change it in the client\'s profile';

  @override
  String get nutritionTargetHintProgress => 'Add a measurement in Progress';

  @override
  String get diaryBreakfast => 'Breakfast';

  @override
  String get diaryLunch => 'Lunch';

  @override
  String get diaryDinner => 'Dinner';

  @override
  String get diarySnack => 'Snack';

  @override
  String get diaryAdd => 'Add';

  @override
  String get diaryChangeAmount => 'Change amount';

  @override
  String get diaryMoveTo => 'Move to…';

  @override
  String get diaryDelete => 'Delete';

  @override
  String diaryPlanned(int kcal) {
    return 'Planned $kcal kcal';
  }

  @override
  String get diaryLocked => 'This day can no longer be changed';

  @override
  String get diaryFuture => 'You can log this day once it starts';

  @override
  String get diaryNote => 'Note for the day';

  @override
  String get diaryEaten => 'Eaten';

  @override
  String get diaryTickNeedsCoach => 'Ticking meals needs an active coach';

  @override
  String diaryServings(num n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count servings',
      one: '$count serving',
    );
    return '$_temp0';
  }

  @override
  String diaryPortions(num n, String count, String grams) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$count portions',
      one: '$count portion',
    );
    return '$_temp0 · $grams g';
  }

  @override
  String get diaryPortionUnit => 'portions';

  @override
  String get snackSuccess => 'Success';

  @override
  String get snackError => 'Error';

  @override
  String get snackInfo => 'Information';

  @override
  String get overviewTitle => 'Overview';

  @override
  String overviewWeekOf(String range) {
    return 'Week of $range';
  }

  @override
  String get overviewCalories => 'Calories';

  @override
  String overviewKcalLeft(String n) {
    return '$n left';
  }

  @override
  String overviewKcalOver(String n) {
    return '$n over';
  }

  @override
  String get overviewNoTarget => 'No target set';

  @override
  String get overviewMacros => 'Macros';

  @override
  String get overviewWorkoutsWeek => 'Workouts this week';

  @override
  String overviewNext(String name, String day) {
    return 'Next: $name · $day';
  }

  @override
  String get overviewNonePlanned => 'None planned';

  @override
  String get overviewWeight => 'Weight';

  @override
  String get overviewNoWeighIns => 'No weigh-ins yet';

  @override
  String overviewWeightChange(String change, String date) {
    return '$change kg since $date';
  }

  @override
  String get overviewMeals => 'Meals';

  @override
  String overviewExtras(int count, String kcal) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'Extras · $_temp0 · $kcal kcal';
  }

  @override
  String get overviewNothingLogged => 'Nothing logged';

  @override
  String get overviewOpenDay => 'Open day';

  @override
  String get overviewWorkout => 'Workout';

  @override
  String get overviewRestDay => 'Rest day';

  @override
  String overviewMoreItems(int n) {
    return '+$n more';
  }

  @override
  String overviewSetsReps(int sets, int reps) {
    return '$sets × $reps';
  }

  @override
  String overviewSets(int sets) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets',
      one: '1 set',
    );
    return '$_temp0';
  }

  @override
  String get overviewLoadError => 'Couldn\'t load the overview';

  @override
  String get overviewThisWeek => 'This week';

  @override
  String get overviewPreviousWeek => 'Previous week';

  @override
  String get overviewNextWeek => 'Next week';

  @override
  String get dashboardTitle => 'Dashboard';

  @override
  String get dashboardRefresh => 'Refresh';

  @override
  String get dashboardClientsTile => 'Clients';

  @override
  String dashboardClientsActive(int count) {
    return '$count active';
  }

  @override
  String dashboardClientsPaused(int count) {
    return '$count paused';
  }

  @override
  String dashboardClientsInvited(int count) {
    return '$count invited';
  }

  @override
  String get dashboardInvitationUnnamed => 'Invitation';

  @override
  String get dashboardWorkoutsTile => 'Workouts this week';

  @override
  String dashboardOfTotal(int done, int total) {
    return '$done of $total';
  }

  @override
  String get dashboardFoodTile => 'Food logged today';

  @override
  String get dashboardAttentionTile => 'Need attention';

  @override
  String get dashboardNeedsAttention => 'Needs attention';

  @override
  String get dashboardToday => 'Today';

  @override
  String get dashboardAllClear => 'Everyone\'s on track';

  @override
  String get dashboardEmptyTitle => 'Add your first client';

  @override
  String get dashboardEmptyAction => 'Go to clients';

  @override
  String dashboardReasonMissed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count missed workouts',
      one: '1 missed workout',
    );
    return '$_temp0';
  }

  @override
  String dashboardReasonNoFood(int days) {
    return 'No food logged for $days+ days';
  }

  @override
  String dashboardReasonOffTarget(int count, int days) {
    return 'On target $count of $days days';
  }

  @override
  String get dashboardReasonNothingScheduled => 'Nothing scheduled this week';

  @override
  String get dashboardReasonInvitationExpired => 'Invitation expired';

  @override
  String get dashboardStatusToDo => 'To do';

  @override
  String get reviewsCardTitle => 'Weekly reviews';

  @override
  String get reviewsClientCardTitle => 'Coach\'s review';

  @override
  String get reviewsEmpty => 'No reviews yet';

  @override
  String get reviewsWrite => 'Write review';

  @override
  String get reviewsSeeAll => 'See all';

  @override
  String get reviewsLoadMore => 'Load more';

  @override
  String get reviewsWeek => 'Week';

  @override
  String get reviewsReviewed => 'reviewed';

  @override
  String get reviewsRating => 'Rating';

  @override
  String get reviewsMessage => 'Message';

  @override
  String get reviewsEditTitle => 'Edit review';

  @override
  String get reviewsNewTitle => 'Weekly review';

  @override
  String get reviewsDelete => 'Delete review?';

  @override
  String reviewsByCoach(String name) {
    return 'By $name';
  }

  @override
  String reviewsStars(int n) {
    return '$n of 5';
  }

  @override
  String get reviewsExistsNotice =>
      'This week already has your review; you are now editing it.';

  @override
  String get error_WEEK_NOT_MONDAY => 'The week must start on a Monday.';

  @override
  String get error_WEEK_IN_FUTURE => 'This week hasn\'t started yet.';

  @override
  String get error_WEEK_BEFORE_RELATIONSHIP =>
      'This week is before you started coaching this client.';

  @override
  String get error_WEEKLY_REVIEW_NOT_FOUND => 'Review not found.';

  @override
  String get reviewsDeleteAction => 'Delete';

  @override
  String get nutritionFeedbackTitle => 'Coach feedback';

  @override
  String get nutritionVerdictOnTrack => 'On track';

  @override
  String get nutritionVerdictPartly => 'Partly';

  @override
  String get nutritionVerdictOffTrack => 'Off track';

  @override
  String get nutritionFeedbackNoteHint => 'Add a note (optional)';

  @override
  String get nutritionFeedbackSave => 'Save feedback';

  @override
  String get nutritionFeedbackEdit => 'Edit';

  @override
  String get nutritionFeedbackDeleteTitle => 'Delete feedback?';

  @override
  String get error_DAY_IN_FUTURE => 'This day hasn\'t come yet.';

  @override
  String get error_DAY_BEFORE_RELATIONSHIP =>
      'This day is before you started coaching this client.';

  @override
  String get error_NUTRITION_DAY_REVIEW_NOT_FOUND => 'Feedback not found.';

  @override
  String get chatLoadOlder => 'Load older';

  @override
  String get chatSeen => 'Seen';

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get chatComposerHint => 'Write a message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatEnded => 'This conversation has ended.';

  @override
  String get chatPaused => 'Paused';

  @override
  String get chatEndedBadge => 'Ended';

  @override
  String get chatReconnecting => 'Reconnecting…';

  @override
  String get chatEmptyThread => 'No messages yet. Say hello!';

  @override
  String get error_CONVERSATION_NOT_FOUND => 'Conversation not found.';

  @override
  String get error_CONVERSATION_ENDED => 'This conversation has ended.';

  @override
  String get error_MESSAGE_NOT_FOUND => 'Message not found.';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmptyCoach => 'No conversations yet.';

  @override
  String get messagesYouPrefix => 'You: ';

  @override
  String get messagesSelectHint => 'Select a conversation';

  @override
  String get clientMessageButton => 'Message';

  @override
  String messagesUnreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread messages',
      one: '$count unread message',
    );
    return '$_temp0';
  }

  @override
  String get messagesPastLink => 'Past conversations';

  @override
  String messagesEndedOn(String date) {
    return 'Ended $date';
  }

  @override
  String get messagesEmptyClient => 'You don\'t have a coach to message yet.';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountIntro =>
      'Permanently delete your account and all your data.';

  @override
  String get deleteAccountListIntro => 'This deletes:';

  @override
  String get deleteAccountListItems =>
      'your profile and health notes\nmeasurements\nworkouts and plans\nmeal plans and food diary\nreviews from your coach\nyour chat with your coach, which also disappears for them';

  @override
  String get deleteAccountIrreversible => 'This can\'t be undone.';

  @override
  String get deleteAccountConfirmCheckbox =>
      'I understand this can\'t be undone';

  @override
  String get deleteAccountPasswordLabel => 'Your password';

  @override
  String get deleteAccountConfirmButton => 'Delete permanently';

  @override
  String get accountDeletedNotice =>
      'Your account and all your data were deleted.';

  @override
  String get error_INVALID_CURRENT_PASSWORD =>
      'The current password is incorrect.';

  @override
  String get error_ACCOUNT_DELETION_NOT_ALLOWED =>
      'Only client accounts can be deleted for now.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsOpen => 'Notifications';

  @override
  String notificationsUnreadBadge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread notifications',
      one: '$count unread notification',
    );
    return '$_temp0';
  }

  @override
  String get notificationsMarkAllRead => 'Mark all as read';

  @override
  String get notificationsLoadMore => 'Load more';

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get notificationUnavailable => 'This item is no longer available';

  @override
  String notificationWorkoutCompleted(String name, String workout) {
    return '$name completed $workout';
  }

  @override
  String notificationWorkoutCompletedStars(
    String name,
    String workout,
    int stars,
  ) {
    return '$name completed $workout · $stars★';
  }

  @override
  String notificationWorkoutSkipped(String name, String workout) {
    return '$name skipped $workout';
  }

  @override
  String notificationRecipeCustomized(String name, String date) {
    return '$name changed a recipe in their meals for $date';
  }

  @override
  String notificationWorkoutBooked(String name, String workout, String date) {
    return '$name scheduled $workout for $date';
  }

  @override
  String notificationWorkoutPlanAssigned(
    String name,
    String plan,
    String date,
  ) {
    return '$name assigned you the plan $plan, starting $date';
  }

  @override
  String notificationMealPlanAssigned(String name, String plan, String date) {
    return '$name assigned you the meal plan $plan, starting $date';
  }

  @override
  String notificationWeeklyReviewPosted(String name, String date) {
    return '$name wrote your review for the week of $date';
  }

  @override
  String notificationNutritionDayReviewed(String name, String date) {
    return '$name gave feedback on your meals for $date';
  }

  @override
  String notificationTaskAssigned(String name, String title) {
    return '$name gave you a task: $title';
  }

  @override
  String notificationTaskCompleted(String name, String title) {
    return '$name completed $title';
  }

  @override
  String get timeJustNow => 'Just now';

  @override
  String timeMinutesAgo(int count) {
    return '$count min ago';
  }

  @override
  String timeHoursAgo(int count) {
    return '$count h ago';
  }

  @override
  String get tasksTitle => 'Tasks';

  @override
  String get tasksOpen => 'Open';

  @override
  String get tasksHistory => 'History';

  @override
  String get tasksAdd => 'Add task';

  @override
  String tasksSeeAll(int count) {
    return 'See all ($count)';
  }

  @override
  String get tasksEmptyOpen => 'No open tasks';

  @override
  String get tasksEmptyHistory => 'Nothing here yet';

  @override
  String get tasksLoadMore => 'Load more';

  @override
  String taskDue(String date) {
    return 'Due $date';
  }

  @override
  String get taskOverdue => 'Overdue';

  @override
  String taskDoneOn(String date) {
    return 'Done on $date';
  }

  @override
  String get taskCancelled => 'Cancelled';

  @override
  String taskCancelledBy(String name) {
    return 'Cancelled by $name';
  }

  @override
  String taskFromCoach(String name) {
    return 'From $name';
  }

  @override
  String get taskMarkedDone => 'Marked as done';

  @override
  String get taskUndo => 'Undo';

  @override
  String get taskReadOnlyNote =>
      'You can tick tasks while your coach relationship is active.';

  @override
  String get tasksPausedBanner =>
      'The relationship with this client is paused; tasks are read-only.';

  @override
  String get taskDialogNewTitle => 'New task';

  @override
  String get taskDialogEditTitle => 'Edit task';

  @override
  String get taskFieldTitle => 'Title';

  @override
  String get taskFieldDescription => 'Description (optional)';

  @override
  String get taskFieldDue => 'Due day (optional)';

  @override
  String get taskCancelAction => 'Cancel task';

  @override
  String get taskCancelConfirm =>
      'Cancel this task? The client will see it as cancelled.';

  @override
  String get taskCancelConfirmYes => 'Cancel task';

  @override
  String get taskCancelConfirmNo => 'Keep';

  @override
  String get error_TOO_MANY_OPEN_TASKS =>
      'This client already has 50 open tasks.';

  @override
  String get error_TASK_NOT_OPEN => 'This task is no longer open.';

  @override
  String get error_DUE_DATE_IN_PAST => 'The due day can\'t be in the past.';

  @override
  String get adminOverview => 'Overview';

  @override
  String get adminCoaches => 'Coaches';

  @override
  String get adminClients => 'Clients';

  @override
  String get adminSignups7 => 'New in the last 7 days';

  @override
  String get adminSignups30 => 'New in the last 30 days';

  @override
  String get adminPending => 'Email not confirmed';

  @override
  String get adminSuspended => 'Suspended';

  @override
  String get adminSignupTitle => 'Coach signup';

  @override
  String get adminSignupBody =>
      'When off, nobody can create a new coach account. Clients can still join by invitation.';

  @override
  String get adminSignupOffConfirm => 'Close coach signup?';

  @override
  String get adminSignupOnConfirm =>
      'Open coach signup? Anyone will be able to create a coach account.';

  @override
  String get adminSignupOffAction => 'Close signup';

  @override
  String get adminSignupOnAction => 'Open signup';

  @override
  String get error_USER_NOT_FOUND => 'This account no longer exists.';

  @override
  String get error_USER_NOT_PENDING =>
      'This email address is already confirmed or the account is suspended.';

  @override
  String get error_TWO_FACTOR_REQUIRED =>
      'Enter the code from your authenticator app.';

  @override
  String get error_INVALID_TWO_FACTOR_CODE =>
      'The code is wrong or was already used.';

  @override
  String get error_TWO_FACTOR_ALREADY_ON => 'Two-factor login is already on.';

  @override
  String get error_TWO_FACTOR_NOT_STARTED =>
      'Start turning on two-factor login again.';

  @override
  String get error_TWO_FACTOR_OFF => 'Two-factor login is off.';

  @override
  String get adminStatusPending => 'Email not confirmed';

  @override
  String get adminStatusActive => 'Active';

  @override
  String get adminStatusSuspended => 'Suspended';

  @override
  String get adminSignedUp => 'Signed up';

  @override
  String get adminLastActive => 'Last active';

  @override
  String get adminNoCoach => 'No coach';

  @override
  String get adminCurrentCoach => 'Current coach';

  @override
  String get adminRole => 'Role';

  @override
  String get adminLanguage => 'Language';

  @override
  String get adminLanguageRo => 'Romanian';

  @override
  String get adminLanguageEn => 'English';

  @override
  String get adminNotConfirmed => 'Not confirmed';

  @override
  String get adminCoachesEmpty => 'No coaches yet';

  @override
  String get adminClientsEmpty => 'No clients yet';

  @override
  String get adminCoachesNoMatch => 'No coaches match these filters';

  @override
  String get adminUsersLoadError => 'Couldn\'t load the accounts.';

  @override
  String get adminSuspend => 'Suspend';

  @override
  String get adminReactivate => 'Reactivate';

  @override
  String adminSuspendTitle(String name) {
    return 'Suspend $name?';
  }

  @override
  String get adminSuspendBody =>
      'They are signed out at once and cannot sign in until you reactivate the account. No data is deleted.';

  @override
  String get adminSuspendCoachBody =>
      'They are signed out at once and cannot sign in until you reactivate the account. Their clients keep their accounts, plans and history, but the coach\'s invitations stop working.';

  @override
  String adminReactivateTitle(String name) {
    return 'Reactivate $name?';
  }

  @override
  String get adminReactivateBody => 'They will be able to sign in again.';

  @override
  String get adminResend => 'Resend confirmation email';

  @override
  String get adminResent => 'Email sent';

  @override
  String adminDeleteTitle(String name) {
    return 'Delete the account of $name?';
  }

  @override
  String get adminDeleteBody =>
      'All of this client\'s data is permanently deleted: profile and health notes, measurements, workouts, meal plans, food diary and chat. They are signed out at once and get an email.';

  @override
  String get adminDeleted => 'Account deleted';

  @override
  String get twoFactorTitle => 'Two-factor login';

  @override
  String get twoFactorAppText =>
      'Enter the 6-digit code from your authenticator app.';

  @override
  String get twoFactorBackupText =>
      'Enter one of your backup codes. Each code works only once.';

  @override
  String get twoFactorAppLabel => 'Code';

  @override
  String get twoFactorBackupLabel => 'Backup code';

  @override
  String get twoFactorSubmit => 'Continue';

  @override
  String get twoFactorUseBackup => 'Use a backup code';

  @override
  String get twoFactorUseApp => 'Use the authenticator app';

  @override
  String get twoFactorBack => 'Back';

  @override
  String get adminSecurity => 'Security';

  @override
  String get adminTwoFactorReminder =>
      'Two-factor login is off. Turn it on, so that your password alone is not enough to sign in.';

  @override
  String get adminTwoFactorReminderAction => 'Go to Security';

  @override
  String get adminTwoFactorBody =>
      'At sign-in you enter, besides your password, a code from an authenticator app on your phone.';

  @override
  String get adminTwoFactorOn => 'On';

  @override
  String get adminTwoFactorOff => 'Off';

  @override
  String adminTwoFactorCodesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count backup codes left',
      one: '1 backup code left',
      zero: 'No backup codes left',
    );
    return '$_temp0';
  }

  @override
  String get adminTwoFactorNoCodes => 'Don\'t have them? Create new ones.';

  @override
  String get adminTwoFactorFewCodes =>
      'Create new backup codes: without your phone, they are the only way to sign in.';

  @override
  String get adminTwoFactorTurnOn => 'Turn on';

  @override
  String get adminTwoFactorTurnOff => 'Turn off';

  @override
  String get adminTwoFactorNewCodes => 'New backup codes';

  @override
  String get adminTwoFactorSetupTitle => 'Turn on two-factor login';

  @override
  String get adminTwoFactorSetupText =>
      'You need an authenticator app on your phone, such as Google Authenticator or Microsoft Authenticator. Enter your password to start.';

  @override
  String get adminTwoFactorScanText =>
      'Scan this QR code with your authenticator app.';

  @override
  String get adminTwoFactorKeyText =>
      'Can\'t scan it? Type this key into the app instead.';

  @override
  String get adminTwoFactorCopyKey => 'Copy key';

  @override
  String get adminTwoFactorSessionsText =>
      'Once it is on, your other devices are signed out.';

  @override
  String get adminTwoFactorCodeHint =>
      'Each code works only once. If you have just used one, wait for a new code.';

  @override
  String get adminTwoFactorCodesTitle => 'Save your backup codes';

  @override
  String get adminTwoFactorCodesText =>
      'If you lose your phone, you can sign in with one of these codes. Each works only once. They won\'t be shown again.';

  @override
  String get adminTwoFactorCopyCodes => 'Copy codes';

  @override
  String get adminTwoFactorSaved => 'I saved these codes';

  @override
  String get adminTwoFactorClose => 'Close';

  @override
  String get adminTwoFactorCodesNotShown =>
      'Two-factor login is on, but this window did not get your backup codes. Close it and choose “New backup codes”.';

  @override
  String get adminTwoFactorNewCodesText =>
      'The current backup codes stop working when you create new ones.';

  @override
  String get adminTwoFactorNewCodesAction => 'Create codes';

  @override
  String get adminTwoFactorNewCodesUnsure =>
      'The new codes may have been created without reaching you, so the old ones may no longer work. Create them again.';

  @override
  String get adminTwoFactorOffTitle => 'Turn off two-factor login?';

  @override
  String get adminTwoFactorOffText =>
      'You will sign in with your password only. Your backup codes stop working.';

  @override
  String get adminTwoFactorMayBeOn =>
      'Two-factor login may already be on. Try again, or close this window and check the page.';

  @override
  String get adminTwoFactorCodesNotSeen =>
      'You may not have seen your current backup codes. Create new ones.';

  @override
  String get adminTwoFactorCopyFailed =>
      'Couldn\'t copy. Copy the text by hand.';

  @override
  String get qrCodeLabel => 'QR code';

  @override
  String get avatar_mini_barbell => 'Mini barbell';

  @override
  String get avatar_dumbbell_buddy => 'Dumbbell buddy';

  @override
  String get avatar_angry_kettlebell => 'Angry kettlebell';

  @override
  String get avatar_barrel_lifter => 'Barrel lifter';

  @override
  String get avatar_happy_plate => 'Happy weight plate';

  @override
  String get avatar_cool_shaker => 'Cool shaker';

  @override
  String get avatar_big_biceps => 'Big biceps';

  @override
  String get avatar_boxing_glove => 'Boxing glove';

  @override
  String get avatar_strong_heart => 'Strong heart';

  @override
  String get avatar_speedy_sneaker => 'Speedy sneaker';

  @override
  String get avatar_sweat_drop => 'Proud sweat drop';

  @override
  String get avatar_full_battery => 'Full battery';

  @override
  String get avatar_coach_whistle => 'Coach whistle';

  @override
  String get avatar_stopwatch => 'Stopwatch';

  @override
  String get avatar_coach_clipboard => 'Coach clipboard';

  @override
  String get avatar_champion_trophy => 'Champion trophy';

  @override
  String get avatar_gym_gorilla => 'Gym gorilla';

  @override
  String get avatar_coach_bear => 'Coach bear';

  @override
  String get avatar_pull_up_cat => 'Pull-up cat';

  @override
  String get avatar_sleepy_sloth => 'Rest-day sloth';

  @override
  String get avatar_avocado_lifter => 'Avocado lifter';

  @override
  String get avatar_power_egg => 'Power egg';

  @override
  String get avatar_buff_broccoli => 'Buff broccoli';

  @override
  String get avatar_cheat_day_donut => 'Cheat-day donut';

  @override
  String get accountSectionTitle => 'Account';

  @override
  String get accountChangeAvatar => 'Change avatar';

  @override
  String get accountChangeName => 'Change name';

  @override
  String get accountChangePassword => 'Change password';

  @override
  String get accountPasswordChanged =>
      'Password changed. You\'ve been signed out on your other devices.';

  @override
  String get currentPasswordLabel => 'Current password';

  @override
  String get avatarPickerTitle => 'Choose an avatar';

  @override
  String get avatarUseInitials => 'Use my initials';

  @override
  String get coachProfileTitle => 'My profile';

  @override
  String get coachOpenProfile => 'Your profile';

  @override
  String get accountChangeEmail => 'Change email';

  @override
  String get accountNewEmail => 'New email';

  @override
  String get accountChangeEmailHint =>
      'We\'ll send a confirmation link to the new address. Your current email stays in use until you open it.';

  @override
  String accountEmailPending(String email) {
    return 'Waiting for confirmation at $email';
  }

  @override
  String get accountEmailLinkSent =>
      'We sent a confirmation link to the new address.';

  @override
  String get confirmingNewEmail => 'Confirming your new email…';

  @override
  String get emailChangedTitle => 'Email changed';

  @override
  String get emailChangedText =>
      'Your new email address is now active. Sign in with it.';

  @override
  String get emailChangedOtherAccountText =>
      'The new email address is now active. Use it the next time you sign in to that account.';

  @override
  String get emailChangeFailedTitle => 'The email wasn\'t changed';

  @override
  String get emailChangeLinkInvalidText =>
      'You can ask for a new link from your profile. If you already confirmed the change, sign in with your new address.';
}
