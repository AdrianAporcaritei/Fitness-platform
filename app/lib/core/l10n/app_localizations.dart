import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ro.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ro'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Ana Fit Lab'**
  String get appName;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// No description provided for @newPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// No description provided for @firstNameLabel.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstNameLabel;

  /// No description provided for @lastNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastNameLabel;

  /// No description provided for @passwordHint.
  ///
  /// In en, this message translates to:
  /// **'10–64 characters'**
  String get passwordHint;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @goToLogin.
  ///
  /// In en, this message translates to:
  /// **'Go to login'**
  String get goToLogin;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go home'**
  String get goHome;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cantReachServer.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server'**
  String get cantReachServer;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginTitle;

  /// No description provided for @loginButton.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get loginButton;

  /// No description provided for @forgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPasswordLink;

  /// No description provided for @newCoachPrompt.
  ///
  /// In en, this message translates to:
  /// **'New coach?'**
  String get newCoachPrompt;

  /// No description provided for @createAccountLink.
  ///
  /// In en, this message translates to:
  /// **'Create an account'**
  String get createAccountLink;

  /// No description provided for @sessionEndedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your session ended. Please sign in again.'**
  String get sessionEndedNotice;

  /// No description provided for @accountSuspendedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended.'**
  String get accountSuspendedNotice;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your coach account'**
  String get registerTitle;

  /// No description provided for @registerButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerButton;

  /// No description provided for @haveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get haveAccountPrompt;

  /// No description provided for @signInLink.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInLink;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'You\'re joining {coachName}\'s coaching'**
  String joinTitle(String coachName);

  /// No description provided for @joinButton.
  ///
  /// In en, this message translates to:
  /// **'Create account and join'**
  String get joinButton;

  /// No description provided for @joinSignedIn.
  ///
  /// In en, this message translates to:
  /// **'You\'re signed in as {email}'**
  String joinSignedIn(String email);

  /// No description provided for @joinSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out to create a new account'**
  String get joinSignOut;

  /// No description provided for @verifyingEmail.
  ///
  /// In en, this message translates to:
  /// **'Confirming your email…'**
  String get verifyingEmail;

  /// No description provided for @emailConfirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email confirmed'**
  String get emailConfirmedTitle;

  /// No description provided for @emailConfirmedText.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready.'**
  String get emailConfirmedText;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotTitle;

  /// No description provided for @forgotText.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link.'**
  String get forgotText;

  /// No description provided for @forgotButton.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get forgotButton;

  /// No description provided for @forgotSent.
  ///
  /// In en, this message translates to:
  /// **'If an account exists for that email, we\'ve sent a link to reset the password.'**
  String get forgotSent;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get resetTitle;

  /// No description provided for @resetButton.
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get resetButton;

  /// No description provided for @roleCoach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get roleCoach;

  /// No description provided for @roleClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get roleClient;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @pendingBanner.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email – we sent a link to {email}'**
  String pendingBanner(String email);

  /// No description provided for @resend.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resend;

  /// No description provided for @resent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get resent;

  /// No description provided for @linkInviteExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'This invite has expired'**
  String get linkInviteExpiredTitle;

  /// No description provided for @linkInviteExpiredText.
  ///
  /// In en, this message translates to:
  /// **'Ask your coach for a new one.'**
  String get linkInviteExpiredText;

  /// No description provided for @linkInviteUsedTitle.
  ///
  /// In en, this message translates to:
  /// **'This invite was already used'**
  String get linkInviteUsedTitle;

  /// No description provided for @linkInviteUsedText.
  ///
  /// In en, this message translates to:
  /// **'If it was you, sign in.'**
  String get linkInviteUsedText;

  /// No description provided for @linkInviteRevokedTitle.
  ///
  /// In en, this message translates to:
  /// **'This invite is no longer valid'**
  String get linkInviteRevokedTitle;

  /// No description provided for @linkInviteRevokedText.
  ///
  /// In en, this message translates to:
  /// **'Ask your coach for a new one.'**
  String get linkInviteRevokedText;

  /// No description provided for @linkInviteNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this invite'**
  String get linkInviteNotFoundTitle;

  /// No description provided for @linkInviteNotFoundText.
  ///
  /// In en, this message translates to:
  /// **'Check the link and try again.'**
  String get linkInviteNotFoundText;

  /// No description provided for @linkCoachUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Your coach isn\'t available right now'**
  String get linkCoachUnavailableTitle;

  /// No description provided for @linkCoachUnavailableText.
  ///
  /// In en, this message translates to:
  /// **'Try again later or contact your coach.'**
  String get linkCoachUnavailableText;

  /// No description provided for @linkVerifyInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'This confirmation link is invalid or has expired'**
  String get linkVerifyInvalidTitle;

  /// No description provided for @linkVerifyAlreadyConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Your email is already confirmed.'**
  String get linkVerifyAlreadyConfirmed;

  /// No description provided for @linkVerifyResendText.
  ///
  /// In en, this message translates to:
  /// **'We can send you a new link.'**
  String get linkVerifyResendText;

  /// No description provided for @linkResetInvalidTitle.
  ///
  /// In en, this message translates to:
  /// **'This reset link is invalid or has expired'**
  String get linkResetInvalidTitle;

  /// No description provided for @linkResetAction.
  ///
  /// In en, this message translates to:
  /// **'Request a new link'**
  String get linkResetAction;

  /// No description provided for @error_UNKNOWN.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get error_UNKNOWN;

  /// No description provided for @error_NETWORK.
  ///
  /// In en, this message translates to:
  /// **'Can\'t reach the server. Check your connection.'**
  String get error_NETWORK;

  /// No description provided for @error_INTERNAL_ERROR.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again later.'**
  String get error_INTERNAL_ERROR;

  /// No description provided for @error_INVALID_CREDENTIALS.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect.'**
  String get error_INVALID_CREDENTIALS;

  /// No description provided for @error_ACCOUNT_SUSPENDED.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended.'**
  String get error_ACCOUNT_SUSPENDED;

  /// No description provided for @error_RATE_LIMITED.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in {minutes} min.'**
  String error_RATE_LIMITED(int minutes);

  /// No description provided for @error_COACH_SIGNUP_CLOSED.
  ///
  /// In en, this message translates to:
  /// **'New coach accounts are closed at the moment. If you are a client, use the invite link from your coach.'**
  String get error_COACH_SIGNUP_CLOSED;

  /// No description provided for @legalTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get legalTerms;

  /// No description provided for @legalPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get legalPrivacy;

  /// No description provided for @legalVersionLine.
  ///
  /// In en, this message translates to:
  /// **'Version of {version}'**
  String legalVersionLine(String version);

  /// No description provided for @consentTerms.
  ///
  /// In en, this message translates to:
  /// **'I accept the terms of use, I have read the privacy policy, and I am at least 18.'**
  String get consentTerms;

  /// No description provided for @consentHealthData.
  ///
  /// In en, this message translates to:
  /// **'I agree that my health data (such as weight, measurements and injuries) is processed and shared with my coach.'**
  String get consentHealthData;

  /// No description provided for @consentMissing.
  ///
  /// In en, this message translates to:
  /// **'Tick the box to continue. Every box shown is needed to use the app.'**
  String get consentMissing;

  /// No description provided for @consentTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you continue'**
  String get consentTitle;

  /// No description provided for @consentIntro.
  ///
  /// In en, this message translates to:
  /// **'Please read our terms and privacy policy and confirm that you agree.'**
  String get consentIntro;

  /// No description provided for @consentContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get consentContinue;

  /// No description provided for @legalSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and consent'**
  String get legalSectionTitle;

  /// No description provided for @legalSectionText.
  ///
  /// In en, this message translates to:
  /// **'You can withdraw your consent for health data at any time. The app can\'t work without this data, so withdrawing means deleting your account below.'**
  String get legalSectionText;

  /// No description provided for @error_CONSENT_REQUIRED.
  ///
  /// In en, this message translates to:
  /// **'Accept the terms and the required consents to continue.'**
  String get error_CONSENT_REQUIRED;

  /// No description provided for @error_CONSENT_OUTDATED.
  ///
  /// In en, this message translates to:
  /// **'The terms have changed. Reload the page and read the new version.'**
  String get error_CONSENT_OUTDATED;

  /// No description provided for @error_EMAIL_TAKEN.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get error_EMAIL_TAKEN;

  /// No description provided for @error_ALREADY_HAS_COACH.
  ///
  /// In en, this message translates to:
  /// **'This account already has a coach.'**
  String get error_ALREADY_HAS_COACH;

  /// No description provided for @error_REQUIRED.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get error_REQUIRED;

  /// No description provided for @error_TOO_LONG.
  ///
  /// In en, this message translates to:
  /// **'Too long'**
  String get error_TOO_LONG;

  /// No description provided for @error_INVALID_EMAIL.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get error_INVALID_EMAIL;

  /// No description provided for @error_PASSWORD_POLICY.
  ///
  /// In en, this message translates to:
  /// **'Use 10–64 characters'**
  String get error_PASSWORD_POLICY;

  /// No description provided for @error_PASSWORDS_DONT_MATCH.
  ///
  /// In en, this message translates to:
  /// **'Passwords don\'t match'**
  String get error_PASSWORDS_DONT_MATCH;

  /// No description provided for @error_INVALID_LOCALE.
  ///
  /// In en, this message translates to:
  /// **'This language is not supported.'**
  String get error_INVALID_LOCALE;

  /// No description provided for @error_INVALID_TIMEZONE.
  ///
  /// In en, this message translates to:
  /// **'This time zone is not supported.'**
  String get error_INVALID_TIMEZONE;

  /// No description provided for @error_INVALID_AVATAR.
  ///
  /// In en, this message translates to:
  /// **'This avatar is not valid.'**
  String get error_INVALID_AVATAR;

  /// No description provided for @error_EMAIL_UNCHANGED.
  ///
  /// In en, this message translates to:
  /// **'This is already your email address.'**
  String get error_EMAIL_UNCHANGED;

  /// No description provided for @error_NO_PENDING_EMAIL_CHANGE.
  ///
  /// In en, this message translates to:
  /// **'There is no email change waiting for confirmation.'**
  String get error_NO_PENDING_EMAIL_CHANGE;

  /// No description provided for @error_INVITE_EXPIRED.
  ///
  /// In en, this message translates to:
  /// **'This invite has expired.'**
  String get error_INVITE_EXPIRED;

  /// No description provided for @error_INVITE_USED.
  ///
  /// In en, this message translates to:
  /// **'This invite was already used.'**
  String get error_INVITE_USED;

  /// No description provided for @error_INVITE_REVOKED.
  ///
  /// In en, this message translates to:
  /// **'This invite is no longer valid.'**
  String get error_INVITE_REVOKED;

  /// No description provided for @error_INVITE_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this invite.'**
  String get error_INVITE_NOT_FOUND;

  /// No description provided for @error_COACH_UNAVAILABLE.
  ///
  /// In en, this message translates to:
  /// **'Your coach isn\'t available right now.'**
  String get error_COACH_UNAVAILABLE;

  /// No description provided for @error_INVALID_TOKEN.
  ///
  /// In en, this message translates to:
  /// **'This link is invalid or has expired.'**
  String get error_INVALID_TOKEN;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get navClients;

  /// No description provided for @navWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get navWorkouts;

  /// No description provided for @navNutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition'**
  String get navNutrition;

  /// No description provided for @nutritionTabRecipes.
  ///
  /// In en, this message translates to:
  /// **'Recipes'**
  String get nutritionTabRecipes;

  /// No description provided for @nutritionTabFoods.
  ///
  /// In en, this message translates to:
  /// **'Foods'**
  String get nutritionTabFoods;

  /// No description provided for @foodsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the foods.'**
  String get foodsLoadError;

  /// No description provided for @navMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @clientNavHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get clientNavHome;

  /// No description provided for @clientNavWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get clientNavWorkouts;

  /// No description provided for @mealsBackToMeals.
  ///
  /// In en, this message translates to:
  /// **'Back to meals'**
  String get mealsBackToMeals;

  /// No description provided for @clientNavMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get clientNavMeals;

  /// No description provided for @clientNavProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get clientNavProgress;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @progressAdd.
  ///
  /// In en, this message translates to:
  /// **'Add measurement'**
  String get progressAdd;

  /// No description provided for @progressEmpty.
  ///
  /// In en, this message translates to:
  /// **'No measurements yet'**
  String get progressEmpty;

  /// No description provided for @progressEmptyRange.
  ///
  /// In en, this message translates to:
  /// **'No measurements in this period'**
  String get progressEmptyRange;

  /// No description provided for @progressNeedTwo.
  ///
  /// In en, this message translates to:
  /// **'Add one more measurement to see a chart'**
  String get progressNeedTwo;

  /// No description provided for @progressMetricWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get progressMetricWeight;

  /// No description provided for @progressMetricBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat'**
  String get progressMetricBodyFat;

  /// No description provided for @progressMetricFatMass.
  ///
  /// In en, this message translates to:
  /// **'Fat mass'**
  String get progressMetricFatMass;

  /// No description provided for @progressMetricMusclePct.
  ///
  /// In en, this message translates to:
  /// **'Muscle mass (%)'**
  String get progressMetricMusclePct;

  /// No description provided for @progressMetricMuscleMass.
  ///
  /// In en, this message translates to:
  /// **'Muscle mass (kg)'**
  String get progressMetricMuscleMass;

  /// No description provided for @progressHistoryMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle mass'**
  String get progressHistoryMuscle;

  /// No description provided for @progressMetricWaist.
  ///
  /// In en, this message translates to:
  /// **'Waist'**
  String get progressMetricWaist;

  /// No description provided for @progressMetricHips.
  ///
  /// In en, this message translates to:
  /// **'Hips'**
  String get progressMetricHips;

  /// No description provided for @progressMetricChest.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get progressMetricChest;

  /// No description provided for @progressMetricArm.
  ///
  /// In en, this message translates to:
  /// **'Arm'**
  String get progressMetricArm;

  /// No description provided for @progressMetricThigh.
  ///
  /// In en, this message translates to:
  /// **'Thigh'**
  String get progressMetricThigh;

  /// No description provided for @progressRange3m.
  ///
  /// In en, this message translates to:
  /// **'3M'**
  String get progressRange3m;

  /// No description provided for @progressRange6m.
  ///
  /// In en, this message translates to:
  /// **'6M'**
  String get progressRange6m;

  /// No description provided for @progressRange1y.
  ///
  /// In en, this message translates to:
  /// **'1Y'**
  String get progressRange1y;

  /// No description provided for @progressRangeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get progressRangeAll;

  /// No description provided for @progressChangeInRange.
  ///
  /// In en, this message translates to:
  /// **'{change} in {range}'**
  String progressChangeInRange(String change, String range);

  /// No description provided for @progressRangeWords3m.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get progressRangeWords3m;

  /// No description provided for @progressRangeWords6m.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get progressRangeWords6m;

  /// No description provided for @progressRangeWords1y.
  ///
  /// In en, this message translates to:
  /// **'1 year'**
  String get progressRangeWords1y;

  /// No description provided for @progressRangeWordsAll.
  ///
  /// In en, this message translates to:
  /// **'total'**
  String get progressRangeWordsAll;

  /// No description provided for @progressBy.
  ///
  /// In en, this message translates to:
  /// **'by {name}'**
  String progressBy(String name);

  /// No description provided for @progressByYou.
  ///
  /// In en, this message translates to:
  /// **'by you'**
  String get progressByYou;

  /// No description provided for @progressByDeleted.
  ///
  /// In en, this message translates to:
  /// **'by a deleted account'**
  String get progressByDeleted;

  /// No description provided for @progressEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get progressEdit;

  /// No description provided for @progressDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get progressDelete;

  /// No description provided for @progressCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressCardTitle;

  /// No description provided for @progressView.
  ///
  /// In en, this message translates to:
  /// **'View progress'**
  String get progressView;

  /// No description provided for @progressLatestWeight.
  ///
  /// In en, this message translates to:
  /// **'{value} · {date}'**
  String progressLatestWeight(String value, String date);

  /// No description provided for @progressSinceFirst.
  ///
  /// In en, this message translates to:
  /// **'{change} since {date}'**
  String progressSinceFirst(String change, String date);

  /// No description provided for @progressLastEntry.
  ///
  /// In en, this message translates to:
  /// **'Last measurement: {date}'**
  String progressLastEntry(String date);

  /// No description provided for @progressDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this measurement?'**
  String get progressDeleteConfirm;

  /// No description provided for @measurementDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get measurementDate;

  /// No description provided for @measurementWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight (kg)'**
  String get measurementWeight;

  /// No description provided for @measurementBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat (%)'**
  String get measurementBodyFat;

  /// No description provided for @measurementBodyComposition.
  ///
  /// In en, this message translates to:
  /// **'Body composition'**
  String get measurementBodyComposition;

  /// No description provided for @measurementFatMass.
  ///
  /// In en, this message translates to:
  /// **'Fat mass (kg)'**
  String get measurementFatMass;

  /// No description provided for @measurementMusclePct.
  ///
  /// In en, this message translates to:
  /// **'Muscle mass (%)'**
  String get measurementMusclePct;

  /// No description provided for @measurementMuscleMass.
  ///
  /// In en, this message translates to:
  /// **'Muscle mass (kg)'**
  String get measurementMuscleMass;

  /// No description provided for @measurementCircumferences.
  ///
  /// In en, this message translates to:
  /// **'Circumferences (cm)'**
  String get measurementCircumferences;

  /// No description provided for @measurementNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get measurementNotes;

  /// No description provided for @measurementNeedValue.
  ///
  /// In en, this message translates to:
  /// **'Enter at least one value'**
  String get measurementNeedValue;

  /// No description provided for @measurementInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get measurementInvalidNumber;

  /// No description provided for @clientNavProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get clientNavProfile;

  /// No description provided for @clientNavMessages.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get clientNavMessages;

  /// No description provided for @openMenu.
  ///
  /// In en, this message translates to:
  /// **'Open menu'**
  String get openMenu;

  /// No description provided for @clientsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clientsTitle;

  /// No description provided for @addClientButton.
  ///
  /// In en, this message translates to:
  /// **'+ Add client'**
  String get addClientButton;

  /// No description provided for @addClientNeedsVerifiedEmail.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email to add clients.'**
  String get addClientNeedsVerifiedEmail;

  /// No description provided for @clientsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or email'**
  String get clientsSearchHint;

  /// No description provided for @clientsStatusAll.
  ///
  /// In en, this message translates to:
  /// **'All statuses'**
  String get clientsStatusAll;

  /// No description provided for @clientsStatusFilter.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get clientsStatusFilter;

  /// No description provided for @clientStatusInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get clientStatusInvited;

  /// No description provided for @clientStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get clientStatusActive;

  /// No description provided for @clientStatusPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get clientStatusPaused;

  /// No description provided for @clientStatusEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get clientStatusEnded;

  /// No description provided for @clientsColumnName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get clientsColumnName;

  /// No description provided for @clientsColumnEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get clientsColumnEmail;

  /// No description provided for @clientsColumnStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get clientsColumnStatus;

  /// No description provided for @clientsColumnInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited on'**
  String get clientsColumnInvited;

  /// No description provided for @clientsInvitationExpires.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String clientsInvitationExpires(String date);

  /// No description provided for @clientsInvitationExpired.
  ///
  /// In en, this message translates to:
  /// **'Invitation expired'**
  String get clientsInvitationExpired;

  /// No description provided for @clientsNoName.
  ///
  /// In en, this message translates to:
  /// **'(no name)'**
  String get clientsNoName;

  /// No description provided for @clientsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No clients yet'**
  String get clientsEmptyTitle;

  /// No description provided for @clientsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Add a client and send them the invitation link. Once they join, they show up here.'**
  String get clientsEmptyBody;

  /// No description provided for @clientsInviteFirst.
  ///
  /// In en, this message translates to:
  /// **'Invite your first client'**
  String get clientsInviteFirst;

  /// No description provided for @clientsNoMatchTitle.
  ///
  /// In en, this message translates to:
  /// **'No clients match these filters'**
  String get clientsNoMatchTitle;

  /// No description provided for @clientsClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clientsClearFilters;

  /// No description provided for @clientsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load your clients.'**
  String get clientsLoadError;

  /// No description provided for @exercisesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the exercises.'**
  String get exercisesLoadError;

  /// No description provided for @clientsRange.
  ///
  /// In en, this message translates to:
  /// **'{from}–{to} of {total}'**
  String clientsRange(int from, int to, int total);

  /// No description provided for @previousPage.
  ///
  /// In en, this message translates to:
  /// **'Previous page'**
  String get previousPage;

  /// No description provided for @nextPage.
  ///
  /// In en, this message translates to:
  /// **'Next page'**
  String get nextPage;

  /// No description provided for @invitationActions.
  ///
  /// In en, this message translates to:
  /// **'Invitation actions'**
  String get invitationActions;

  /// No description provided for @addClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Add client'**
  String get addClientTitle;

  /// No description provided for @addClientIntro.
  ///
  /// In en, this message translates to:
  /// **'We\'ll create a personal invitation link for them. No email is sent – you share the link yourself.'**
  String get addClientIntro;

  /// No description provided for @fullNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullNameLabel;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @createInvitation.
  ///
  /// In en, this message translates to:
  /// **'Create invitation'**
  String get createInvitation;

  /// No description provided for @invitationLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Invitation link for {name}'**
  String invitationLinkTitle(String name);

  /// No description provided for @invitationLinkOnce.
  ///
  /// In en, this message translates to:
  /// **'Copy the link now and send it to your client. You won\'t be able to see it again after closing this window.'**
  String get invitationLinkOnce;

  /// No description provided for @invitationLinkExpires.
  ///
  /// In en, this message translates to:
  /// **'Valid until {date}.'**
  String invitationLinkExpires(String date);

  /// No description provided for @copyLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyLink;

  /// No description provided for @linkCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get linkCopied;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @regenerateLink.
  ///
  /// In en, this message translates to:
  /// **'Regenerate link'**
  String get regenerateLink;

  /// No description provided for @regenerateConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Regenerate the link?'**
  String get regenerateConfirmTitle;

  /// No description provided for @regenerateConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The current link for {name} stops working and a new one, valid for 7 days, is created.'**
  String regenerateConfirmBody(String name);

  /// No description provided for @regenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get regenerate;

  /// No description provided for @cancelInvitation.
  ///
  /// In en, this message translates to:
  /// **'Cancel invitation'**
  String get cancelInvitation;

  /// No description provided for @cancelInvitationConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel the invitation?'**
  String get cancelInvitationConfirmTitle;

  /// No description provided for @cancelInvitationConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'{name} won\'t be able to join with this link anymore.'**
  String cancelInvitationConfirmBody(String name);

  /// No description provided for @keepInvitation.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get keepInvitation;

  /// No description provided for @invitationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Invitation cancelled.'**
  String get invitationCancelled;

  /// No description provided for @error_INVITE_NOT_PENDING.
  ///
  /// In en, this message translates to:
  /// **'This invitation is no longer pending.'**
  String get error_INVITE_NOT_PENDING;

  /// No description provided for @error_INVITE_ALREADY_PENDING.
  ///
  /// In en, this message translates to:
  /// **'You already have a pending invitation for this email.'**
  String get error_INVITE_ALREADY_PENDING;

  /// No description provided for @error_ALREADY_YOUR_CLIENT.
  ///
  /// In en, this message translates to:
  /// **'This person is already your client.'**
  String get error_ALREADY_YOUR_CLIENT;

  /// No description provided for @error_EMAIL_NOT_VERIFIED.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first.'**
  String get error_EMAIL_NOT_VERIFIED;

  /// No description provided for @clientActions.
  ///
  /// In en, this message translates to:
  /// **'Client actions'**
  String get clientActions;

  /// No description provided for @pauseClient.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseClient;

  /// No description provided for @resumeClient.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeClient;

  /// No description provided for @endRelationship.
  ///
  /// In en, this message translates to:
  /// **'End relationship'**
  String get endRelationship;

  /// No description provided for @endRelationshipConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'End the relationship with {name}?'**
  String endRelationshipConfirmTitle(String name);

  /// No description provided for @endRelationshipConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone. You\'ll lose access to this client\'s data, and they will be able to join another coach.'**
  String get endRelationshipConfirmBody;

  /// No description provided for @keepClient.
  ///
  /// In en, this message translates to:
  /// **'Keep client'**
  String get keepClient;

  /// No description provided for @relationshipPaused.
  ///
  /// In en, this message translates to:
  /// **'Relationship with {name} paused.'**
  String relationshipPaused(String name);

  /// No description provided for @relationshipResumed.
  ///
  /// In en, this message translates to:
  /// **'Relationship with {name} resumed.'**
  String relationshipResumed(String name);

  /// No description provided for @relationshipEnded.
  ///
  /// In en, this message translates to:
  /// **'Relationship with {name} ended.'**
  String relationshipEnded(String name);

  /// No description provided for @error_INVALID_RELATIONSHIP_TRANSITION.
  ///
  /// In en, this message translates to:
  /// **'This client\'s status changed in the meantime. The list is up to date now.'**
  String get error_INVALID_RELATIONSHIP_TRANSITION;

  /// No description provided for @error_CLIENT_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This client is no longer linked to you.'**
  String get error_CLIENT_NOT_FOUND;

  /// No description provided for @sex_MALE.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get sex_MALE;

  /// No description provided for @sex_FEMALE.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get sex_FEMALE;

  /// No description provided for @activityLevel_SEDENTARY.
  ///
  /// In en, this message translates to:
  /// **'Sedentary'**
  String get activityLevel_SEDENTARY;

  /// No description provided for @activityLevel_LIGHT.
  ///
  /// In en, this message translates to:
  /// **'Lightly active'**
  String get activityLevel_LIGHT;

  /// No description provided for @activityLevel_MODERATE.
  ///
  /// In en, this message translates to:
  /// **'Moderately active'**
  String get activityLevel_MODERATE;

  /// No description provided for @activityLevel_ACTIVE.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activityLevel_ACTIVE;

  /// No description provided for @activityLevel_VERY_ACTIVE.
  ///
  /// In en, this message translates to:
  /// **'Very active'**
  String get activityLevel_VERY_ACTIVE;

  /// No description provided for @bmrFormula_MIFFLIN_ST_JEOR.
  ///
  /// In en, this message translates to:
  /// **'Mifflin-St Jeor'**
  String get bmrFormula_MIFFLIN_ST_JEOR;

  /// No description provided for @bmrFormula_HARRIS_BENEDICT_ORIGINAL.
  ///
  /// In en, this message translates to:
  /// **'Harris-Benedict (original)'**
  String get bmrFormula_HARRIS_BENEDICT_ORIGINAL;

  /// No description provided for @bmrFormula_HARRIS_BENEDICT_REVISED.
  ///
  /// In en, this message translates to:
  /// **'Harris-Benedict (revised)'**
  String get bmrFormula_HARRIS_BENEDICT_REVISED;

  /// No description provided for @bmrFormula_KATCH_MCARDLE.
  ///
  /// In en, this message translates to:
  /// **'Katch-McArdle'**
  String get bmrFormula_KATCH_MCARDLE;

  /// No description provided for @bmrFormula_CUNNINGHAM.
  ///
  /// In en, this message translates to:
  /// **'Cunningham'**
  String get bmrFormula_CUNNINGHAM;

  /// No description provided for @bmrFormula_SCHOFIELD.
  ///
  /// In en, this message translates to:
  /// **'Schofield'**
  String get bmrFormula_SCHOFIELD;

  /// No description provided for @bmrFormula_OXFORD.
  ///
  /// In en, this message translates to:
  /// **'Oxford'**
  String get bmrFormula_OXFORD;

  /// No description provided for @diet_VEGETARIAN.
  ///
  /// In en, this message translates to:
  /// **'Vegetarian'**
  String get diet_VEGETARIAN;

  /// No description provided for @diet_VEGAN.
  ///
  /// In en, this message translates to:
  /// **'Vegan'**
  String get diet_VEGAN;

  /// No description provided for @diet_PESCATARIAN.
  ///
  /// In en, this message translates to:
  /// **'Pescatarian'**
  String get diet_PESCATARIAN;

  /// No description provided for @healthNoteType_INJURY.
  ///
  /// In en, this message translates to:
  /// **'Injury'**
  String get healthNoteType_INJURY;

  /// No description provided for @healthNoteType_LIMITATION.
  ///
  /// In en, this message translates to:
  /// **'Limitation'**
  String get healthNoteType_LIMITATION;

  /// No description provided for @healthNoteType_OTHER.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get healthNoteType_OTHER;

  /// No description provided for @goalType_WEIGHT_LOSS.
  ///
  /// In en, this message translates to:
  /// **'Weight loss'**
  String get goalType_WEIGHT_LOSS;

  /// No description provided for @goalType_MUSCLE_GAIN.
  ///
  /// In en, this message translates to:
  /// **'Muscle gain'**
  String get goalType_MUSCLE_GAIN;

  /// No description provided for @goalType_MAINTENANCE.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get goalType_MAINTENANCE;

  /// No description provided for @goalType_PERFORMANCE.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get goalType_PERFORMANCE;

  /// No description provided for @goalType_CUSTOM.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get goalType_CUSTOM;

  /// No description provided for @goalUnit_KG.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get goalUnit_KG;

  /// No description provided for @goalUnit_CM.
  ///
  /// In en, this message translates to:
  /// **'cm'**
  String get goalUnit_CM;

  /// No description provided for @goalUnit_PERCENT.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get goalUnit_PERCENT;

  /// No description provided for @goalStatus_ACTIVE.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get goalStatus_ACTIVE;

  /// No description provided for @goalStatus_ACHIEVED.
  ///
  /// In en, this message translates to:
  /// **'Achieved'**
  String get goalStatus_ACHIEVED;

  /// No description provided for @goalStatus_ABANDONED.
  ///
  /// In en, this message translates to:
  /// **'Abandoned'**
  String get goalStatus_ABANDONED;

  /// No description provided for @error_CLIENT_PROFILE_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This client hasn\'t completed their profile yet.'**
  String get error_CLIENT_PROFILE_NOT_FOUND;

  /// No description provided for @error_BMR_FORMULA_COACH_ONLY.
  ///
  /// In en, this message translates to:
  /// **'Only the coach can change the BMR formula.'**
  String get error_BMR_FORMULA_COACH_ONLY;

  /// No description provided for @error_NOT_AUTHOR.
  ///
  /// In en, this message translates to:
  /// **'Only the author can edit this entry.'**
  String get error_NOT_AUTHOR;

  /// No description provided for @error_HEALTH_NOTE_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This health note no longer exists.'**
  String get error_HEALTH_NOTE_NOT_FOUND;

  /// No description provided for @error_GOAL_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This goal no longer exists.'**
  String get error_GOAL_NOT_FOUND;

  /// No description provided for @error_GOAL_CLOSED.
  ///
  /// In en, this message translates to:
  /// **'This goal is already closed and can\'t be changed.'**
  String get error_GOAL_CLOSED;

  /// No description provided for @error_MEASUREMENT_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Measurement not found.'**
  String get error_MEASUREMENT_NOT_FOUND;

  /// No description provided for @error_OUT_OF_RANGE.
  ///
  /// In en, this message translates to:
  /// **'This value is out of the allowed range.'**
  String get error_OUT_OF_RANGE;

  /// No description provided for @error_IN_FUTURE.
  ///
  /// In en, this message translates to:
  /// **'This date can\'t be in the future.'**
  String get error_IN_FUTURE;

  /// No description provided for @error_IN_PAST.
  ///
  /// In en, this message translates to:
  /// **'The date can\'t be in the past.'**
  String get error_IN_PAST;

  /// No description provided for @error_UNIT_INCOMPLETE.
  ///
  /// In en, this message translates to:
  /// **'Enter the target value together with its unit.'**
  String get error_UNIT_INCOMPLETE;

  /// No description provided for @error_DESCRIPTION_REQUIRED.
  ///
  /// In en, this message translates to:
  /// **'Add a description.'**
  String get error_DESCRIPTION_REQUIRED;

  /// No description provided for @error_INVALID_STATUS_TRANSITION.
  ///
  /// In en, this message translates to:
  /// **'This status change isn\'t allowed.'**
  String get error_INVALID_STATUS_TRANSITION;

  /// No description provided for @clientBackToClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clientBackToClients;

  /// No description provided for @clientReadOnlyBadge.
  ///
  /// In en, this message translates to:
  /// **'Read-only'**
  String get clientReadOnlyBadge;

  /// No description provided for @profileSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileSectionTitle;

  /// No description provided for @healthNotesSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Health notes'**
  String get healthNotesSectionTitle;

  /// No description provided for @goalsSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goalsSectionTitle;

  /// No description provided for @profileNotCompleted.
  ///
  /// In en, this message translates to:
  /// **'This client hasn\'t completed their profile yet.'**
  String get profileNotCompleted;

  /// No description provided for @profileNotCompletedOwn.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t completed your profile yet.'**
  String get profileNotCompletedOwn;

  /// No description provided for @completeProfile.
  ///
  /// In en, this message translates to:
  /// **'Complete profile'**
  String get completeProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editProfile;

  /// No description provided for @profileFormTitle.
  ///
  /// In en, this message translates to:
  /// **'Client profile'**
  String get profileFormTitle;

  /// No description provided for @profileFormTitleOwn.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get profileFormTitleOwn;

  /// No description provided for @profileBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get profileBirthDate;

  /// No description provided for @profileSex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get profileSex;

  /// No description provided for @profileHeight.
  ///
  /// In en, this message translates to:
  /// **'Height (cm)'**
  String get profileHeight;

  /// No description provided for @profileActivityLevel.
  ///
  /// In en, this message translates to:
  /// **'Activity level'**
  String get profileActivityLevel;

  /// No description provided for @profileDiet.
  ///
  /// In en, this message translates to:
  /// **'Dietary preference'**
  String get profileDiet;

  /// No description provided for @profileDietNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get profileDietNone;

  /// No description provided for @profileBmrFormula.
  ///
  /// In en, this message translates to:
  /// **'BMR formula'**
  String get profileBmrFormula;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @clearDate.
  ///
  /// In en, this message translates to:
  /// **'Clear date'**
  String get clearDate;

  /// No description provided for @authorLine.
  ///
  /// In en, this message translates to:
  /// **'{name} · {role}'**
  String authorLine(String name, String role);

  /// No description provided for @authorFormerUser.
  ///
  /// In en, this message translates to:
  /// **'Former user'**
  String get authorFormerUser;

  /// No description provided for @addHealthNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get addHealthNote;

  /// No description provided for @healthNotesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No health notes yet.'**
  String get healthNotesEmpty;

  /// No description provided for @healthNoteFormTitleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add health note'**
  String get healthNoteFormTitleAdd;

  /// No description provided for @healthNoteFormTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit health note'**
  String get healthNoteFormTitleEdit;

  /// No description provided for @healthNoteFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get healthNoteFieldType;

  /// No description provided for @healthNoteFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get healthNoteFieldDescription;

  /// No description provided for @healthNoteFieldSince.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get healthNoteFieldSince;

  /// No description provided for @healthNoteSince.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String healthNoteSince(String date);

  /// No description provided for @healthNoteInactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get healthNoteInactive;

  /// No description provided for @healthNoteDeactivate.
  ///
  /// In en, this message translates to:
  /// **'Mark inactive'**
  String get healthNoteDeactivate;

  /// No description provided for @healthNoteReactivate.
  ///
  /// In en, this message translates to:
  /// **'Mark active'**
  String get healthNoteReactivate;

  /// No description provided for @addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get addGoal;

  /// No description provided for @goalsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No goals yet.'**
  String get goalsEmpty;

  /// No description provided for @goalFormTitleAdd.
  ///
  /// In en, this message translates to:
  /// **'Add goal'**
  String get goalFormTitleAdd;

  /// No description provided for @goalFormTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit goal'**
  String get goalFormTitleEdit;

  /// No description provided for @goalFieldType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get goalFieldType;

  /// No description provided for @goalFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get goalFieldDescription;

  /// No description provided for @goalFieldStart.
  ///
  /// In en, this message translates to:
  /// **'Start value'**
  String get goalFieldStart;

  /// No description provided for @goalFieldTarget.
  ///
  /// In en, this message translates to:
  /// **'Target value'**
  String get goalFieldTarget;

  /// No description provided for @goalFieldUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get goalFieldUnit;

  /// No description provided for @goalFieldTargetDate.
  ///
  /// In en, this message translates to:
  /// **'Target date'**
  String get goalFieldTargetDate;

  /// No description provided for @goalUnitNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get goalUnitNone;

  /// No description provided for @goalTargetDate.
  ///
  /// In en, this message translates to:
  /// **'Target date: {date}'**
  String goalTargetDate(String date);

  /// No description provided for @goalMarkAchieved.
  ///
  /// In en, this message translates to:
  /// **'Mark achieved'**
  String get goalMarkAchieved;

  /// No description provided for @goalAbandon.
  ///
  /// In en, this message translates to:
  /// **'Abandon'**
  String get goalAbandon;

  /// No description provided for @goalAchieveConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark this goal as achieved?'**
  String get goalAchieveConfirmTitle;

  /// No description provided for @goalAbandonConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Abandon this goal?'**
  String get goalAbandonConfirmTitle;

  /// No description provided for @goalCloseConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The goal will be closed and can\'t be changed afterwards.'**
  String get goalCloseConfirmBody;

  /// No description provided for @homeCompleteProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Complete your profile'**
  String get homeCompleteProfileTitle;

  /// No description provided for @homeCompleteProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Your coach needs a few details to build your plan.'**
  String get homeCompleteProfileBody;

  /// No description provided for @homeMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get homeMyProfile;

  /// No description provided for @muscle_CHEST.
  ///
  /// In en, this message translates to:
  /// **'Chest'**
  String get muscle_CHEST;

  /// No description provided for @muscle_BACK.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get muscle_BACK;

  /// No description provided for @muscle_SHOULDERS.
  ///
  /// In en, this message translates to:
  /// **'Shoulders'**
  String get muscle_SHOULDERS;

  /// No description provided for @muscle_BICEPS.
  ///
  /// In en, this message translates to:
  /// **'Biceps'**
  String get muscle_BICEPS;

  /// No description provided for @muscle_TRICEPS.
  ///
  /// In en, this message translates to:
  /// **'Triceps'**
  String get muscle_TRICEPS;

  /// No description provided for @muscle_FOREARMS.
  ///
  /// In en, this message translates to:
  /// **'Forearms'**
  String get muscle_FOREARMS;

  /// No description provided for @muscle_ABS.
  ///
  /// In en, this message translates to:
  /// **'Abs'**
  String get muscle_ABS;

  /// No description provided for @muscle_OBLIQUES.
  ///
  /// In en, this message translates to:
  /// **'Obliques'**
  String get muscle_OBLIQUES;

  /// No description provided for @muscle_GLUTES.
  ///
  /// In en, this message translates to:
  /// **'Glutes'**
  String get muscle_GLUTES;

  /// No description provided for @muscle_QUADRICEPS.
  ///
  /// In en, this message translates to:
  /// **'Quadriceps'**
  String get muscle_QUADRICEPS;

  /// No description provided for @muscle_HAMSTRINGS.
  ///
  /// In en, this message translates to:
  /// **'Hamstrings'**
  String get muscle_HAMSTRINGS;

  /// No description provided for @muscle_CALVES.
  ///
  /// In en, this message translates to:
  /// **'Calves'**
  String get muscle_CALVES;

  /// No description provided for @muscle_ADDUCTORS.
  ///
  /// In en, this message translates to:
  /// **'Adductors'**
  String get muscle_ADDUCTORS;

  /// No description provided for @muscle_ABDUCTORS.
  ///
  /// In en, this message translates to:
  /// **'Abductors'**
  String get muscle_ABDUCTORS;

  /// No description provided for @muscle_FULL_BODY.
  ///
  /// In en, this message translates to:
  /// **'Full body'**
  String get muscle_FULL_BODY;

  /// No description provided for @equipment_BARBELL.
  ///
  /// In en, this message translates to:
  /// **'Barbell'**
  String get equipment_BARBELL;

  /// No description provided for @equipment_DUMBBELL.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell'**
  String get equipment_DUMBBELL;

  /// No description provided for @equipment_KETTLEBELL.
  ///
  /// In en, this message translates to:
  /// **'Kettlebell'**
  String get equipment_KETTLEBELL;

  /// No description provided for @equipment_MACHINE.
  ///
  /// In en, this message translates to:
  /// **'Machine'**
  String get equipment_MACHINE;

  /// No description provided for @equipment_CABLE.
  ///
  /// In en, this message translates to:
  /// **'Cable'**
  String get equipment_CABLE;

  /// No description provided for @equipment_BODYWEIGHT.
  ///
  /// In en, this message translates to:
  /// **'Bodyweight'**
  String get equipment_BODYWEIGHT;

  /// No description provided for @equipment_BAND.
  ///
  /// In en, this message translates to:
  /// **'Resistance band'**
  String get equipment_BAND;

  /// No description provided for @equipment_SMITH_MACHINE.
  ///
  /// In en, this message translates to:
  /// **'Smith machine'**
  String get equipment_SMITH_MACHINE;

  /// No description provided for @equipment_EZ_BAR.
  ///
  /// In en, this message translates to:
  /// **'EZ bar'**
  String get equipment_EZ_BAR;

  /// No description provided for @equipment_OTHER.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get equipment_OTHER;

  /// No description provided for @exerciseValueUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get exerciseValueUnknown;

  /// No description provided for @workoutsTabExercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get workoutsTabExercises;

  /// No description provided for @exercisesSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search exercises'**
  String get exercisesSearchHint;

  /// No description provided for @exercisesFilterMuscle.
  ///
  /// In en, this message translates to:
  /// **'Muscle group'**
  String get exercisesFilterMuscle;

  /// No description provided for @exercisesFilterEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get exercisesFilterEquipment;

  /// No description provided for @exercisesFilterAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get exercisesFilterAny;

  /// No description provided for @exercisesScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get exercisesScopeAll;

  /// No description provided for @exercisesScopeGlobal.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get exercisesScopeGlobal;

  /// No description provided for @exercisesScopeMine.
  ///
  /// In en, this message translates to:
  /// **'My exercises'**
  String get exercisesScopeMine;

  /// No description provided for @exercisesNew.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get exercisesNew;

  /// No description provided for @exercisesEmpty.
  ///
  /// In en, this message translates to:
  /// **'You have no exercises yet.'**
  String get exercisesEmpty;

  /// No description provided for @exercisesEmptyFiltered.
  ///
  /// In en, this message translates to:
  /// **'No exercises match your filters.'**
  String get exercisesEmptyFiltered;

  /// No description provided for @exercisesClearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get exercisesClearFilters;

  /// No description provided for @exerciseMineBadge.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get exerciseMineBadge;

  /// No description provided for @exerciseDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get exerciseDuplicate;

  /// No description provided for @exerciseEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get exerciseEdit;

  /// No description provided for @exerciseDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get exerciseDelete;

  /// No description provided for @exerciseDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this exercise?'**
  String get exerciseDeleteConfirmTitle;

  /// No description provided for @exerciseDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'It disappears from your library. Workouts that already use it keep working.'**
  String get exerciseDeleteConfirmBody;

  /// No description provided for @exerciseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Exercise deleted.'**
  String get exerciseDeleted;

  /// No description provided for @exerciseDeletedNote.
  ///
  /// In en, this message translates to:
  /// **'This exercise was deleted. It stays visible here because workouts may still use it.'**
  String get exerciseDeletedNote;

  /// No description provided for @exerciseNotFound.
  ///
  /// In en, this message translates to:
  /// **'This exercise does not exist or is not available to you.'**
  String get exerciseNotFound;

  /// No description provided for @exerciseBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to exercises'**
  String get exerciseBackToList;

  /// No description provided for @exerciseBackToExercise.
  ///
  /// In en, this message translates to:
  /// **'Back to exercise'**
  String get exerciseBackToExercise;

  /// No description provided for @exerciseNoMedia.
  ///
  /// In en, this message translates to:
  /// **'No video or image yet.'**
  String get exerciseNoMedia;

  /// No description provided for @exerciseNoInstructions.
  ///
  /// In en, this message translates to:
  /// **'No instructions yet.'**
  String get exerciseNoInstructions;

  /// No description provided for @exerciseFormNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New exercise'**
  String get exerciseFormNewTitle;

  /// No description provided for @exerciseFormEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit exercise'**
  String get exerciseFormEditTitle;

  /// No description provided for @exerciseFieldName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get exerciseFieldName;

  /// No description provided for @exerciseFieldPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary muscle group'**
  String get exerciseFieldPrimary;

  /// No description provided for @exerciseFieldSecondary.
  ///
  /// In en, this message translates to:
  /// **'Secondary muscle groups'**
  String get exerciseFieldSecondary;

  /// No description provided for @exerciseFieldEquipment.
  ///
  /// In en, this message translates to:
  /// **'Equipment'**
  String get exerciseFieldEquipment;

  /// No description provided for @exerciseEquipmentNone.
  ///
  /// In en, this message translates to:
  /// **'No equipment'**
  String get exerciseEquipmentNone;

  /// No description provided for @exerciseFieldInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions'**
  String get exerciseFieldInstructions;

  /// No description provided for @exerciseSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get exerciseSave;

  /// No description provided for @error_EXERCISE_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This exercise does not exist or is not available to you.'**
  String get error_EXERCISE_NOT_FOUND;

  /// No description provided for @error_EXERCISE_READ_ONLY.
  ///
  /// In en, this message translates to:
  /// **'Library exercises cannot be changed. Duplicate it to make your own copy.'**
  String get error_EXERCISE_READ_ONLY;

  /// No description provided for @error_SECONDARY_INCLUDES_PRIMARY.
  ///
  /// In en, this message translates to:
  /// **'The secondary groups cannot include the primary group.'**
  String get error_SECONDARY_INCLUDES_PRIMARY;

  /// No description provided for @error_DUPLICATE_VALUES.
  ///
  /// In en, this message translates to:
  /// **'Each value can be chosen only once.'**
  String get error_DUPLICATE_VALUES;

  /// No description provided for @workoutsTabWorkouts.
  ///
  /// In en, this message translates to:
  /// **'Workouts'**
  String get workoutsTabWorkouts;

  /// No description provided for @workoutsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search workouts'**
  String get workoutsSearchHint;

  /// No description provided for @workoutsCreate.
  ///
  /// In en, this message translates to:
  /// **'Create workout'**
  String get workoutsCreate;

  /// No description provided for @workoutsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t created a workout yet.'**
  String get workoutsEmptyTitle;

  /// No description provided for @workoutsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Build workouts from scratch; later you can use them as templates for your clients\' plans.'**
  String get workoutsEmptyBody;

  /// No description provided for @workoutsNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No workouts match your search.'**
  String get workoutsNoMatches;

  /// No description provided for @workoutsClearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get workoutsClearSearch;

  /// No description provided for @workoutExerciseCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exercise} other{{count} exercises}}'**
  String workoutExerciseCount(int count);

  /// No description provided for @workoutUpdated.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String workoutUpdated(String date);

  /// No description provided for @workoutDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get workoutDuplicate;

  /// No description provided for @workoutDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get workoutDelete;

  /// No description provided for @workoutDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete workout?'**
  String get workoutDeleteConfirmTitle;

  /// No description provided for @workoutDeleteConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted permanently.'**
  String workoutDeleteConfirmBody(String name);

  /// No description provided for @workoutDeleted.
  ///
  /// In en, this message translates to:
  /// **'Workout deleted.'**
  String get workoutDeleted;

  /// No description provided for @workoutDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Copy created.'**
  String get workoutDuplicated;

  /// No description provided for @workoutNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New workout'**
  String get workoutNewTitle;

  /// No description provided for @workoutFieldName.
  ///
  /// In en, this message translates to:
  /// **'Workout name'**
  String get workoutFieldName;

  /// No description provided for @workoutFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get workoutFieldDescription;

  /// No description provided for @workoutSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get workoutSave;

  /// No description provided for @workoutSaved.
  ///
  /// In en, this message translates to:
  /// **'Workout saved.'**
  String get workoutSaved;

  /// No description provided for @workoutCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get workoutCancel;

  /// No description provided for @workoutExercisesAdded.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No exercises added} =1{1 exercise added} other{{count} exercises added}}'**
  String workoutExercisesAdded(int count);

  /// No description provided for @workoutEmptyEditor.
  ///
  /// In en, this message translates to:
  /// **'Add exercises from the library.'**
  String get workoutEmptyEditor;

  /// No description provided for @workoutAddExercise.
  ///
  /// In en, this message translates to:
  /// **'Add exercise'**
  String get workoutAddExercise;

  /// No description provided for @workoutPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercise library'**
  String get workoutPickerTitle;

  /// No description provided for @workoutPickerLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get workoutPickerLoadMore;

  /// No description provided for @workoutCollapseAll.
  ///
  /// In en, this message translates to:
  /// **'Collapse all'**
  String get workoutCollapseAll;

  /// No description provided for @workoutExpandAll.
  ///
  /// In en, this message translates to:
  /// **'Expand all'**
  String get workoutExpandAll;

  /// No description provided for @workoutRest.
  ///
  /// In en, this message translates to:
  /// **'Rest (s)'**
  String get workoutRest;

  /// No description provided for @workoutCoachNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes for the client'**
  String get workoutCoachNotes;

  /// No description provided for @workoutSetNumber.
  ///
  /// In en, this message translates to:
  /// **'#'**
  String get workoutSetNumber;

  /// No description provided for @workoutSetType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get workoutSetType;

  /// No description provided for @workoutReps.
  ///
  /// In en, this message translates to:
  /// **'Reps'**
  String get workoutReps;

  /// No description provided for @workoutWeight.
  ///
  /// In en, this message translates to:
  /// **'kg'**
  String get workoutWeight;

  /// No description provided for @workoutRpe.
  ///
  /// In en, this message translates to:
  /// **'RPE'**
  String get workoutRpe;

  /// No description provided for @workoutAddSet.
  ///
  /// In en, this message translates to:
  /// **'Add set'**
  String get workoutAddSet;

  /// No description provided for @workoutRemoveSet.
  ///
  /// In en, this message translates to:
  /// **'Remove set'**
  String get workoutRemoveSet;

  /// No description provided for @workoutRemoveExercise.
  ///
  /// In en, this message translates to:
  /// **'Remove exercise'**
  String get workoutRemoveExercise;

  /// No description provided for @workoutGroupWithNext.
  ///
  /// In en, this message translates to:
  /// **'Group with next'**
  String get workoutGroupWithNext;

  /// No description provided for @workoutUngroup.
  ///
  /// In en, this message translates to:
  /// **'Ungroup'**
  String get workoutUngroup;

  /// No description provided for @workoutSuperset.
  ///
  /// In en, this message translates to:
  /// **'Superset'**
  String get workoutSuperset;

  /// No description provided for @workoutSetsSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 set} other{{count} sets}}'**
  String workoutSetsSummary(int count);

  /// No description provided for @workoutExerciseDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get workoutExerciseDeleted;

  /// No description provided for @workoutNotFound.
  ///
  /// In en, this message translates to:
  /// **'Workout not found.'**
  String get workoutNotFound;

  /// No description provided for @workoutBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to workouts'**
  String get workoutBackToList;

  /// No description provided for @workoutDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get workoutDiscardTitle;

  /// No description provided for @workoutDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'Your unsaved changes will be lost.'**
  String get workoutDiscardBody;

  /// No description provided for @workoutDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get workoutDiscard;

  /// No description provided for @workoutKeepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get workoutKeepEditing;

  /// No description provided for @workoutCollapse.
  ///
  /// In en, this message translates to:
  /// **'Collapse'**
  String get workoutCollapse;

  /// No description provided for @workoutExpand.
  ///
  /// In en, this message translates to:
  /// **'Expand'**
  String get workoutExpand;

  /// No description provided for @workoutReorder.
  ///
  /// In en, this message translates to:
  /// **'Drag to reorder'**
  String get workoutReorder;

  /// No description provided for @setType_WARMUP.
  ///
  /// In en, this message translates to:
  /// **'Warm-up'**
  String get setType_WARMUP;

  /// No description provided for @setType_WORKING.
  ///
  /// In en, this message translates to:
  /// **'Working'**
  String get setType_WORKING;

  /// No description provided for @setType_DROP.
  ///
  /// In en, this message translates to:
  /// **'Drop'**
  String get setType_DROP;

  /// No description provided for @setType_FAILURE.
  ///
  /// In en, this message translates to:
  /// **'To failure'**
  String get setType_FAILURE;

  /// No description provided for @error_WORKOUT_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Workout not found.'**
  String get error_WORKOUT_NOT_FOUND;

  /// No description provided for @error_EXERCISE_NOT_AVAILABLE.
  ///
  /// In en, this message translates to:
  /// **'This exercise can\'t be added.'**
  String get error_EXERCISE_NOT_AVAILABLE;

  /// No description provided for @error_SUPERSET_INVALID.
  ///
  /// In en, this message translates to:
  /// **'A superset needs at least two exercises next to each other.'**
  String get error_SUPERSET_INVALID;

  /// No description provided for @error_TOO_MANY.
  ///
  /// In en, this message translates to:
  /// **'Too many items.'**
  String get error_TOO_MANY;

  /// No description provided for @workoutsTabPlans.
  ///
  /// In en, this message translates to:
  /// **'Plans'**
  String get workoutsTabPlans;

  /// No description provided for @plansNew.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get plansNew;

  /// No description provided for @plansSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search plans'**
  String get plansSearchHint;

  /// No description provided for @plansEmpty.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t created a plan yet. Plans arrange your workouts over weeks and can later be assigned to clients.'**
  String get plansEmpty;

  /// No description provided for @plansNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No plans match your search.'**
  String get plansNoMatches;

  /// No description provided for @planSummary.
  ///
  /// In en, this message translates to:
  /// **'{weeks, plural, =1{1 week} other{{weeks} weeks}} · {count, plural, =1{1 workout} other{{count} workouts}}'**
  String planSummary(int weeks, int count);

  /// No description provided for @planName.
  ///
  /// In en, this message translates to:
  /// **'Plan name'**
  String get planName;

  /// No description provided for @planDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get planDescription;

  /// No description provided for @planDetailsTitleNew.
  ///
  /// In en, this message translates to:
  /// **'New plan'**
  String get planDetailsTitleNew;

  /// No description provided for @planDetailsTitleEdit.
  ///
  /// In en, this message translates to:
  /// **'Plan details'**
  String get planDetailsTitleEdit;

  /// No description provided for @planEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get planEditDetails;

  /// No description provided for @planDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete plan?'**
  String get planDeleteTitle;

  /// No description provided for @planDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" and all its workouts will be deleted.'**
  String planDeleteBody(String name);

  /// No description provided for @planDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Plan duplicated'**
  String get planDuplicated;

  /// No description provided for @planDeleted.
  ///
  /// In en, this message translates to:
  /// **'Plan deleted'**
  String get planDeleted;

  /// No description provided for @planWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Week {n}'**
  String planWeekTitle(int n);

  /// No description provided for @planAddWeek.
  ///
  /// In en, this message translates to:
  /// **'Add week'**
  String get planAddWeek;

  /// No description provided for @planDuplicateWeek.
  ///
  /// In en, this message translates to:
  /// **'Duplicate week'**
  String get planDuplicateWeek;

  /// No description provided for @planDeleteWeek.
  ///
  /// In en, this message translates to:
  /// **'Delete week'**
  String get planDeleteWeek;

  /// No description provided for @planDeleteWeekTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete week {n}?'**
  String planDeleteWeekTitle(int n);

  /// No description provided for @planDeleteWeekBody.
  ///
  /// In en, this message translates to:
  /// **'Its workouts will be deleted and later weeks move up.'**
  String get planDeleteWeekBody;

  /// No description provided for @planAddWorkout.
  ///
  /// In en, this message translates to:
  /// **'Add workout'**
  String get planAddWorkout;

  /// No description provided for @planMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get planMoveTo;

  /// No description provided for @planMove.
  ///
  /// In en, this message translates to:
  /// **'Move'**
  String get planMove;

  /// No description provided for @planRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get planRemove;

  /// No description provided for @planRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove workout?'**
  String get planRemoveTitle;

  /// No description provided for @planRemoveBody.
  ///
  /// In en, this message translates to:
  /// **'Changes made to this copy will be lost.'**
  String get planRemoveBody;

  /// No description provided for @planEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add workouts with +.'**
  String get planEmptyHint;

  /// No description provided for @planWeekDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Week {week}, {weekday}'**
  String planWeekDayLabel(int week, String weekday);

  /// No description provided for @planBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to plans'**
  String get planBackToList;

  /// No description provided for @planBackToPlan.
  ///
  /// In en, this message translates to:
  /// **'Back to plan'**
  String get planBackToPlan;

  /// No description provided for @planKindTemplates.
  ///
  /// In en, this message translates to:
  /// **'Templates'**
  String get planKindTemplates;

  /// No description provided for @planKindClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get planKindClients;

  /// No description provided for @planPhaseUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get planPhaseUpcoming;

  /// No description provided for @planPhaseCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get planPhaseCurrent;

  /// No description provided for @planPhaseFinished.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get planPhaseFinished;

  /// No description provided for @planPhaseEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get planPhaseEnded;

  /// No description provided for @planPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get planPaused;

  /// No description provided for @planAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign to client'**
  String get planAssign;

  /// No description provided for @planAssignTitle.
  ///
  /// In en, this message translates to:
  /// **'Assign \"{name}\"'**
  String planAssignTitle(String name);

  /// No description provided for @planStartDate.
  ///
  /// In en, this message translates to:
  /// **'Start (Monday)'**
  String get planStartDate;

  /// No description provided for @planEndsOn.
  ///
  /// In en, this message translates to:
  /// **'Ends {date}'**
  String planEndsOn(String date);

  /// No description provided for @planOverlapWarning.
  ///
  /// In en, this message translates to:
  /// **'This client already has a plan in these weeks: {names}'**
  String planOverlapWarning(String names);

  /// No description provided for @planHasHistory.
  ///
  /// In en, this message translates to:
  /// **'This plan has completed workouts; end it instead.'**
  String get planHasHistory;

  /// No description provided for @planClientFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All clients'**
  String get planClientFilterAll;

  /// No description provided for @error_PLAN_DAY_FULL.
  ///
  /// In en, this message translates to:
  /// **'This day already has 5 workouts.'**
  String get error_PLAN_DAY_FULL;

  /// No description provided for @error_PLAN_MAX_WEEKS.
  ///
  /// In en, this message translates to:
  /// **'A plan can have at most 52 weeks.'**
  String get error_PLAN_MAX_WEEKS;

  /// No description provided for @error_PLAN_LAST_WEEK.
  ///
  /// In en, this message translates to:
  /// **'A plan needs at least one week.'**
  String get error_PLAN_LAST_WEEK;

  /// No description provided for @error_WORKOUT_PLAN_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This plan no longer exists.'**
  String get error_WORKOUT_PLAN_NOT_FOUND;

  /// No description provided for @error_PLAN_ENDED.
  ///
  /// In en, this message translates to:
  /// **'This plan has ended and can no longer be changed.'**
  String get error_PLAN_ENDED;

  /// No description provided for @error_WORKOUT_NOT_PLANNED.
  ///
  /// In en, this message translates to:
  /// **'The client already started or finished this workout, so it can\'t be changed.'**
  String get error_WORKOUT_NOT_PLANNED;

  /// No description provided for @error_PLAN_NOT_TEMPLATE.
  ///
  /// In en, this message translates to:
  /// **'Only templates can be assigned or duplicated.'**
  String get error_PLAN_NOT_TEMPLATE;

  /// No description provided for @workoutsTabCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get workoutsTabCalendar;

  /// No description provided for @calendarToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// No description provided for @calendarWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get calendarWeek;

  /// No description provided for @calendarMonth.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get calendarMonth;

  /// No description provided for @calendarPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get calendarPrevious;

  /// No description provided for @calendarNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get calendarNext;

  /// No description provided for @calendarLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the calendar.'**
  String get calendarLoadError;

  /// No description provided for @calendarMore.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String calendarMore(int count);

  /// No description provided for @calendarAnyTime.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get calendarAnyTime;

  /// No description provided for @calendarPreviousDay.
  ///
  /// In en, this message translates to:
  /// **'Previous day'**
  String get calendarPreviousDay;

  /// No description provided for @calendarNextDay.
  ///
  /// In en, this message translates to:
  /// **'Next day'**
  String get calendarNextDay;

  /// No description provided for @calendarPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get calendarPaused;

  /// No description provided for @calendarEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'No workouts booked in this period.'**
  String get calendarEmptyHint;

  /// No description provided for @calendarNoClients.
  ///
  /// In en, this message translates to:
  /// **'Add a client to start booking workouts.'**
  String get calendarNoClients;

  /// No description provided for @workoutStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get workoutStatusInProgress;

  /// No description provided for @workoutStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get workoutStatusCompleted;

  /// No description provided for @workoutStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get workoutStatusSkipped;

  /// No description provided for @calendarBook.
  ///
  /// In en, this message translates to:
  /// **'Book workout'**
  String get calendarBook;

  /// No description provided for @calendarAllClients.
  ///
  /// In en, this message translates to:
  /// **'All clients'**
  String get calendarAllClients;

  /// No description provided for @bookClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get bookClient;

  /// No description provided for @bookDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get bookDate;

  /// No description provided for @bookWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get bookWorkout;

  /// No description provided for @bookSubmit.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get bookSubmit;

  /// No description provided for @bookEmptyLibrary.
  ///
  /// In en, this message translates to:
  /// **'Your workout library is empty.'**
  String get bookEmptyLibrary;

  /// No description provided for @bookCreateWorkout.
  ///
  /// In en, this message translates to:
  /// **'Create workout'**
  String get bookCreateWorkout;

  /// No description provided for @bookSetTime.
  ///
  /// In en, this message translates to:
  /// **'Set a time'**
  String get bookSetTime;

  /// No description provided for @bookStartTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get bookStartTime;

  /// No description provided for @bookDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get bookDuration;

  /// No description provided for @bookDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String bookDurationMinutes(int minutes);

  /// No description provided for @bookEndsAfterMidnight.
  ///
  /// In en, this message translates to:
  /// **'Ends after midnight.'**
  String get bookEndsAfterMidnight;

  /// No description provided for @bookDoneAt.
  ///
  /// In en, this message translates to:
  /// **'Booked {workout} for {client} on {date} at {time}'**
  String bookDoneAt(String workout, String client, String date, String time);

  /// No description provided for @bookDone.
  ///
  /// In en, this message translates to:
  /// **'Booked {workout} for {client} on {date}'**
  String bookDone(String workout, String client, String date);

  /// No description provided for @bookOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get bookOpen;

  /// No description provided for @bookClientGone.
  ///
  /// In en, this message translates to:
  /// **'This client can no longer be booked.'**
  String get bookClientGone;

  /// No description provided for @bookingDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete booking'**
  String get bookingDelete;

  /// No description provided for @bookingDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {workout} from {client}\'s calendar on {date}?'**
  String bookingDeleteConfirm(String workout, String client, String date);

  /// No description provided for @bookingDeleted.
  ///
  /// In en, this message translates to:
  /// **'Booking deleted.'**
  String get bookingDeleted;

  /// No description provided for @bookingCompletedBanner.
  ///
  /// In en, this message translates to:
  /// **'Completed workouts can\'t be changed.'**
  String get bookingCompletedBanner;

  /// No description provided for @bookingSkippedBanner.
  ///
  /// In en, this message translates to:
  /// **'The client skipped this workout.'**
  String get bookingSkippedBanner;

  /// No description provided for @bookingInProgressBanner.
  ///
  /// In en, this message translates to:
  /// **'The client is doing this workout now.'**
  String get bookingInProgressBanner;

  /// No description provided for @bookingPausedBanner.
  ///
  /// In en, this message translates to:
  /// **'This client is paused: the booking is read-only.'**
  String get bookingPausedBanner;

  /// No description provided for @bookingGone.
  ///
  /// In en, this message translates to:
  /// **'This booking can no longer be edited.'**
  String get bookingGone;

  /// No description provided for @bookingChangeDate.
  ///
  /// In en, this message translates to:
  /// **'Change date'**
  String get bookingChangeDate;

  /// No description provided for @bookingBackToCalendar.
  ///
  /// In en, this message translates to:
  /// **'Back to calendar'**
  String get bookingBackToCalendar;

  /// No description provided for @bookingTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get bookingTimeLabel;

  /// No description provided for @bookingClientTime.
  ///
  /// In en, this message translates to:
  /// **'client time ({zone})'**
  String bookingClientTime(String zone);

  /// No description provided for @planChangeStart.
  ///
  /// In en, this message translates to:
  /// **'Change start…'**
  String get planChangeStart;

  /// No description provided for @planEnd.
  ///
  /// In en, this message translates to:
  /// **'End plan…'**
  String get planEnd;

  /// No description provided for @planEndTitle.
  ///
  /// In en, this message translates to:
  /// **'End plan?'**
  String get planEndTitle;

  /// No description provided for @planEndAction.
  ///
  /// In en, this message translates to:
  /// **'End plan'**
  String get planEndAction;

  /// No description provided for @planEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'Planned workouts from today on will be removed.'**
  String get planEndConfirm;

  /// No description provided for @planDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete plan…'**
  String get planDelete;

  /// No description provided for @planEndedBanner.
  ///
  /// In en, this message translates to:
  /// **'This plan has ended and can no longer be changed.'**
  String get planEndedBanner;

  /// No description provided for @planPausedBanner.
  ///
  /// In en, this message translates to:
  /// **'The relationship with this client is paused; the plan is read-only.'**
  String get planPausedBanner;

  /// No description provided for @planWeekDates.
  ///
  /// In en, this message translates to:
  /// **'Week {n} · {range}'**
  String planWeekDates(int n, String range);

  /// No description provided for @bookingDateOutOfPlan.
  ///
  /// In en, this message translates to:
  /// **'Pick a day inside the plan'**
  String get bookingDateOutOfPlan;

  /// No description provided for @bookingFromPlan.
  ///
  /// In en, this message translates to:
  /// **'From plan {name}'**
  String bookingFromPlan(String name);

  /// No description provided for @error_WORKOUT_SET_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Set not found.'**
  String get error_WORKOUT_SET_NOT_FOUND;

  /// No description provided for @error_RELATIONSHIP_NOT_ACTIVE.
  ///
  /// In en, this message translates to:
  /// **'Your coaching relationship is not active, so this can\'t be changed right now.'**
  String get error_RELATIONSHIP_NOT_ACTIVE;

  /// No description provided for @error_WORKOUT_STATUS_CONFLICT.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t possible for the workout in its current state. Refresh and try again.'**
  String get error_WORKOUT_STATUS_CONFLICT;

  /// No description provided for @error_WORKOUT_NOT_STARTED_YET.
  ///
  /// In en, this message translates to:
  /// **'This workout is scheduled for a later day.'**
  String get error_WORKOUT_NOT_STARTED_YET;

  /// No description provided for @error_ANOTHER_WORKOUT_IN_PROGRESS.
  ///
  /// In en, this message translates to:
  /// **'You already have a workout in progress. Finish or cancel it first.'**
  String get error_ANOTHER_WORKOUT_IN_PROGRESS;

  /// No description provided for @error_SETS_LOGGED.
  ///
  /// In en, this message translates to:
  /// **'You already logged sets, so the workout can\'t be cancelled. Finish it instead.'**
  String get error_SETS_LOGGED;

  /// No description provided for @error_NO_SETS_LOGGED.
  ///
  /// In en, this message translates to:
  /// **'Log at least one set before finishing the workout.'**
  String get error_NO_SETS_LOGGED;

  /// No description provided for @error_ALREADY_RATED.
  ///
  /// In en, this message translates to:
  /// **'You already rated this workout.'**
  String get error_ALREADY_RATED;

  /// No description provided for @clientHomeInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get clientHomeInProgress;

  /// No description provided for @clientContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get clientContinue;

  /// No description provided for @clientSetsProgress.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} sets'**
  String clientSetsProgress(int done, int total);

  /// No description provided for @clientToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get clientToday;

  /// No description provided for @clientMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get clientMissed;

  /// No description provided for @clientStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get clientStart;

  /// No description provided for @clientDoItNow.
  ///
  /// In en, this message translates to:
  /// **'Do it now'**
  String get clientDoItNow;

  /// No description provided for @clientSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get clientSkip;

  /// No description provided for @clientView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get clientView;

  /// No description provided for @clientNothingToday.
  ///
  /// In en, this message translates to:
  /// **'No workout today. Rest well!'**
  String get clientNothingToday;

  /// No description provided for @clientNotActiveBanner.
  ///
  /// In en, this message translates to:
  /// **'Your coaching is paused or ended, so your workouts are view-only.'**
  String get clientNotActiveBanner;

  /// No description provided for @clientUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get clientUpcoming;

  /// No description provided for @clientHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get clientHistory;

  /// No description provided for @clientSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Skip this workout?'**
  String get clientSkipTitle;

  /// No description provided for @clientSkipReason.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get clientSkipReason;

  /// No description provided for @workoutStatusMissed.
  ///
  /// In en, this message translates to:
  /// **'Missed'**
  String get workoutStatusMissed;

  /// No description provided for @clientFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get clientFinish;

  /// No description provided for @clientCancelWorkout.
  ///
  /// In en, this message translates to:
  /// **'Cancel workout'**
  String get clientCancelWorkout;

  /// No description provided for @clientRest.
  ///
  /// In en, this message translates to:
  /// **'Rest {seconds} s'**
  String clientRest(int seconds);

  /// No description provided for @clientLastTime.
  ///
  /// In en, this message translates to:
  /// **'Last time: {sets}'**
  String clientLastTime(String sets);

  /// No description provided for @clientEffort.
  ///
  /// In en, this message translates to:
  /// **'How hard was it? (1–10)'**
  String get clientEffort;

  /// No description provided for @clientRating.
  ///
  /// In en, this message translates to:
  /// **'Rate this workout'**
  String get clientRating;

  /// No description provided for @clientComment.
  ///
  /// In en, this message translates to:
  /// **'Note for your coach (optional)'**
  String get clientComment;

  /// No description provided for @clientFinishNoSets.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t ticked any set. Skip the workout instead?'**
  String get clientFinishNoSets;

  /// No description provided for @clientRate.
  ///
  /// In en, this message translates to:
  /// **'Rate'**
  String get clientRate;

  /// No description provided for @resultsNotDone.
  ///
  /// In en, this message translates to:
  /// **'Not done'**
  String get resultsNotDone;

  /// No description provided for @resultsSkipReason.
  ///
  /// In en, this message translates to:
  /// **'Skip reason'**
  String get resultsSkipReason;

  /// No description provided for @resultsNote.
  ///
  /// In en, this message translates to:
  /// **'Client note'**
  String get resultsNote;

  /// No description provided for @resultsEffort.
  ///
  /// In en, this message translates to:
  /// **'Effort {value}/10'**
  String resultsEffort(int value);

  /// No description provided for @clientFutureWorkout.
  ///
  /// In en, this message translates to:
  /// **'You can start this workout on its day.'**
  String get clientFutureWorkout;

  /// No description provided for @myFoodsTitle.
  ///
  /// In en, this message translates to:
  /// **'My foods'**
  String get myFoodsTitle;

  /// No description provided for @foodNew.
  ///
  /// In en, this message translates to:
  /// **'New food'**
  String get foodNew;

  /// No description provided for @foodEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit food'**
  String get foodEdit;

  /// No description provided for @foodName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get foodName;

  /// No description provided for @foodPer100g.
  ///
  /// In en, this message translates to:
  /// **'per 100 g'**
  String get foodPer100g;

  /// No description provided for @foodKcal.
  ///
  /// In en, this message translates to:
  /// **'Calories (kcal)'**
  String get foodKcal;

  /// No description provided for @foodProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein (g)'**
  String get foodProtein;

  /// No description provided for @foodCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs (g)'**
  String get foodCarbs;

  /// No description provided for @foodFat.
  ///
  /// In en, this message translates to:
  /// **'Fat (g)'**
  String get foodFat;

  /// No description provided for @foodFibre.
  ///
  /// In en, this message translates to:
  /// **'Fibre (g, optional)'**
  String get foodFibre;

  /// No description provided for @foodPortion.
  ///
  /// In en, this message translates to:
  /// **'Portion (optional)'**
  String get foodPortion;

  /// No description provided for @foodPortionName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get foodPortionName;

  /// No description provided for @foodPortionHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. bar, egg, slice'**
  String get foodPortionHint;

  /// No description provided for @foodPortionGrams.
  ///
  /// In en, this message translates to:
  /// **'Grams'**
  String get foodPortionGrams;

  /// No description provided for @foodDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete food'**
  String get foodDelete;

  /// No description provided for @foodDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String foodDeleteConfirm(String name);

  /// No description provided for @foodOwnerCoach.
  ///
  /// In en, this message translates to:
  /// **'Coach'**
  String get foodOwnerCoach;

  /// No description provided for @foodOwnerClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get foodOwnerClient;

  /// No description provided for @foodOwnerLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get foodOwnerLibrary;

  /// No description provided for @foodScopeAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get foodScopeAll;

  /// No description provided for @foodScopeMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get foodScopeMine;

  /// No description provided for @foodScopeLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get foodScopeLibrary;

  /// No description provided for @foodCopyToMine.
  ///
  /// In en, this message translates to:
  /// **'Copy to my foods'**
  String get foodCopyToMine;

  /// No description provided for @foodCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to your foods'**
  String get foodCopied;

  /// No description provided for @foodSearch.
  ///
  /// In en, this message translates to:
  /// **'Search foods'**
  String get foodSearch;

  /// No description provided for @foodPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a food'**
  String get foodPickerTitle;

  /// No description provided for @foodsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No foods yet. Add the foods you use most.'**
  String get foodsEmpty;

  /// No description provided for @foodsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No food matches your search.'**
  String get foodsNoMatch;

  /// No description provided for @macroP.
  ///
  /// In en, this message translates to:
  /// **'P'**
  String get macroP;

  /// No description provided for @macroC.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get macroC;

  /// No description provided for @macroF.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get macroF;

  /// No description provided for @macroFib.
  ///
  /// In en, this message translates to:
  /// **'Fib'**
  String get macroFib;

  /// No description provided for @error_FOOD_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Food not found.'**
  String get error_FOOD_NOT_FOUND;

  /// No description provided for @error_FOOD_IN_USE.
  ///
  /// In en, this message translates to:
  /// **'This food is used in a meal plan, so it can\'t be deleted.'**
  String get error_FOOD_IN_USE;

  /// No description provided for @error_MACROS_OVER_100.
  ///
  /// In en, this message translates to:
  /// **'Protein, carbs and fat together can\'t exceed 100 g per 100 g.'**
  String get error_MACROS_OVER_100;

  /// No description provided for @recipeNew.
  ///
  /// In en, this message translates to:
  /// **'New recipe'**
  String get recipeNew;

  /// No description provided for @recipePickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a recipe'**
  String get recipePickerTitle;

  /// No description provided for @recipeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search recipes'**
  String get recipeSearch;

  /// No description provided for @recipeShared.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get recipeShared;

  /// No description provided for @recipeServingsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 serving} other{{count} servings}}'**
  String recipeServingsCount(int count);

  /// No description provided for @recipeKcalPerServing.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal per serving'**
  String recipeKcalPerServing(String kcal);

  /// No description provided for @recipeDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete recipe'**
  String get recipeDelete;

  /// No description provided for @recipeDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {title}?'**
  String recipeDeleteConfirm(String title);

  /// No description provided for @recipesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No recipes yet. Build one from your foods and the library.'**
  String get recipesEmpty;

  /// No description provided for @recipesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No recipe matches your search.'**
  String get recipesNoMatch;

  /// No description provided for @recipesLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the recipes.'**
  String get recipesLoadError;

  /// No description provided for @error_RECIPE_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Recipe not found.'**
  String get error_RECIPE_NOT_FOUND;

  /// No description provided for @error_FOOD_NOT_ALLOWED.
  ///
  /// In en, this message translates to:
  /// **'This food can\'t be used here.'**
  String get error_FOOD_NOT_ALLOWED;

  /// No description provided for @error_ONE_AMOUNT.
  ///
  /// In en, this message translates to:
  /// **'Enter grams or portions, not both.'**
  String get error_ONE_AMOUNT;

  /// No description provided for @error_NO_PORTION.
  ///
  /// In en, this message translates to:
  /// **'This food has no portion; enter grams.'**
  String get error_NO_PORTION;

  /// No description provided for @recipeEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit recipe'**
  String get recipeEdit;

  /// No description provided for @recipeTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get recipeTitle;

  /// No description provided for @recipeServings.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get recipeServings;

  /// No description provided for @recipePrepMinutes.
  ///
  /// In en, this message translates to:
  /// **'Prep (min)'**
  String get recipePrepMinutes;

  /// No description provided for @recipeCookMinutes.
  ///
  /// In en, this message translates to:
  /// **'Cooking (min)'**
  String get recipeCookMinutes;

  /// No description provided for @recipeDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get recipeDescription;

  /// No description provided for @recipeInstructions.
  ///
  /// In en, this message translates to:
  /// **'Instructions (optional)'**
  String get recipeInstructions;

  /// No description provided for @recipeSharedSwitch.
  ///
  /// In en, this message translates to:
  /// **'Visible to my clients'**
  String get recipeSharedSwitch;

  /// No description provided for @recipeIngredients.
  ///
  /// In en, this message translates to:
  /// **'Ingredients'**
  String get recipeIngredients;

  /// No description provided for @recipeAddIngredient.
  ///
  /// In en, this message translates to:
  /// **'Add ingredient'**
  String get recipeAddIngredient;

  /// No description provided for @recipePerServing.
  ///
  /// In en, this message translates to:
  /// **'Per serving'**
  String get recipePerServing;

  /// No description provided for @recipeTotalsOnSave.
  ///
  /// In en, this message translates to:
  /// **'Totals are calculated when you save.'**
  String get recipeTotalsOnSave;

  /// No description provided for @recipeFoodDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted food'**
  String get recipeFoodDeleted;

  /// No description provided for @recipeSaved.
  ///
  /// In en, this message translates to:
  /// **'Recipe saved'**
  String get recipeSaved;

  /// No description provided for @recipeRemoveIngredient.
  ///
  /// In en, this message translates to:
  /// **'Remove ingredient'**
  String get recipeRemoveIngredient;

  /// No description provided for @recipeMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get recipeMoveUp;

  /// No description provided for @recipeMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get recipeMoveDown;

  /// No description provided for @recipeNoIngredients.
  ///
  /// In en, this message translates to:
  /// **'Add at least one ingredient.'**
  String get recipeNoIngredients;

  /// No description provided for @recipeBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to recipes'**
  String get recipeBackToList;

  /// No description provided for @nutritionTabMealPlans.
  ///
  /// In en, this message translates to:
  /// **'Meal plans'**
  String get nutritionTabMealPlans;

  /// No description provided for @mealPlanNew.
  ///
  /// In en, this message translates to:
  /// **'New meal plan'**
  String get mealPlanNew;

  /// No description provided for @mealPlanSearch.
  ///
  /// In en, this message translates to:
  /// **'Search meal plans'**
  String get mealPlanSearch;

  /// No description provided for @mealPlanName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get mealPlanName;

  /// No description provided for @mealPlanDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get mealPlanDescription;

  /// No description provided for @mealPlanCycleDays.
  ///
  /// In en, this message translates to:
  /// **'Cycle length'**
  String get mealPlanCycleDays;

  /// No description provided for @mealPlanDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String mealPlanDaysCount(num count);

  /// No description provided for @mealPlanDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get mealPlanDuplicate;

  /// No description provided for @mealPlanDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Copy created'**
  String get mealPlanDuplicated;

  /// No description provided for @mealPlanDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete meal plan'**
  String get mealPlanDelete;

  /// No description provided for @mealPlanDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String mealPlanDeleteConfirm(String name);

  /// No description provided for @mealPlansEmpty.
  ///
  /// In en, this message translates to:
  /// **'No meal plans yet. Create a template and assign it to clients later.'**
  String get mealPlansEmpty;

  /// No description provided for @mealPlansNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No meal plan matches your search.'**
  String get mealPlansNoMatch;

  /// No description provided for @mealPlansLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the meal plans.'**
  String get mealPlansLoadError;

  /// No description provided for @mealTypeBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get mealTypeBreakfast;

  /// No description provided for @mealTypeLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get mealTypeLunch;

  /// No description provided for @mealTypeDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get mealTypeDinner;

  /// No description provided for @mealTypeSnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get mealTypeSnack;

  /// No description provided for @error_MEAL_PLAN_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Meal plan not found.'**
  String get error_MEAL_PLAN_NOT_FOUND;

  /// No description provided for @error_MEAL_PLAN_MAX_DAYS.
  ///
  /// In en, this message translates to:
  /// **'A meal plan can have at most 14 days.'**
  String get error_MEAL_PLAN_MAX_DAYS;

  /// No description provided for @error_MEAL_PLAN_LAST_DAY.
  ///
  /// In en, this message translates to:
  /// **'A meal plan needs at least one day.'**
  String get error_MEAL_PLAN_LAST_DAY;

  /// No description provided for @error_RECIPE_NOT_ALLOWED.
  ///
  /// In en, this message translates to:
  /// **'This recipe can\'t be used here.'**
  String get error_RECIPE_NOT_ALLOWED;

  /// No description provided for @error_NOT_ALLOWED.
  ///
  /// In en, this message translates to:
  /// **'This field isn\'t allowed here.'**
  String get error_NOT_ALLOWED;

  /// No description provided for @error_MEAL_PLAN_OVERLAP.
  ///
  /// In en, this message translates to:
  /// **'The client already has a meal plan on some of these days.'**
  String get error_MEAL_PLAN_OVERLAP;

  /// No description provided for @error_MEAL_DAY_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'There is no meal plan for this day.'**
  String get error_MEAL_DAY_NOT_FOUND;

  /// No description provided for @error_PLAN_STARTED.
  ///
  /// In en, this message translates to:
  /// **'This plan has already started. End it instead.'**
  String get error_PLAN_STARTED;

  /// No description provided for @error_PLAN_NOT_STARTED.
  ///
  /// In en, this message translates to:
  /// **'This plan hasn\'t started yet. Delete it instead.'**
  String get error_PLAN_NOT_STARTED;

  /// No description provided for @mealPlanDayLabel.
  ///
  /// In en, this message translates to:
  /// **'Day {n}'**
  String mealPlanDayLabel(int n);

  /// No description provided for @mealPlanAddDay.
  ///
  /// In en, this message translates to:
  /// **'Add day'**
  String get mealPlanAddDay;

  /// No description provided for @mealPlanEditDay.
  ///
  /// In en, this message translates to:
  /// **'Edit day'**
  String get mealPlanEditDay;

  /// No description provided for @mealPlanDuplicateDay.
  ///
  /// In en, this message translates to:
  /// **'Duplicate day'**
  String get mealPlanDuplicateDay;

  /// No description provided for @mealPlanDeleteDay.
  ///
  /// In en, this message translates to:
  /// **'Delete day'**
  String get mealPlanDeleteDay;

  /// No description provided for @mealPlanDeleteDayConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete day {n}? Later days move up.'**
  String mealPlanDeleteDayConfirm(int n);

  /// No description provided for @mealPlanDayEmpty.
  ///
  /// In en, this message translates to:
  /// **'No meals yet.'**
  String get mealPlanDayEmpty;

  /// No description provided for @mealPlanDayTotal.
  ///
  /// In en, this message translates to:
  /// **'Day total'**
  String get mealPlanDayTotal;

  /// No description provided for @mealPlanEditDetails.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get mealPlanEditDetails;

  /// No description provided for @mealItemServings.
  ///
  /// In en, this message translates to:
  /// **'{count} servings'**
  String mealItemServings(String count);

  /// No description provided for @mealItemRecipe.
  ///
  /// In en, this message translates to:
  /// **'Recipe'**
  String get mealItemRecipe;

  /// No description provided for @mealItemRecipeDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted recipe'**
  String get mealItemRecipeDeleted;

  /// No description provided for @mealAssignStart.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get mealAssignStart;

  /// No description provided for @mealAssignLength.
  ///
  /// In en, this message translates to:
  /// **'Length (days)'**
  String get mealAssignLength;

  /// No description provided for @mealAssignLengthInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from 1 to 90.'**
  String get mealAssignLengthInvalid;

  /// No description provided for @mealAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {client}'**
  String mealAssigned(String client);

  /// No description provided for @mealAssignedView.
  ///
  /// In en, this message translates to:
  /// **'View'**
  String get mealAssignedView;

  /// No description provided for @mealPlanBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to meal plans'**
  String get mealPlanBackToList;

  /// No description provided for @mealItemServingsOne.
  ///
  /// In en, this message translates to:
  /// **'1 serving'**
  String get mealItemServingsOne;

  /// No description provided for @mealDayEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Day {n} · {plan}'**
  String mealDayEditorTitle(int n, String plan);

  /// No description provided for @mealDayNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes (optional)'**
  String get mealDayNotes;

  /// No description provided for @mealAdd.
  ///
  /// In en, this message translates to:
  /// **'Add meal'**
  String get mealAdd;

  /// No description provided for @mealRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove meal'**
  String get mealRemove;

  /// No description provided for @mealType.
  ///
  /// In en, this message translates to:
  /// **'Meal'**
  String get mealType;

  /// No description provided for @mealName.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get mealName;

  /// No description provided for @mealTime.
  ///
  /// In en, this message translates to:
  /// **'Time (HH:mm)'**
  String get mealTime;

  /// No description provided for @mealTimeInvalid.
  ///
  /// In en, this message translates to:
  /// **'Use HH:mm, e.g. 08:30'**
  String get mealTimeInvalid;

  /// No description provided for @mealAddFood.
  ///
  /// In en, this message translates to:
  /// **'Add food'**
  String get mealAddFood;

  /// No description provided for @mealAddRecipe.
  ///
  /// In en, this message translates to:
  /// **'Add recipe'**
  String get mealAddRecipe;

  /// No description provided for @mealItemRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get mealItemRemove;

  /// No description provided for @mealItemServingsField.
  ///
  /// In en, this message translates to:
  /// **'Servings'**
  String get mealItemServingsField;

  /// No description provided for @mealDaySaved.
  ///
  /// In en, this message translates to:
  /// **'Day saved'**
  String get mealDaySaved;

  /// No description provided for @mealDayTotalsOnSave.
  ///
  /// In en, this message translates to:
  /// **'Totals are calculated when you save.'**
  String get mealDayTotalsOnSave;

  /// No description provided for @mealDayBackToPlan.
  ///
  /// In en, this message translates to:
  /// **'Back to plan'**
  String get mealDayBackToPlan;

  /// No description provided for @mealDayNone.
  ///
  /// In en, this message translates to:
  /// **'No meal plan for this day'**
  String get mealDayNone;

  /// No description provided for @mealWeekPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get mealWeekPrevious;

  /// No description provided for @mealWeekNext.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get mealWeekNext;

  /// No description provided for @mealWeekPickDate.
  ///
  /// In en, this message translates to:
  /// **'Pick a date'**
  String get mealWeekPickDate;

  /// No description provided for @mealMacroProtein.
  ///
  /// In en, this message translates to:
  /// **'Protein'**
  String get mealMacroProtein;

  /// No description provided for @mealMacroCarbs.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get mealMacroCarbs;

  /// No description provided for @mealMacroFat.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get mealMacroFat;

  /// No description provided for @mealMacroFibre.
  ///
  /// In en, this message translates to:
  /// **'Fibre'**
  String get mealMacroFibre;

  /// No description provided for @mealMacroProteinShort.
  ///
  /// In en, this message translates to:
  /// **'Prot.'**
  String get mealMacroProteinShort;

  /// No description provided for @mealMacroCarbsShort.
  ///
  /// In en, this message translates to:
  /// **'Carbs'**
  String get mealMacroCarbsShort;

  /// No description provided for @mealMacroFatShort.
  ///
  /// In en, this message translates to:
  /// **'Fat'**
  String get mealMacroFatShort;

  /// No description provided for @clientMealPlansTitle.
  ///
  /// In en, this message translates to:
  /// **'Meal plans'**
  String get clientMealPlansTitle;

  /// No description provided for @clientMealPlansEmpty.
  ///
  /// In en, this message translates to:
  /// **'No meal plans yet. Assign one from Nutrition > Meal plans.'**
  String get clientMealPlansEmpty;

  /// No description provided for @clientMealPlansViewDays.
  ///
  /// In en, this message translates to:
  /// **'View days'**
  String get clientMealPlansViewDays;

  /// No description provided for @clientMealPlanDates.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String clientMealPlanDates(String from, String to);

  /// No description provided for @clientMealPlanUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get clientMealPlanUpcoming;

  /// No description provided for @clientMealPlanActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get clientMealPlanActive;

  /// No description provided for @clientMealPlanEnded.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get clientMealPlanEnded;

  /// No description provided for @clientMealPlanEndedSnack.
  ///
  /// In en, this message translates to:
  /// **'Plan ended'**
  String get clientMealPlanEndedSnack;

  /// No description provided for @clientMealPlanDeletedSnack.
  ///
  /// In en, this message translates to:
  /// **'Plan deleted'**
  String get clientMealPlanDeletedSnack;

  /// No description provided for @clientMealPlanEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get clientMealPlanEnd;

  /// No description provided for @clientMealPlanDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get clientMealPlanDelete;

  /// No description provided for @clientMealPlanEndConfirm.
  ///
  /// In en, this message translates to:
  /// **'End \"{name}\" today? The days after today are removed.'**
  String clientMealPlanEndConfirm(String name);

  /// No description provided for @clientMealPlanDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? It hasn\'t started, so nothing is lost for the client.'**
  String clientMealPlanDeleteConfirm(String name);

  /// No description provided for @coachClientMealsTitle.
  ///
  /// In en, this message translates to:
  /// **'Meals · {name}'**
  String coachClientMealsTitle(String name);

  /// No description provided for @coachClientMealsBack.
  ///
  /// In en, this message translates to:
  /// **'Back to client'**
  String get coachClientMealsBack;

  /// No description provided for @error_DAY_LOCKED.
  ///
  /// In en, this message translates to:
  /// **'This day can no longer be changed.'**
  String get error_DAY_LOCKED;

  /// No description provided for @error_MEAL_ITEM_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This item no longer exists.'**
  String get error_MEAL_ITEM_NOT_FOUND;

  /// No description provided for @error_MEAL_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This meal no longer exists.'**
  String get error_MEAL_NOT_FOUND;

  /// No description provided for @error_DAY_NOT_LOGGABLE.
  ///
  /// In en, this message translates to:
  /// **'This day can\'t be logged.'**
  String get error_DAY_NOT_LOGGABLE;

  /// No description provided for @error_DIARY_DAY_FULL.
  ///
  /// In en, this message translates to:
  /// **'This day already has 60 extras.'**
  String get error_DIARY_DAY_FULL;

  /// No description provided for @error_DIARY_ENTRY_LOCKED.
  ///
  /// In en, this message translates to:
  /// **'This food or recipe is no longer available, so its amount can\'t change.'**
  String get error_DIARY_ENTRY_LOCKED;

  /// No description provided for @error_DIARY_ENTRY_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This entry no longer exists.'**
  String get error_DIARY_ENTRY_NOT_FOUND;

  /// No description provided for @error_MEAL_ITEM_PLANNED.
  ///
  /// In en, this message translates to:
  /// **'This is part of the plan. Remove it instead.'**
  String get error_MEAL_ITEM_PLANNED;

  /// No description provided for @error_ONE_FIELD.
  ///
  /// In en, this message translates to:
  /// **'Change one value at a time.'**
  String get error_ONE_FIELD;

  /// No description provided for @mealChangeAddedByClient.
  ///
  /// In en, this message translates to:
  /// **'Added by client'**
  String get mealChangeAddedByClient;

  /// No description provided for @mealChangeAddedByYou.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get mealChangeAddedByYou;

  /// No description provided for @mealChangeRemovedByClient.
  ///
  /// In en, this message translates to:
  /// **'Removed by client'**
  String get mealChangeRemovedByClient;

  /// No description provided for @mealChangeRemoved.
  ///
  /// In en, this message translates to:
  /// **'Removed'**
  String get mealChangeRemoved;

  /// No description provided for @mealDayLocked.
  ///
  /// In en, this message translates to:
  /// **'This day can\'t be changed.'**
  String get mealDayLocked;

  /// No description provided for @addToMealTitle.
  ///
  /// In en, this message translates to:
  /// **'Add to meal'**
  String get addToMealTitle;

  /// No description provided for @mealCardAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add food or recipe'**
  String get mealCardAddItem;

  /// No description provided for @mealSheetRemoveFromMeal.
  ///
  /// In en, this message translates to:
  /// **'Remove from meal'**
  String get mealSheetRemoveFromMeal;

  /// No description provided for @mealSheetPutBack.
  ///
  /// In en, this message translates to:
  /// **'Put back'**
  String get mealSheetPutBack;

  /// No description provided for @mealSheetDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get mealSheetDelete;

  /// No description provided for @mealSheetDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this item?'**
  String get mealSheetDeleteTitle;

  /// No description provided for @mealSheetDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be deleted from the meal.'**
  String mealSheetDeleteBody(String name);

  /// No description provided for @mealSheetAddIngredient.
  ///
  /// In en, this message translates to:
  /// **'+ Ingredient'**
  String get mealSheetAddIngredient;

  /// No description provided for @mealSheetIncludeIngredient.
  ///
  /// In en, this message translates to:
  /// **'Include this ingredient'**
  String get mealSheetIncludeIngredient;

  /// No description provided for @mealSheetAmountTitle.
  ///
  /// In en, this message translates to:
  /// **'Amount of {food}'**
  String mealSheetAmountTitle(String food);

  /// No description provided for @mealSheetAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get mealSheetAdd;

  /// No description provided for @mealDetailsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit meal'**
  String get mealDetailsEditTitle;

  /// No description provided for @mealDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete meal?'**
  String get mealDeleteTitle;

  /// No description provided for @mealDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'{meal} and its items will be removed from this day.'**
  String mealDeleteBody(String meal);

  /// No description provided for @error_PROFILE_REQUIRED.
  ///
  /// In en, this message translates to:
  /// **'Fill in the client\'s profile first (birth date, sex, height, activity).'**
  String get error_PROFILE_REQUIRED;

  /// No description provided for @error_WEIGHT_REQUIRED.
  ///
  /// In en, this message translates to:
  /// **'Add a measurement with the client\'s weight first.'**
  String get error_WEIGHT_REQUIRED;

  /// No description provided for @error_BODY_FAT_REQUIRED.
  ///
  /// In en, this message translates to:
  /// **'This formula needs body fat %. Add it in a measurement or choose another formula.'**
  String get error_BODY_FAT_REQUIRED;

  /// No description provided for @error_MACROS_EXCEED_KCAL.
  ///
  /// In en, this message translates to:
  /// **'Protein and fat already exceed these kcal. Lower them or raise the kcal.'**
  String get error_MACROS_EXCEED_KCAL;

  /// No description provided for @nutritionTargetTitle.
  ///
  /// In en, this message translates to:
  /// **'Nutrition target'**
  String get nutritionTargetTitle;

  /// No description provided for @nutritionTargetEmpty.
  ///
  /// In en, this message translates to:
  /// **'No nutrition target yet.'**
  String get nutritionTargetEmpty;

  /// No description provided for @nutritionTargetKcal.
  ///
  /// In en, this message translates to:
  /// **'{kcal} kcal'**
  String nutritionTargetKcal(int kcal);

  /// No description provided for @nutritionTargetMacros.
  ///
  /// In en, this message translates to:
  /// **'P {protein} g · C {carbs} g · F {fat} g'**
  String nutritionTargetMacros(String protein, String carbs, String fat);

  /// No description provided for @nutritionTargetSince.
  ///
  /// In en, this message translates to:
  /// **'since {date}'**
  String nutritionTargetSince(String date);

  /// No description provided for @nutritionTargetRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String nutritionTargetRange(String from, String to);

  /// No description provided for @nutritionTargetCalculated.
  ///
  /// In en, this message translates to:
  /// **'Calculated'**
  String get nutritionTargetCalculated;

  /// No description provided for @nutritionTargetManual.
  ///
  /// In en, this message translates to:
  /// **'Set manually'**
  String get nutritionTargetManual;

  /// No description provided for @nutritionTargetCalculate.
  ///
  /// In en, this message translates to:
  /// **'Calculate'**
  String get nutritionTargetCalculate;

  /// No description provided for @nutritionTargetSetManually.
  ///
  /// In en, this message translates to:
  /// **'Set manually'**
  String get nutritionTargetSetManually;

  /// No description provided for @nutritionTargetHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get nutritionTargetHistory;

  /// No description provided for @nutritionTargetShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all'**
  String get nutritionTargetShowAll;

  /// No description provided for @nutritionTargetCalculatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Calculate nutrition target'**
  String get nutritionTargetCalculatorTitle;

  /// No description provided for @nutritionTargetManualTitle.
  ///
  /// In en, this message translates to:
  /// **'Set target manually'**
  String get nutritionTargetManualTitle;

  /// No description provided for @nutritionTargetFormula.
  ///
  /// In en, this message translates to:
  /// **'Formula: {name}'**
  String nutritionTargetFormula(String name);

  /// No description provided for @nutritionTargetInputWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight: {kg} kg ({date})'**
  String nutritionTargetInputWeight(String kg, String date);

  /// No description provided for @nutritionTargetInputBodyFat.
  ///
  /// In en, this message translates to:
  /// **'Body fat: {pct} % ({date})'**
  String nutritionTargetInputBodyFat(String pct, String date);

  /// No description provided for @nutritionTargetInputHeight.
  ///
  /// In en, this message translates to:
  /// **'Height: {cm} cm'**
  String nutritionTargetInputHeight(String cm);

  /// No description provided for @nutritionTargetInputAge.
  ///
  /// In en, this message translates to:
  /// **'Age: {years}'**
  String nutritionTargetInputAge(int years);

  /// No description provided for @nutritionTargetInputSex.
  ///
  /// In en, this message translates to:
  /// **'Sex: {sex}'**
  String nutritionTargetInputSex(String sex);

  /// No description provided for @nutritionTargetInputActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity: {level}'**
  String nutritionTargetInputActivity(String level);

  /// No description provided for @nutritionTargetAdjustmentPct.
  ///
  /// In en, this message translates to:
  /// **'Adjustment (%)'**
  String get nutritionTargetAdjustmentPct;

  /// No description provided for @nutritionTargetProteinPerKg.
  ///
  /// In en, this message translates to:
  /// **'Protein (g/kg)'**
  String get nutritionTargetProteinPerKg;

  /// No description provided for @nutritionTargetFatPerKg.
  ///
  /// In en, this message translates to:
  /// **'Fat (g/kg)'**
  String get nutritionTargetFatPerKg;

  /// No description provided for @nutritionTargetBmr.
  ///
  /// In en, this message translates to:
  /// **'BMR'**
  String get nutritionTargetBmr;

  /// No description provided for @nutritionTargetTdee.
  ///
  /// In en, this message translates to:
  /// **'TDEE'**
  String get nutritionTargetTdee;

  /// No description provided for @nutritionTargetAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Adjustment'**
  String get nutritionTargetAdjustment;

  /// No description provided for @nutritionTargetResult.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get nutritionTargetResult;

  /// No description provided for @nutritionTargetFinal.
  ///
  /// In en, this message translates to:
  /// **'Final target'**
  String get nutritionTargetFinal;

  /// No description provided for @nutritionTargetKcalField.
  ///
  /// In en, this message translates to:
  /// **'Calories (kcal)'**
  String get nutritionTargetKcalField;

  /// No description provided for @nutritionTargetSavedAsManual.
  ///
  /// In en, this message translates to:
  /// **'Saved as set manually'**
  String get nutritionTargetSavedAsManual;

  /// No description provided for @nutritionTargetResetToCalculated.
  ///
  /// In en, this message translates to:
  /// **'Reset to calculated'**
  String get nutritionTargetResetToCalculated;

  /// No description provided for @nutritionTargetHintProfile.
  ///
  /// In en, this message translates to:
  /// **'Change it in the client\'s profile'**
  String get nutritionTargetHintProfile;

  /// No description provided for @nutritionTargetHintProgress.
  ///
  /// In en, this message translates to:
  /// **'Add a measurement in Progress'**
  String get nutritionTargetHintProgress;

  /// No description provided for @diaryBreakfast.
  ///
  /// In en, this message translates to:
  /// **'Breakfast'**
  String get diaryBreakfast;

  /// No description provided for @diaryLunch.
  ///
  /// In en, this message translates to:
  /// **'Lunch'**
  String get diaryLunch;

  /// No description provided for @diaryDinner.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get diaryDinner;

  /// No description provided for @diarySnack.
  ///
  /// In en, this message translates to:
  /// **'Snack'**
  String get diarySnack;

  /// No description provided for @diaryAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get diaryAdd;

  /// No description provided for @diaryChangeAmount.
  ///
  /// In en, this message translates to:
  /// **'Change amount'**
  String get diaryChangeAmount;

  /// No description provided for @diaryMoveTo.
  ///
  /// In en, this message translates to:
  /// **'Move to…'**
  String get diaryMoveTo;

  /// No description provided for @diaryDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get diaryDelete;

  /// No description provided for @diaryPlanned.
  ///
  /// In en, this message translates to:
  /// **'Planned {kcal} kcal'**
  String diaryPlanned(int kcal);

  /// No description provided for @diaryLocked.
  ///
  /// In en, this message translates to:
  /// **'This day can no longer be changed'**
  String get diaryLocked;

  /// No description provided for @diaryFuture.
  ///
  /// In en, this message translates to:
  /// **'You can log this day once it starts'**
  String get diaryFuture;

  /// No description provided for @diaryNote.
  ///
  /// In en, this message translates to:
  /// **'Note for the day'**
  String get diaryNote;

  /// No description provided for @diaryEaten.
  ///
  /// In en, this message translates to:
  /// **'Eaten'**
  String get diaryEaten;

  /// No description provided for @diaryTickNeedsCoach.
  ///
  /// In en, this message translates to:
  /// **'Ticking meals needs an active coach'**
  String get diaryTickNeedsCoach;

  /// No description provided for @diaryServings.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{{count} serving} other{{count} servings}}'**
  String diaryServings(num n, String count);

  /// No description provided for @diaryPortions.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{{count} portion} other{{count} portions}} · {grams} g'**
  String diaryPortions(num n, String count, String grams);

  /// No description provided for @diaryPortionUnit.
  ///
  /// In en, this message translates to:
  /// **'portions'**
  String get diaryPortionUnit;

  /// No description provided for @snackSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get snackSuccess;

  /// No description provided for @snackError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get snackError;

  /// No description provided for @snackInfo.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get snackInfo;

  /// No description provided for @overviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get overviewTitle;

  /// No description provided for @overviewWeekOf.
  ///
  /// In en, this message translates to:
  /// **'Week of {range}'**
  String overviewWeekOf(String range);

  /// No description provided for @overviewCalories.
  ///
  /// In en, this message translates to:
  /// **'Calories'**
  String get overviewCalories;

  /// No description provided for @overviewKcalLeft.
  ///
  /// In en, this message translates to:
  /// **'{n} left'**
  String overviewKcalLeft(String n);

  /// No description provided for @overviewKcalOver.
  ///
  /// In en, this message translates to:
  /// **'{n} over'**
  String overviewKcalOver(String n);

  /// No description provided for @overviewNoTarget.
  ///
  /// In en, this message translates to:
  /// **'No target set'**
  String get overviewNoTarget;

  /// No description provided for @overviewMacros.
  ///
  /// In en, this message translates to:
  /// **'Macros'**
  String get overviewMacros;

  /// No description provided for @overviewWorkoutsWeek.
  ///
  /// In en, this message translates to:
  /// **'Workouts this week'**
  String get overviewWorkoutsWeek;

  /// No description provided for @overviewNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {name} · {day}'**
  String overviewNext(String name, String day);

  /// No description provided for @overviewNonePlanned.
  ///
  /// In en, this message translates to:
  /// **'None planned'**
  String get overviewNonePlanned;

  /// No description provided for @overviewWeight.
  ///
  /// In en, this message translates to:
  /// **'Weight'**
  String get overviewWeight;

  /// No description provided for @overviewNoWeighIns.
  ///
  /// In en, this message translates to:
  /// **'No weigh-ins yet'**
  String get overviewNoWeighIns;

  /// No description provided for @overviewWeightChange.
  ///
  /// In en, this message translates to:
  /// **'{change} kg since {date}'**
  String overviewWeightChange(String change, String date);

  /// No description provided for @overviewMeals.
  ///
  /// In en, this message translates to:
  /// **'Meals'**
  String get overviewMeals;

  /// No description provided for @overviewExtras.
  ///
  /// In en, this message translates to:
  /// **'Extras · {count, plural, =1{1 item} other{{count} items}} · {kcal} kcal'**
  String overviewExtras(int count, String kcal);

  /// No description provided for @overviewNothingLogged.
  ///
  /// In en, this message translates to:
  /// **'Nothing logged'**
  String get overviewNothingLogged;

  /// No description provided for @overviewOpenDay.
  ///
  /// In en, this message translates to:
  /// **'Open day'**
  String get overviewOpenDay;

  /// No description provided for @overviewWorkout.
  ///
  /// In en, this message translates to:
  /// **'Workout'**
  String get overviewWorkout;

  /// No description provided for @overviewRestDay.
  ///
  /// In en, this message translates to:
  /// **'Rest day'**
  String get overviewRestDay;

  /// No description provided for @overviewMoreItems.
  ///
  /// In en, this message translates to:
  /// **'+{n} more'**
  String overviewMoreItems(int n);

  /// No description provided for @overviewSetsReps.
  ///
  /// In en, this message translates to:
  /// **'{sets} × {reps}'**
  String overviewSetsReps(int sets, int reps);

  /// No description provided for @overviewSets.
  ///
  /// In en, this message translates to:
  /// **'{sets, plural, =1{1 set} other{{sets} sets}}'**
  String overviewSets(int sets);

  /// No description provided for @overviewLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the overview'**
  String get overviewLoadError;

  /// No description provided for @overviewThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get overviewThisWeek;

  /// No description provided for @overviewPreviousWeek.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get overviewPreviousWeek;

  /// No description provided for @overviewNextWeek.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get overviewNextWeek;

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboardTitle;

  /// No description provided for @dashboardRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get dashboardRefresh;

  /// No description provided for @dashboardClientsTile.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get dashboardClientsTile;

  /// No description provided for @dashboardClientsActive.
  ///
  /// In en, this message translates to:
  /// **'{count} active'**
  String dashboardClientsActive(int count);

  /// No description provided for @dashboardClientsPaused.
  ///
  /// In en, this message translates to:
  /// **'{count} paused'**
  String dashboardClientsPaused(int count);

  /// No description provided for @dashboardClientsInvited.
  ///
  /// In en, this message translates to:
  /// **'{count} invited'**
  String dashboardClientsInvited(int count);

  /// No description provided for @dashboardInvitationUnnamed.
  ///
  /// In en, this message translates to:
  /// **'Invitation'**
  String get dashboardInvitationUnnamed;

  /// No description provided for @dashboardWorkoutsTile.
  ///
  /// In en, this message translates to:
  /// **'Workouts this week'**
  String get dashboardWorkoutsTile;

  /// No description provided for @dashboardOfTotal.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total}'**
  String dashboardOfTotal(int done, int total);

  /// No description provided for @dashboardFoodTile.
  ///
  /// In en, this message translates to:
  /// **'Food logged today'**
  String get dashboardFoodTile;

  /// No description provided for @dashboardAttentionTile.
  ///
  /// In en, this message translates to:
  /// **'Need attention'**
  String get dashboardAttentionTile;

  /// No description provided for @dashboardNeedsAttention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get dashboardNeedsAttention;

  /// No description provided for @dashboardToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dashboardToday;

  /// No description provided for @dashboardAllClear.
  ///
  /// In en, this message translates to:
  /// **'Everyone\'s on track'**
  String get dashboardAllClear;

  /// No description provided for @dashboardEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Add your first client'**
  String get dashboardEmptyTitle;

  /// No description provided for @dashboardEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Go to clients'**
  String get dashboardEmptyAction;

  /// No description provided for @dashboardReasonMissed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 missed workout} other{{count} missed workouts}}'**
  String dashboardReasonMissed(int count);

  /// No description provided for @dashboardReasonNoFood.
  ///
  /// In en, this message translates to:
  /// **'No food logged for {days}+ days'**
  String dashboardReasonNoFood(int days);

  /// No description provided for @dashboardReasonOffTarget.
  ///
  /// In en, this message translates to:
  /// **'On target {count} of {days} days'**
  String dashboardReasonOffTarget(int count, int days);

  /// No description provided for @dashboardReasonNothingScheduled.
  ///
  /// In en, this message translates to:
  /// **'Nothing scheduled this week'**
  String get dashboardReasonNothingScheduled;

  /// No description provided for @dashboardReasonInvitationExpired.
  ///
  /// In en, this message translates to:
  /// **'Invitation expired'**
  String get dashboardReasonInvitationExpired;

  /// No description provided for @dashboardStatusToDo.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get dashboardStatusToDo;

  /// No description provided for @reviewsCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly reviews'**
  String get reviewsCardTitle;

  /// No description provided for @reviewsClientCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Coach\'s review'**
  String get reviewsClientCardTitle;

  /// No description provided for @reviewsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get reviewsEmpty;

  /// No description provided for @reviewsWrite.
  ///
  /// In en, this message translates to:
  /// **'Write review'**
  String get reviewsWrite;

  /// No description provided for @reviewsSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get reviewsSeeAll;

  /// No description provided for @reviewsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get reviewsLoadMore;

  /// No description provided for @reviewsWeek.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get reviewsWeek;

  /// No description provided for @reviewsReviewed.
  ///
  /// In en, this message translates to:
  /// **'reviewed'**
  String get reviewsReviewed;

  /// No description provided for @reviewsRating.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get reviewsRating;

  /// No description provided for @reviewsMessage.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get reviewsMessage;

  /// No description provided for @reviewsEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit review'**
  String get reviewsEditTitle;

  /// No description provided for @reviewsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly review'**
  String get reviewsNewTitle;

  /// No description provided for @reviewsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete review?'**
  String get reviewsDelete;

  /// No description provided for @reviewsByCoach.
  ///
  /// In en, this message translates to:
  /// **'By {name}'**
  String reviewsByCoach(String name);

  /// No description provided for @reviewsStars.
  ///
  /// In en, this message translates to:
  /// **'{n} of 5'**
  String reviewsStars(int n);

  /// No description provided for @reviewsExistsNotice.
  ///
  /// In en, this message translates to:
  /// **'This week already has your review; you are now editing it.'**
  String get reviewsExistsNotice;

  /// No description provided for @error_WEEK_NOT_MONDAY.
  ///
  /// In en, this message translates to:
  /// **'The week must start on a Monday.'**
  String get error_WEEK_NOT_MONDAY;

  /// No description provided for @error_WEEK_IN_FUTURE.
  ///
  /// In en, this message translates to:
  /// **'This week hasn\'t started yet.'**
  String get error_WEEK_IN_FUTURE;

  /// No description provided for @error_WEEK_BEFORE_RELATIONSHIP.
  ///
  /// In en, this message translates to:
  /// **'This week is before you started coaching this client.'**
  String get error_WEEK_BEFORE_RELATIONSHIP;

  /// No description provided for @error_WEEKLY_REVIEW_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Review not found.'**
  String get error_WEEKLY_REVIEW_NOT_FOUND;

  /// No description provided for @reviewsDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get reviewsDeleteAction;

  /// No description provided for @nutritionFeedbackTitle.
  ///
  /// In en, this message translates to:
  /// **'Coach feedback'**
  String get nutritionFeedbackTitle;

  /// No description provided for @nutritionVerdictOnTrack.
  ///
  /// In en, this message translates to:
  /// **'On track'**
  String get nutritionVerdictOnTrack;

  /// No description provided for @nutritionVerdictPartly.
  ///
  /// In en, this message translates to:
  /// **'Partly'**
  String get nutritionVerdictPartly;

  /// No description provided for @nutritionVerdictOffTrack.
  ///
  /// In en, this message translates to:
  /// **'Off track'**
  String get nutritionVerdictOffTrack;

  /// No description provided for @nutritionFeedbackNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Add a note (optional)'**
  String get nutritionFeedbackNoteHint;

  /// No description provided for @nutritionFeedbackSave.
  ///
  /// In en, this message translates to:
  /// **'Save feedback'**
  String get nutritionFeedbackSave;

  /// No description provided for @nutritionFeedbackEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get nutritionFeedbackEdit;

  /// No description provided for @nutritionFeedbackDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete feedback?'**
  String get nutritionFeedbackDeleteTitle;

  /// No description provided for @error_DAY_IN_FUTURE.
  ///
  /// In en, this message translates to:
  /// **'This day hasn\'t come yet.'**
  String get error_DAY_IN_FUTURE;

  /// No description provided for @error_DAY_BEFORE_RELATIONSHIP.
  ///
  /// In en, this message translates to:
  /// **'This day is before you started coaching this client.'**
  String get error_DAY_BEFORE_RELATIONSHIP;

  /// No description provided for @error_NUTRITION_DAY_REVIEW_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Feedback not found.'**
  String get error_NUTRITION_DAY_REVIEW_NOT_FOUND;

  /// No description provided for @chatLoadOlder.
  ///
  /// In en, this message translates to:
  /// **'Load older'**
  String get chatLoadOlder;

  /// No description provided for @chatSeen.
  ///
  /// In en, this message translates to:
  /// **'Seen'**
  String get chatSeen;

  /// No description provided for @chatToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get chatToday;

  /// No description provided for @chatYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get chatYesterday;

  /// No description provided for @chatComposerHint.
  ///
  /// In en, this message translates to:
  /// **'Write a message'**
  String get chatComposerHint;

  /// No description provided for @chatSend.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// No description provided for @chatEnded.
  ///
  /// In en, this message translates to:
  /// **'This conversation has ended.'**
  String get chatEnded;

  /// No description provided for @chatPaused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get chatPaused;

  /// No description provided for @chatEndedBadge.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get chatEndedBadge;

  /// No description provided for @chatReconnecting.
  ///
  /// In en, this message translates to:
  /// **'Reconnecting…'**
  String get chatReconnecting;

  /// No description provided for @chatEmptyThread.
  ///
  /// In en, this message translates to:
  /// **'No messages yet. Say hello!'**
  String get chatEmptyThread;

  /// No description provided for @error_CONVERSATION_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Conversation not found.'**
  String get error_CONVERSATION_NOT_FOUND;

  /// No description provided for @error_CONVERSATION_ENDED.
  ///
  /// In en, this message translates to:
  /// **'This conversation has ended.'**
  String get error_CONVERSATION_ENDED;

  /// No description provided for @error_MESSAGE_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'Message not found.'**
  String get error_MESSAGE_NOT_FOUND;

  /// No description provided for @messagesTitle.
  ///
  /// In en, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @messagesEmptyCoach.
  ///
  /// In en, this message translates to:
  /// **'No conversations yet.'**
  String get messagesEmptyCoach;

  /// No description provided for @messagesYouPrefix.
  ///
  /// In en, this message translates to:
  /// **'You: '**
  String get messagesYouPrefix;

  /// No description provided for @messagesSelectHint.
  ///
  /// In en, this message translates to:
  /// **'Select a conversation'**
  String get messagesSelectHint;

  /// No description provided for @clientMessageButton.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get clientMessageButton;

  /// No description provided for @messagesUnreadBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} unread message} other{{count} unread messages}}'**
  String messagesUnreadBadge(int count);

  /// No description provided for @messagesPastLink.
  ///
  /// In en, this message translates to:
  /// **'Past conversations'**
  String get messagesPastLink;

  /// No description provided for @messagesEndedOn.
  ///
  /// In en, this message translates to:
  /// **'Ended {date}'**
  String messagesEndedOn(String date);

  /// No description provided for @messagesEmptyClient.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have a coach to message yet.'**
  String get messagesEmptyClient;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountIntro.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account and all your data.'**
  String get deleteAccountIntro;

  /// No description provided for @deleteAccountListIntro.
  ///
  /// In en, this message translates to:
  /// **'This deletes:'**
  String get deleteAccountListIntro;

  /// No description provided for @deleteAccountListItems.
  ///
  /// In en, this message translates to:
  /// **'your profile and health notes\nmeasurements\nworkouts and plans\nmeal plans and food diary\nreviews from your coach\nyour chat with your coach, which also disappears for them'**
  String get deleteAccountListItems;

  /// No description provided for @deleteAccountIrreversible.
  ///
  /// In en, this message translates to:
  /// **'This can\'t be undone.'**
  String get deleteAccountIrreversible;

  /// No description provided for @deleteAccountConfirmCheckbox.
  ///
  /// In en, this message translates to:
  /// **'I understand this can\'t be undone'**
  String get deleteAccountConfirmCheckbox;

  /// No description provided for @deleteAccountPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get deleteAccountPasswordLabel;

  /// No description provided for @deleteAccountConfirmButton.
  ///
  /// In en, this message translates to:
  /// **'Delete permanently'**
  String get deleteAccountConfirmButton;

  /// No description provided for @accountDeletedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your account and all your data were deleted.'**
  String get accountDeletedNotice;

  /// No description provided for @error_INVALID_CURRENT_PASSWORD.
  ///
  /// In en, this message translates to:
  /// **'The current password is incorrect.'**
  String get error_INVALID_CURRENT_PASSWORD;

  /// No description provided for @error_ACCOUNT_DELETION_NOT_ALLOWED.
  ///
  /// In en, this message translates to:
  /// **'Only client accounts can be deleted for now.'**
  String get error_ACCOUNT_DELETION_NOT_ALLOWED;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsOpen.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsOpen;

  /// No description provided for @notificationsUnreadBadge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} unread notification} other{{count} unread notifications}}'**
  String notificationsUnreadBadge(int count);

  /// No description provided for @notificationsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get notificationsMarkAllRead;

  /// No description provided for @notificationsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get notificationsLoadMore;

  /// No description provided for @notificationsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get notificationsEmpty;

  /// No description provided for @notificationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This item is no longer available'**
  String get notificationUnavailable;

  /// No description provided for @notificationWorkoutCompleted.
  ///
  /// In en, this message translates to:
  /// **'{name} completed {workout}'**
  String notificationWorkoutCompleted(String name, String workout);

  /// No description provided for @notificationWorkoutCompletedStars.
  ///
  /// In en, this message translates to:
  /// **'{name} completed {workout} · {stars}★'**
  String notificationWorkoutCompletedStars(
    String name,
    String workout,
    int stars,
  );

  /// No description provided for @notificationWorkoutSkipped.
  ///
  /// In en, this message translates to:
  /// **'{name} skipped {workout}'**
  String notificationWorkoutSkipped(String name, String workout);

  /// No description provided for @notificationRecipeCustomized.
  ///
  /// In en, this message translates to:
  /// **'{name} changed a recipe in their meals for {date}'**
  String notificationRecipeCustomized(String name, String date);

  /// No description provided for @notificationWorkoutBooked.
  ///
  /// In en, this message translates to:
  /// **'{name} scheduled {workout} for {date}'**
  String notificationWorkoutBooked(String name, String workout, String date);

  /// No description provided for @notificationWorkoutPlanAssigned.
  ///
  /// In en, this message translates to:
  /// **'{name} assigned you the plan {plan}, starting {date}'**
  String notificationWorkoutPlanAssigned(String name, String plan, String date);

  /// No description provided for @notificationMealPlanAssigned.
  ///
  /// In en, this message translates to:
  /// **'{name} assigned you the meal plan {plan}, starting {date}'**
  String notificationMealPlanAssigned(String name, String plan, String date);

  /// No description provided for @notificationWeeklyReviewPosted.
  ///
  /// In en, this message translates to:
  /// **'{name} wrote your review for the week of {date}'**
  String notificationWeeklyReviewPosted(String name, String date);

  /// No description provided for @notificationNutritionDayReviewed.
  ///
  /// In en, this message translates to:
  /// **'{name} gave feedback on your meals for {date}'**
  String notificationNutritionDayReviewed(String name, String date);

  /// No description provided for @notificationTaskAssigned.
  ///
  /// In en, this message translates to:
  /// **'{name} gave you a task: {title}'**
  String notificationTaskAssigned(String name, String title);

  /// No description provided for @notificationTaskCompleted.
  ///
  /// In en, this message translates to:
  /// **'{name} completed {title}'**
  String notificationTaskCompleted(String name, String title);

  /// No description provided for @timeJustNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get timeJustNow;

  /// No description provided for @timeMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} min ago'**
  String timeMinutesAgo(int count);

  /// No description provided for @timeHoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{count} h ago'**
  String timeHoursAgo(int count);

  /// No description provided for @tasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get tasksTitle;

  /// No description provided for @tasksOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tasksOpen;

  /// No description provided for @tasksHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get tasksHistory;

  /// No description provided for @tasksAdd.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get tasksAdd;

  /// No description provided for @tasksSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all ({count})'**
  String tasksSeeAll(int count);

  /// No description provided for @tasksEmptyOpen.
  ///
  /// In en, this message translates to:
  /// **'No open tasks'**
  String get tasksEmptyOpen;

  /// No description provided for @tasksEmptyHistory.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get tasksEmptyHistory;

  /// No description provided for @tasksLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get tasksLoadMore;

  /// No description provided for @taskDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String taskDue(String date);

  /// No description provided for @taskOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get taskOverdue;

  /// No description provided for @taskDoneOn.
  ///
  /// In en, this message translates to:
  /// **'Done on {date}'**
  String taskDoneOn(String date);

  /// No description provided for @taskCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get taskCancelled;

  /// No description provided for @taskCancelledBy.
  ///
  /// In en, this message translates to:
  /// **'Cancelled by {name}'**
  String taskCancelledBy(String name);

  /// No description provided for @taskFromCoach.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String taskFromCoach(String name);

  /// No description provided for @taskMarkedDone.
  ///
  /// In en, this message translates to:
  /// **'Marked as done'**
  String get taskMarkedDone;

  /// No description provided for @taskUndo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get taskUndo;

  /// No description provided for @taskReadOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'You can tick tasks while your coach relationship is active.'**
  String get taskReadOnlyNote;

  /// No description provided for @tasksPausedBanner.
  ///
  /// In en, this message translates to:
  /// **'The relationship with this client is paused; tasks are read-only.'**
  String get tasksPausedBanner;

  /// No description provided for @taskDialogNewTitle.
  ///
  /// In en, this message translates to:
  /// **'New task'**
  String get taskDialogNewTitle;

  /// No description provided for @taskDialogEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get taskDialogEditTitle;

  /// No description provided for @taskFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get taskFieldTitle;

  /// No description provided for @taskFieldDescription.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get taskFieldDescription;

  /// No description provided for @taskFieldDue.
  ///
  /// In en, this message translates to:
  /// **'Due day (optional)'**
  String get taskFieldDue;

  /// No description provided for @taskCancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel task'**
  String get taskCancelAction;

  /// No description provided for @taskCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel this task? The client will see it as cancelled.'**
  String get taskCancelConfirm;

  /// No description provided for @taskCancelConfirmYes.
  ///
  /// In en, this message translates to:
  /// **'Cancel task'**
  String get taskCancelConfirmYes;

  /// No description provided for @taskCancelConfirmNo.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get taskCancelConfirmNo;

  /// No description provided for @error_TOO_MANY_OPEN_TASKS.
  ///
  /// In en, this message translates to:
  /// **'This client already has 50 open tasks.'**
  String get error_TOO_MANY_OPEN_TASKS;

  /// No description provided for @error_TASK_NOT_OPEN.
  ///
  /// In en, this message translates to:
  /// **'This task is no longer open.'**
  String get error_TASK_NOT_OPEN;

  /// No description provided for @error_DUE_DATE_IN_PAST.
  ///
  /// In en, this message translates to:
  /// **'The due day can\'t be in the past.'**
  String get error_DUE_DATE_IN_PAST;

  /// No description provided for @adminOverview.
  ///
  /// In en, this message translates to:
  /// **'Overview'**
  String get adminOverview;

  /// No description provided for @adminCoaches.
  ///
  /// In en, this message translates to:
  /// **'Coaches'**
  String get adminCoaches;

  /// No description provided for @adminClients.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get adminClients;

  /// No description provided for @adminSignups7.
  ///
  /// In en, this message translates to:
  /// **'New in the last 7 days'**
  String get adminSignups7;

  /// No description provided for @adminSignups30.
  ///
  /// In en, this message translates to:
  /// **'New in the last 30 days'**
  String get adminSignups30;

  /// No description provided for @adminPending.
  ///
  /// In en, this message translates to:
  /// **'Email not confirmed'**
  String get adminPending;

  /// No description provided for @adminSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get adminSuspended;

  /// No description provided for @adminSignupTitle.
  ///
  /// In en, this message translates to:
  /// **'Coach signup'**
  String get adminSignupTitle;

  /// No description provided for @adminSignupBody.
  ///
  /// In en, this message translates to:
  /// **'When off, nobody can create a new coach account. Clients can still join by invitation.'**
  String get adminSignupBody;

  /// No description provided for @adminSignupOffConfirm.
  ///
  /// In en, this message translates to:
  /// **'Close coach signup?'**
  String get adminSignupOffConfirm;

  /// No description provided for @adminSignupOnConfirm.
  ///
  /// In en, this message translates to:
  /// **'Open coach signup? Anyone will be able to create a coach account.'**
  String get adminSignupOnConfirm;

  /// No description provided for @adminSignupOffAction.
  ///
  /// In en, this message translates to:
  /// **'Close signup'**
  String get adminSignupOffAction;

  /// No description provided for @adminSignupOnAction.
  ///
  /// In en, this message translates to:
  /// **'Open signup'**
  String get adminSignupOnAction;

  /// No description provided for @error_USER_NOT_FOUND.
  ///
  /// In en, this message translates to:
  /// **'This account no longer exists.'**
  String get error_USER_NOT_FOUND;

  /// No description provided for @error_USER_NOT_PENDING.
  ///
  /// In en, this message translates to:
  /// **'This email address is already confirmed or the account is suspended.'**
  String get error_USER_NOT_PENDING;

  /// No description provided for @error_TWO_FACTOR_REQUIRED.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from your authenticator app.'**
  String get error_TWO_FACTOR_REQUIRED;

  /// No description provided for @error_INVALID_TWO_FACTOR_CODE.
  ///
  /// In en, this message translates to:
  /// **'The code is wrong or was already used.'**
  String get error_INVALID_TWO_FACTOR_CODE;

  /// No description provided for @error_TWO_FACTOR_ALREADY_ON.
  ///
  /// In en, this message translates to:
  /// **'Two-factor login is already on.'**
  String get error_TWO_FACTOR_ALREADY_ON;

  /// No description provided for @error_TWO_FACTOR_NOT_STARTED.
  ///
  /// In en, this message translates to:
  /// **'Start turning on two-factor login again.'**
  String get error_TWO_FACTOR_NOT_STARTED;

  /// No description provided for @error_TWO_FACTOR_OFF.
  ///
  /// In en, this message translates to:
  /// **'Two-factor login is off.'**
  String get error_TWO_FACTOR_OFF;

  /// No description provided for @adminStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Email not confirmed'**
  String get adminStatusPending;

  /// No description provided for @adminStatusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get adminStatusActive;

  /// No description provided for @adminStatusSuspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get adminStatusSuspended;

  /// No description provided for @adminSignedUp.
  ///
  /// In en, this message translates to:
  /// **'Signed up'**
  String get adminSignedUp;

  /// No description provided for @adminLastActive.
  ///
  /// In en, this message translates to:
  /// **'Last active'**
  String get adminLastActive;

  /// No description provided for @adminNoCoach.
  ///
  /// In en, this message translates to:
  /// **'No coach'**
  String get adminNoCoach;

  /// No description provided for @adminCurrentCoach.
  ///
  /// In en, this message translates to:
  /// **'Current coach'**
  String get adminCurrentCoach;

  /// No description provided for @adminRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get adminRole;

  /// No description provided for @adminLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get adminLanguage;

  /// No description provided for @adminLanguageRo.
  ///
  /// In en, this message translates to:
  /// **'Romanian'**
  String get adminLanguageRo;

  /// No description provided for @adminLanguageEn.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get adminLanguageEn;

  /// No description provided for @adminNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Not confirmed'**
  String get adminNotConfirmed;

  /// No description provided for @adminCoachesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No coaches yet'**
  String get adminCoachesEmpty;

  /// No description provided for @adminClientsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No clients yet'**
  String get adminClientsEmpty;

  /// No description provided for @adminCoachesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No coaches match these filters'**
  String get adminCoachesNoMatch;

  /// No description provided for @adminUsersLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load the accounts.'**
  String get adminUsersLoadError;

  /// No description provided for @adminSuspend.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get adminSuspend;

  /// No description provided for @adminReactivate.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get adminReactivate;

  /// No description provided for @adminSuspendTitle.
  ///
  /// In en, this message translates to:
  /// **'Suspend {name}?'**
  String adminSuspendTitle(String name);

  /// No description provided for @adminSuspendBody.
  ///
  /// In en, this message translates to:
  /// **'They are signed out at once and cannot sign in until you reactivate the account. No data is deleted.'**
  String get adminSuspendBody;

  /// No description provided for @adminSuspendCoachBody.
  ///
  /// In en, this message translates to:
  /// **'They are signed out at once and cannot sign in until you reactivate the account. Their clients keep their accounts, plans and history, but the coach\'s invitations stop working.'**
  String get adminSuspendCoachBody;

  /// No description provided for @adminReactivateTitle.
  ///
  /// In en, this message translates to:
  /// **'Reactivate {name}?'**
  String adminReactivateTitle(String name);

  /// No description provided for @adminReactivateBody.
  ///
  /// In en, this message translates to:
  /// **'They will be able to sign in again.'**
  String get adminReactivateBody;

  /// No description provided for @adminResend.
  ///
  /// In en, this message translates to:
  /// **'Resend confirmation email'**
  String get adminResend;

  /// No description provided for @adminResent.
  ///
  /// In en, this message translates to:
  /// **'Email sent'**
  String get adminResent;

  /// No description provided for @adminDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete the account of {name}?'**
  String adminDeleteTitle(String name);

  /// No description provided for @adminDeleteBody.
  ///
  /// In en, this message translates to:
  /// **'All of this client\'s data is permanently deleted: profile and health notes, measurements, workouts, meal plans, food diary and chat. They are signed out at once and get an email.'**
  String get adminDeleteBody;

  /// No description provided for @adminDeleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted'**
  String get adminDeleted;

  /// No description provided for @twoFactorTitle.
  ///
  /// In en, this message translates to:
  /// **'Two-factor login'**
  String get twoFactorTitle;

  /// No description provided for @twoFactorAppText.
  ///
  /// In en, this message translates to:
  /// **'Enter the 6-digit code from your authenticator app.'**
  String get twoFactorAppText;

  /// No description provided for @twoFactorBackupText.
  ///
  /// In en, this message translates to:
  /// **'Enter one of your backup codes. Each code works only once.'**
  String get twoFactorBackupText;

  /// No description provided for @twoFactorAppLabel.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get twoFactorAppLabel;

  /// No description provided for @twoFactorBackupLabel.
  ///
  /// In en, this message translates to:
  /// **'Backup code'**
  String get twoFactorBackupLabel;

  /// No description provided for @twoFactorSubmit.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get twoFactorSubmit;

  /// No description provided for @twoFactorUseBackup.
  ///
  /// In en, this message translates to:
  /// **'Use a backup code'**
  String get twoFactorUseBackup;

  /// No description provided for @twoFactorUseApp.
  ///
  /// In en, this message translates to:
  /// **'Use the authenticator app'**
  String get twoFactorUseApp;

  /// No description provided for @twoFactorBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get twoFactorBack;

  /// No description provided for @adminSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get adminSecurity;

  /// No description provided for @adminTwoFactorReminder.
  ///
  /// In en, this message translates to:
  /// **'Two-factor login is off. Turn it on, so that your password alone is not enough to sign in.'**
  String get adminTwoFactorReminder;

  /// No description provided for @adminTwoFactorReminderAction.
  ///
  /// In en, this message translates to:
  /// **'Go to Security'**
  String get adminTwoFactorReminderAction;

  /// No description provided for @adminTwoFactorBody.
  ///
  /// In en, this message translates to:
  /// **'At sign-in you enter, besides your password, a code from an authenticator app on your phone.'**
  String get adminTwoFactorBody;

  /// No description provided for @adminTwoFactorOn.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get adminTwoFactorOn;

  /// No description provided for @adminTwoFactorOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get adminTwoFactorOff;

  /// No description provided for @adminTwoFactorCodesLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No backup codes left} =1{1 backup code left} other{{count} backup codes left}}'**
  String adminTwoFactorCodesLeft(int count);

  /// No description provided for @adminTwoFactorNoCodes.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have them? Create new ones.'**
  String get adminTwoFactorNoCodes;

  /// No description provided for @adminTwoFactorFewCodes.
  ///
  /// In en, this message translates to:
  /// **'Create new backup codes: without your phone, they are the only way to sign in.'**
  String get adminTwoFactorFewCodes;

  /// No description provided for @adminTwoFactorTurnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get adminTwoFactorTurnOn;

  /// No description provided for @adminTwoFactorTurnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get adminTwoFactorTurnOff;

  /// No description provided for @adminTwoFactorNewCodes.
  ///
  /// In en, this message translates to:
  /// **'New backup codes'**
  String get adminTwoFactorNewCodes;

  /// No description provided for @adminTwoFactorSetupTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn on two-factor login'**
  String get adminTwoFactorSetupTitle;

  /// No description provided for @adminTwoFactorSetupText.
  ///
  /// In en, this message translates to:
  /// **'You need an authenticator app on your phone, such as Google Authenticator or Microsoft Authenticator. Enter your password to start.'**
  String get adminTwoFactorSetupText;

  /// No description provided for @adminTwoFactorScanText.
  ///
  /// In en, this message translates to:
  /// **'Scan this QR code with your authenticator app.'**
  String get adminTwoFactorScanText;

  /// No description provided for @adminTwoFactorKeyText.
  ///
  /// In en, this message translates to:
  /// **'Can\'t scan it? Type this key into the app instead.'**
  String get adminTwoFactorKeyText;

  /// No description provided for @adminTwoFactorCopyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get adminTwoFactorCopyKey;

  /// No description provided for @adminTwoFactorSessionsText.
  ///
  /// In en, this message translates to:
  /// **'Once it is on, your other devices are signed out.'**
  String get adminTwoFactorSessionsText;

  /// No description provided for @adminTwoFactorCodeHint.
  ///
  /// In en, this message translates to:
  /// **'Each code works only once. If you have just used one, wait for a new code.'**
  String get adminTwoFactorCodeHint;

  /// No description provided for @adminTwoFactorCodesTitle.
  ///
  /// In en, this message translates to:
  /// **'Save your backup codes'**
  String get adminTwoFactorCodesTitle;

  /// No description provided for @adminTwoFactorCodesText.
  ///
  /// In en, this message translates to:
  /// **'If you lose your phone, you can sign in with one of these codes. Each works only once. They won\'t be shown again.'**
  String get adminTwoFactorCodesText;

  /// No description provided for @adminTwoFactorCopyCodes.
  ///
  /// In en, this message translates to:
  /// **'Copy codes'**
  String get adminTwoFactorCopyCodes;

  /// No description provided for @adminTwoFactorSaved.
  ///
  /// In en, this message translates to:
  /// **'I saved these codes'**
  String get adminTwoFactorSaved;

  /// No description provided for @adminTwoFactorClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get adminTwoFactorClose;

  /// No description provided for @adminTwoFactorCodesNotShown.
  ///
  /// In en, this message translates to:
  /// **'Two-factor login is on, but this window did not get your backup codes. Close it and choose “New backup codes”.'**
  String get adminTwoFactorCodesNotShown;

  /// No description provided for @adminTwoFactorNewCodesText.
  ///
  /// In en, this message translates to:
  /// **'The current backup codes stop working when you create new ones.'**
  String get adminTwoFactorNewCodesText;

  /// No description provided for @adminTwoFactorNewCodesAction.
  ///
  /// In en, this message translates to:
  /// **'Create codes'**
  String get adminTwoFactorNewCodesAction;

  /// No description provided for @adminTwoFactorNewCodesUnsure.
  ///
  /// In en, this message translates to:
  /// **'The new codes may have been created without reaching you, so the old ones may no longer work. Create them again.'**
  String get adminTwoFactorNewCodesUnsure;

  /// No description provided for @adminTwoFactorOffTitle.
  ///
  /// In en, this message translates to:
  /// **'Turn off two-factor login?'**
  String get adminTwoFactorOffTitle;

  /// No description provided for @adminTwoFactorOffText.
  ///
  /// In en, this message translates to:
  /// **'You will sign in with your password only. Your backup codes stop working.'**
  String get adminTwoFactorOffText;

  /// No description provided for @adminTwoFactorMayBeOn.
  ///
  /// In en, this message translates to:
  /// **'Two-factor login may already be on. Try again, or close this window and check the page.'**
  String get adminTwoFactorMayBeOn;

  /// No description provided for @adminTwoFactorCodesNotSeen.
  ///
  /// In en, this message translates to:
  /// **'You may not have seen your current backup codes. Create new ones.'**
  String get adminTwoFactorCodesNotSeen;

  /// No description provided for @adminTwoFactorCopyFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t copy. Copy the text by hand.'**
  String get adminTwoFactorCopyFailed;

  /// No description provided for @qrCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'QR code'**
  String get qrCodeLabel;

  /// No description provided for @avatar_mini_barbell.
  ///
  /// In en, this message translates to:
  /// **'Mini barbell'**
  String get avatar_mini_barbell;

  /// No description provided for @avatar_dumbbell_buddy.
  ///
  /// In en, this message translates to:
  /// **'Dumbbell buddy'**
  String get avatar_dumbbell_buddy;

  /// No description provided for @avatar_angry_kettlebell.
  ///
  /// In en, this message translates to:
  /// **'Angry kettlebell'**
  String get avatar_angry_kettlebell;

  /// No description provided for @avatar_barrel_lifter.
  ///
  /// In en, this message translates to:
  /// **'Barrel lifter'**
  String get avatar_barrel_lifter;

  /// No description provided for @avatar_happy_plate.
  ///
  /// In en, this message translates to:
  /// **'Happy weight plate'**
  String get avatar_happy_plate;

  /// No description provided for @avatar_cool_shaker.
  ///
  /// In en, this message translates to:
  /// **'Cool shaker'**
  String get avatar_cool_shaker;

  /// No description provided for @avatar_big_biceps.
  ///
  /// In en, this message translates to:
  /// **'Big biceps'**
  String get avatar_big_biceps;

  /// No description provided for @avatar_boxing_glove.
  ///
  /// In en, this message translates to:
  /// **'Boxing glove'**
  String get avatar_boxing_glove;

  /// No description provided for @avatar_strong_heart.
  ///
  /// In en, this message translates to:
  /// **'Strong heart'**
  String get avatar_strong_heart;

  /// No description provided for @avatar_speedy_sneaker.
  ///
  /// In en, this message translates to:
  /// **'Speedy sneaker'**
  String get avatar_speedy_sneaker;

  /// No description provided for @avatar_sweat_drop.
  ///
  /// In en, this message translates to:
  /// **'Proud sweat drop'**
  String get avatar_sweat_drop;

  /// No description provided for @avatar_full_battery.
  ///
  /// In en, this message translates to:
  /// **'Full battery'**
  String get avatar_full_battery;

  /// No description provided for @avatar_coach_whistle.
  ///
  /// In en, this message translates to:
  /// **'Coach whistle'**
  String get avatar_coach_whistle;

  /// No description provided for @avatar_stopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get avatar_stopwatch;

  /// No description provided for @avatar_coach_clipboard.
  ///
  /// In en, this message translates to:
  /// **'Coach clipboard'**
  String get avatar_coach_clipboard;

  /// No description provided for @avatar_champion_trophy.
  ///
  /// In en, this message translates to:
  /// **'Champion trophy'**
  String get avatar_champion_trophy;

  /// No description provided for @avatar_gym_gorilla.
  ///
  /// In en, this message translates to:
  /// **'Gym gorilla'**
  String get avatar_gym_gorilla;

  /// No description provided for @avatar_coach_bear.
  ///
  /// In en, this message translates to:
  /// **'Coach bear'**
  String get avatar_coach_bear;

  /// No description provided for @avatar_pull_up_cat.
  ///
  /// In en, this message translates to:
  /// **'Pull-up cat'**
  String get avatar_pull_up_cat;

  /// No description provided for @avatar_sleepy_sloth.
  ///
  /// In en, this message translates to:
  /// **'Rest-day sloth'**
  String get avatar_sleepy_sloth;

  /// No description provided for @avatar_avocado_lifter.
  ///
  /// In en, this message translates to:
  /// **'Avocado lifter'**
  String get avatar_avocado_lifter;

  /// No description provided for @avatar_power_egg.
  ///
  /// In en, this message translates to:
  /// **'Power egg'**
  String get avatar_power_egg;

  /// No description provided for @avatar_buff_broccoli.
  ///
  /// In en, this message translates to:
  /// **'Buff broccoli'**
  String get avatar_buff_broccoli;

  /// No description provided for @avatar_cheat_day_donut.
  ///
  /// In en, this message translates to:
  /// **'Cheat-day donut'**
  String get avatar_cheat_day_donut;

  /// No description provided for @accountSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountSectionTitle;

  /// No description provided for @accountChangeAvatar.
  ///
  /// In en, this message translates to:
  /// **'Change avatar'**
  String get accountChangeAvatar;

  /// No description provided for @accountChangeName.
  ///
  /// In en, this message translates to:
  /// **'Change name'**
  String get accountChangeName;

  /// No description provided for @accountChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get accountChangePassword;

  /// No description provided for @accountPasswordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. You\'ve been signed out on your other devices.'**
  String get accountPasswordChanged;

  /// No description provided for @currentPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPasswordLabel;

  /// No description provided for @avatarPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an avatar'**
  String get avatarPickerTitle;

  /// No description provided for @avatarUseInitials.
  ///
  /// In en, this message translates to:
  /// **'Use my initials'**
  String get avatarUseInitials;

  /// No description provided for @coachProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get coachProfileTitle;

  /// No description provided for @coachOpenProfile.
  ///
  /// In en, this message translates to:
  /// **'Your profile'**
  String get coachOpenProfile;

  /// No description provided for @accountChangeEmail.
  ///
  /// In en, this message translates to:
  /// **'Change email'**
  String get accountChangeEmail;

  /// No description provided for @accountNewEmail.
  ///
  /// In en, this message translates to:
  /// **'New email'**
  String get accountNewEmail;

  /// No description provided for @accountChangeEmailHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll send a confirmation link to the new address. Your current email stays in use until you open it.'**
  String get accountChangeEmailHint;

  /// No description provided for @accountEmailPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation at {email}'**
  String accountEmailPending(String email);

  /// No description provided for @accountEmailLinkSent.
  ///
  /// In en, this message translates to:
  /// **'We sent a confirmation link to the new address.'**
  String get accountEmailLinkSent;

  /// No description provided for @confirmingNewEmail.
  ///
  /// In en, this message translates to:
  /// **'Confirming your new email…'**
  String get confirmingNewEmail;

  /// No description provided for @emailChangedTitle.
  ///
  /// In en, this message translates to:
  /// **'Email changed'**
  String get emailChangedTitle;

  /// No description provided for @emailChangedText.
  ///
  /// In en, this message translates to:
  /// **'Your new email address is now active. Sign in with it.'**
  String get emailChangedText;

  /// No description provided for @emailChangedOtherAccountText.
  ///
  /// In en, this message translates to:
  /// **'The new email address is now active. Use it the next time you sign in to that account.'**
  String get emailChangedOtherAccountText;

  /// No description provided for @emailChangeFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'The email wasn\'t changed'**
  String get emailChangeFailedTitle;

  /// No description provided for @emailChangeLinkInvalidText.
  ///
  /// In en, this message translates to:
  /// **'You can ask for a new link from your profile. If you already confirmed the change, sign in with your new address.'**
  String get emailChangeLinkInvalidText;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ro'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ro':
      return AppLocalizationsRo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
