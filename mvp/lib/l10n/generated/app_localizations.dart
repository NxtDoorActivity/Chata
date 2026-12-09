import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('es', 'ES'),
    Locale('fr'),
    Locale('it'),
    Locale('ja'),
    Locale('pt'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'MVP: Sports Medicine'**
  String get appTitle;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Better knowledge. Better care.'**
  String get tagline;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get navPractice;

  /// No description provided for @navExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get navExams;

  /// No description provided for @navResearch.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get navResearch;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSkip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get commonSkip;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get commonRetry;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String minutesShort(int minutes);

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Your progress is saved.'**
  String get errorGeneric;

  /// No description provided for @demoContentLabel.
  ///
  /// In en, this message translates to:
  /// **'Demo content · not professionally reviewed'**
  String get demoContentLabel;

  /// No description provided for @inDevelopment.
  ///
  /// In en, this message translates to:
  /// **'In development'**
  String get inDevelopment;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to MVP'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'The most valuable player is your patient. Build the knowledge, reasoning and skills to care for them well.'**
  String get welcomeBody;

  /// No description provided for @welcomeStart.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get welcomeStart;

  /// No description provided for @onbStepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {current} of {total}'**
  String onbStepOf(int current, int total);

  /// No description provided for @onbLanguageTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get onbLanguageTitle;

  /// No description provided for @onbLanguageBody.
  ///
  /// In en, this message translates to:
  /// **'You can set interface, content and speech languages separately later.'**
  String get onbLanguageBody;

  /// No description provided for @onbRegionTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you study or practice?'**
  String get onbRegionTitle;

  /// No description provided for @onbRegionBody.
  ///
  /// In en, this message translates to:
  /// **'Used for certification pathways and regional terminology.'**
  String get onbRegionBody;

  /// No description provided for @onbProfessionTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose your profession'**
  String get onbProfessionTitle;

  /// No description provided for @onbProfessionBody.
  ///
  /// In en, this message translates to:
  /// **'You can switch at any time. Both professions are included.'**
  String get onbProfessionBody;

  /// No description provided for @professionAthleticTraining.
  ///
  /// In en, this message translates to:
  /// **'Athletic Training'**
  String get professionAthleticTraining;

  /// No description provided for @professionPhysiotherapy.
  ///
  /// In en, this message translates to:
  /// **'Physiotherapy / Physical Therapy'**
  String get professionPhysiotherapy;

  /// No description provided for @onbStatusTitle.
  ///
  /// In en, this message translates to:
  /// **'Where are you in your career?'**
  String get onbStatusTitle;

  /// No description provided for @statusUndergraduate.
  ///
  /// In en, this message translates to:
  /// **'Undergraduate student'**
  String get statusUndergraduate;

  /// No description provided for @statusGraduate.
  ///
  /// In en, this message translates to:
  /// **'Graduate student'**
  String get statusGraduate;

  /// No description provided for @statusExamCandidate.
  ///
  /// In en, this message translates to:
  /// **'Certification exam candidate'**
  String get statusExamCandidate;

  /// No description provided for @statusRecentlyCertified.
  ///
  /// In en, this message translates to:
  /// **'Recently certified'**
  String get statusRecentlyCertified;

  /// No description provided for @statusPracticing.
  ///
  /// In en, this message translates to:
  /// **'Practicing professional'**
  String get statusPracticing;

  /// No description provided for @onbObjectivesTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to focus on?'**
  String get onbObjectivesTitle;

  /// No description provided for @onbObjectivesBody.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more. You can follow several pathways at once.'**
  String get onbObjectivesBody;

  /// No description provided for @objectiveAcademic.
  ///
  /// In en, this message translates to:
  /// **'Academic learning'**
  String get objectiveAcademic;

  /// No description provided for @objectiveCertification.
  ///
  /// In en, this message translates to:
  /// **'Certification preparation'**
  String get objectiveCertification;

  /// No description provided for @objectiveRetention.
  ///
  /// In en, this message translates to:
  /// **'Professional knowledge retention'**
  String get objectiveRetention;

  /// No description provided for @objectiveClinicalReasoning.
  ///
  /// In en, this message translates to:
  /// **'Clinical reasoning'**
  String get objectiveClinicalReasoning;

  /// No description provided for @objectiveEbp.
  ///
  /// In en, this message translates to:
  /// **'Evidence-based practice'**
  String get objectiveEbp;

  /// No description provided for @onbExamDateTitle.
  ///
  /// In en, this message translates to:
  /// **'When is your certification exam?'**
  String get onbExamDateTitle;

  /// No description provided for @onbExamDateBody.
  ///
  /// In en, this message translates to:
  /// **'Optional. MVP uses it to pace your study plan.'**
  String get onbExamDateBody;

  /// No description provided for @onbExamDatePick.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get onbExamDatePick;

  /// No description provided for @onbExamDateNone.
  ///
  /// In en, this message translates to:
  /// **'No date yet'**
  String get onbExamDateNone;

  /// No description provided for @onbExamDateSelected.
  ///
  /// In en, this message translates to:
  /// **'Exam date: {date}'**
  String onbExamDateSelected(String date);

  /// No description provided for @onbGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'Set a daily learning goal'**
  String get onbGoalTitle;

  /// No description provided for @onbGoalBody.
  ///
  /// In en, this message translates to:
  /// **'Short, regular sessions help retention. Taking breaks is never penalized.'**
  String get onbGoalBody;

  /// No description provided for @goalMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes a day'**
  String goalMinutes(int minutes);

  /// No description provided for @onbInterestsTitle.
  ///
  /// In en, this message translates to:
  /// **'Which research topics interest you?'**
  String get onbInterestsTitle;

  /// No description provided for @onbInterestsBody.
  ///
  /// In en, this message translates to:
  /// **'Optional. Shapes your research feed.'**
  String get onbInterestsBody;

  /// No description provided for @interestOrthopedicInjuries.
  ///
  /// In en, this message translates to:
  /// **'Orthopedic injuries'**
  String get interestOrthopedicInjuries;

  /// No description provided for @interestRehabilitation.
  ///
  /// In en, this message translates to:
  /// **'Rehabilitation'**
  String get interestRehabilitation;

  /// No description provided for @interestSportsMedicine.
  ///
  /// In en, this message translates to:
  /// **'Sports medicine'**
  String get interestSportsMedicine;

  /// No description provided for @interestBiomechanics.
  ///
  /// In en, this message translates to:
  /// **'Biomechanics'**
  String get interestBiomechanics;

  /// No description provided for @interestPharmacology.
  ///
  /// In en, this message translates to:
  /// **'Pharmacology'**
  String get interestPharmacology;

  /// No description provided for @interestEmergencyMedicine.
  ///
  /// In en, this message translates to:
  /// **'Emergency medicine'**
  String get interestEmergencyMedicine;

  /// No description provided for @interestNeurologicalRehabilitation.
  ///
  /// In en, this message translates to:
  /// **'Neurological rehabilitation'**
  String get interestNeurologicalRehabilitation;

  /// No description provided for @interestStrengthConditioning.
  ///
  /// In en, this message translates to:
  /// **'Strength and conditioning'**
  String get interestStrengthConditioning;

  /// No description provided for @interestSportsNutrition.
  ///
  /// In en, this message translates to:
  /// **'Sports nutrition'**
  String get interestSportsNutrition;

  /// No description provided for @interestTherapeuticModalities.
  ///
  /// In en, this message translates to:
  /// **'Therapeutic modalities'**
  String get interestTherapeuticModalities;

  /// No description provided for @interestInjuryPrevention.
  ///
  /// In en, this message translates to:
  /// **'Injury prevention'**
  String get interestInjuryPrevention;

  /// No description provided for @interestMentalHealth.
  ///
  /// In en, this message translates to:
  /// **'Mental health'**
  String get interestMentalHealth;

  /// No description provided for @interestGeneralMedicalConditions.
  ///
  /// In en, this message translates to:
  /// **'General medical conditions'**
  String get interestGeneralMedicalConditions;

  /// No description provided for @onbNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get onbNotificationsTitle;

  /// No description provided for @onbNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Choose what MVP may remind you about. You can change this at any time.'**
  String get onbNotificationsBody;

  /// No description provided for @notifyDailyCase.
  ///
  /// In en, this message translates to:
  /// **'Daily Clinical Case'**
  String get notifyDailyCase;

  /// No description provided for @notifyDailyEvidence.
  ///
  /// In en, this message translates to:
  /// **'Daily Evidence'**
  String get notifyDailyEvidence;

  /// No description provided for @notifyTime.
  ///
  /// In en, this message translates to:
  /// **'Delivery time'**
  String get notifyTime;

  /// No description provided for @notificationsPendingNote.
  ///
  /// In en, this message translates to:
  /// **'Notification delivery is not connected in this build yet. Your choices are saved.'**
  String get notificationsPendingNote;

  /// No description provided for @onbTrialTitle.
  ///
  /// In en, this message translates to:
  /// **'Your 14-day free trial'**
  String get onbTrialTitle;

  /// No description provided for @onbTrialBody.
  ///
  /// In en, this message translates to:
  /// **'Full access to everything in MVP for 14 days. No payment details are needed and you will not be charged automatically.'**
  String get onbTrialBody;

  /// No description provided for @onbTrialAfter.
  ///
  /// In en, this message translates to:
  /// **'Afterwards, one lifetime purchase unlocks everything: both professions, every language, exam and feature. No subscriptions and no ads.'**
  String get onbTrialAfter;

  /// No description provided for @onbTrialProgressKept.
  ///
  /// In en, this message translates to:
  /// **'Your progress, bookmarks, notes and results are kept whatever you decide.'**
  String get onbTrialProgressKept;

  /// No description provided for @onbTrialStart.
  ///
  /// In en, this message translates to:
  /// **'Start free trial'**
  String get onbTrialStart;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingMorning;

  /// No description provided for @greetingAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingAfternoon;

  /// No description provided for @greetingEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingEvening;

  /// No description provided for @notificationsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTooltip;

  /// No description provided for @notificationsEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get notificationsEmptyTitle;

  /// No description provided for @notificationsEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Reviews that are due, today\'s case and unfinished work appear here.'**
  String get notificationsEmptyBody;

  /// No description provided for @continueLearning.
  ///
  /// In en, this message translates to:
  /// **'Continue learning'**
  String get continueLearning;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @review.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get review;

  /// No description provided for @lessonProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} exercises'**
  String lessonProgress(int done, int total);

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @dailyCase.
  ///
  /// In en, this message translates to:
  /// **'Daily Clinical Case'**
  String get dailyCase;

  /// No description provided for @dailyEvidence.
  ///
  /// In en, this message translates to:
  /// **'Daily Evidence'**
  String get dailyEvidence;

  /// No description provided for @browseSubjects.
  ///
  /// In en, this message translates to:
  /// **'Browse all subjects'**
  String get browseSubjects;

  /// No description provided for @recommendedStudent.
  ///
  /// In en, this message translates to:
  /// **'Recommended for your studies'**
  String get recommendedStudent;

  /// No description provided for @recommendedProfessional.
  ///
  /// In en, this message translates to:
  /// **'Clinical refresher'**
  String get recommendedProfessional;

  /// No description provided for @subjectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get subjectsTitle;

  /// No description provided for @subjectLessons.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Lessons in development} =1{1 lesson} other{{count} lessons}}'**
  String subjectLessons(int count);

  /// No description provided for @lessonObjectives.
  ///
  /// In en, this message translates to:
  /// **'In this lesson'**
  String get lessonObjectives;

  /// No description provided for @lessonBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get lessonBegin;

  /// No description provided for @exerciseSelectOne.
  ///
  /// In en, this message translates to:
  /// **'Select one answer'**
  String get exerciseSelectOne;

  /// No description provided for @exerciseSelectAll.
  ///
  /// In en, this message translates to:
  /// **'Select all that apply'**
  String get exerciseSelectAll;

  /// No description provided for @exerciseCount.
  ///
  /// In en, this message translates to:
  /// **'Exercise {current} of {total}'**
  String exerciseCount(int current, int total);

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @feedbackCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get feedbackCorrect;

  /// No description provided for @feedbackIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get feedbackIncorrect;

  /// No description provided for @feedbackMisconception.
  ///
  /// In en, this message translates to:
  /// **'Common misconception'**
  String get feedbackMisconception;

  /// No description provided for @feedbackClinical.
  ///
  /// In en, this message translates to:
  /// **'Clinical application'**
  String get feedbackClinical;

  /// No description provided for @feedbackCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String feedbackCorrectAnswer(String answer);

  /// No description provided for @lessonComplete.
  ///
  /// In en, this message translates to:
  /// **'Lesson complete'**
  String get lessonComplete;

  /// No description provided for @lessonScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String lessonScore(int correct, int total);

  /// No description provided for @lessonMasteryNote.
  ///
  /// In en, this message translates to:
  /// **'Mastery is measured over time through review, not by a single lesson.'**
  String get lessonMasteryNote;

  /// No description provided for @backToLearn.
  ///
  /// In en, this message translates to:
  /// **'Back to Learn'**
  String get backToLearn;

  /// No description provided for @restartLesson.
  ///
  /// In en, this message translates to:
  /// **'Restart lesson'**
  String get restartLesson;

  /// No description provided for @lessonNotFound.
  ///
  /// In en, this message translates to:
  /// **'This lesson isn\'t available.'**
  String get lessonNotFound;

  /// No description provided for @practiceSimulatorTitle.
  ///
  /// In en, this message translates to:
  /// **'Clinical simulator'**
  String get practiceSimulatorTitle;

  /// No description provided for @practiceSimulatorBody.
  ///
  /// In en, this message translates to:
  /// **'Evaluate simulated patients: history, observation, palpation, testing, assessment and plan.'**
  String get practiceSimulatorBody;

  /// No description provided for @practiceReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Personalized review'**
  String get practiceReviewTitle;

  /// No description provided for @practiceReviewBody.
  ///
  /// In en, this message translates to:
  /// **'Spaced repetition of what you have learned.'**
  String get practiceReviewBody;

  /// No description provided for @caseFictionalPatient.
  ///
  /// In en, this message translates to:
  /// **'Fictional patient'**
  String get caseFictionalPatient;

  /// No description provided for @caseAge.
  ///
  /// In en, this message translates to:
  /// **'{age} years old'**
  String caseAge(int age);

  /// No description provided for @caseChiefComplaint.
  ///
  /// In en, this message translates to:
  /// **'Chief complaint'**
  String get caseChiefComplaint;

  /// No description provided for @caseDifficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get caseDifficulty;

  /// No description provided for @caseDuration.
  ///
  /// In en, this message translates to:
  /// **'Estimated time'**
  String get caseDuration;

  /// No description provided for @caseBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin evaluation'**
  String get caseBegin;

  /// No description provided for @caseSimulatorPending.
  ///
  /// In en, this message translates to:
  /// **'This case has no examination findings installed yet.'**
  String get caseSimulatorPending;

  /// No description provided for @difficultyBeginner.
  ///
  /// In en, this message translates to:
  /// **'Beginner'**
  String get difficultyBeginner;

  /// No description provided for @difficultyIntermediate.
  ///
  /// In en, this message translates to:
  /// **'Intermediate'**
  String get difficultyIntermediate;

  /// No description provided for @difficultyAdvanced.
  ///
  /// In en, this message translates to:
  /// **'Advanced'**
  String get difficultyAdvanced;

  /// No description provided for @examsBlueprintPending.
  ///
  /// In en, this message translates to:
  /// **'Exam structure pending verification against the official specifications.'**
  String get examsBlueprintPending;

  /// No description provided for @examsBaselineTitle.
  ///
  /// In en, this message translates to:
  /// **'Baseline assessment'**
  String get examsBaselineTitle;

  /// No description provided for @examsBaselineBody.
  ///
  /// In en, this message translates to:
  /// **'{count} questions, {perDomain} per domain. No hints; results after submission.'**
  String examsBaselineBody(int count, int perDomain);

  /// No description provided for @examsDomains.
  ///
  /// In en, this message translates to:
  /// **'Domains'**
  String get examsDomains;

  /// No description provided for @examsPracticeFormats.
  ///
  /// In en, this message translates to:
  /// **'Practice exams'**
  String get examsPracticeFormats;

  /// No description provided for @examsFormatQuestions.
  ///
  /// In en, this message translates to:
  /// **'{count} questions'**
  String examsFormatQuestions(int count);

  /// No description provided for @examsDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'MVP practice scores are not official scaled scores and do not guarantee certification.'**
  String get examsDisclaimer;

  /// No description provided for @examsNoBlueprint.
  ///
  /// In en, this message translates to:
  /// **'No verified exam blueprint is available for this profession yet.'**
  String get examsNoBlueprint;

  /// No description provided for @researchFeedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No verified publications yet'**
  String get researchFeedEmptyTitle;

  /// No description provided for @researchFeedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'MVP will retrieve publications only from authorized sources such as PubMed and Europe PMC. Summaries are published after professional review.'**
  String get researchFeedEmptyBody;

  /// No description provided for @researchInterests.
  ///
  /// In en, this message translates to:
  /// **'Your interests'**
  String get researchInterests;

  /// No description provided for @researchLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get researchLibrary;

  /// No description provided for @researchLibraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'Bookmarks, collections, highlights and notes will appear here.'**
  String get researchLibraryEmpty;

  /// No description provided for @profileAccess.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get profileAccess;

  /// No description provided for @accessTrialActive.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{Free trial · 1 day left} other{Free trial · {days} days left}}'**
  String accessTrialActive(int days);

  /// No description provided for @accessTrialExpired.
  ///
  /// In en, this message translates to:
  /// **'Trial ended'**
  String get accessTrialExpired;

  /// No description provided for @accessLifetime.
  ///
  /// In en, this message translates to:
  /// **'Lifetime access'**
  String get accessLifetime;

  /// No description provided for @accessNotStarted.
  ///
  /// In en, this message translates to:
  /// **'Trial not started'**
  String get accessNotStarted;

  /// No description provided for @profileLessonsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Lessons completed'**
  String get profileLessonsCompleted;

  /// No description provided for @profileEngagementNote.
  ///
  /// In en, this message translates to:
  /// **'XP, streaks and achievements reflect activity. They are kept separate from demonstrated mastery and never indicate clinical proficiency.'**
  String get profileEngagementNote;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @settingsAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsProfession.
  ///
  /// In en, this message translates to:
  /// **'Profession'**
  String get settingsProfession;

  /// No description provided for @settingsNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsRedoOnboarding.
  ///
  /// In en, this message translates to:
  /// **'Redo onboarding'**
  String get settingsRedoOnboarding;

  /// No description provided for @settingsRedoOnboardingBody.
  ///
  /// In en, this message translates to:
  /// **'Your progress and access are kept.'**
  String get settingsRedoOnboardingBody;

  /// No description provided for @restorePurchases.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restorePurchases;

  /// No description provided for @accessExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your free trial has ended'**
  String get accessExpiredTitle;

  /// No description provided for @accessExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Everything you have done is saved: progress, bookmarks, notes and exam results.'**
  String get accessExpiredBody;

  /// No description provided for @accessUnlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock lifetime access'**
  String get accessUnlock;

  /// No description provided for @accessOneTime.
  ///
  /// In en, this message translates to:
  /// **'One-time purchase. No subscriptions.'**
  String get accessOneTime;

  /// No description provided for @accessStoreNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Store purchases are not connected in this development build.'**
  String get accessStoreNotConnected;

  /// No description provided for @exerciseRecallInstruction.
  ///
  /// In en, this message translates to:
  /// **'Answer from memory by typing or speaking. Small spelling slips are accepted.'**
  String get exerciseRecallInstruction;

  /// No description provided for @recallFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get recallFieldLabel;

  /// No description provided for @feedbackPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly correct'**
  String get feedbackPartial;

  /// No description provided for @recallParts.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} parts'**
  String recallParts(int earned, int total);

  /// No description provided for @recallSpelling.
  ///
  /// In en, this message translates to:
  /// **'Accepted. Correct spelling: {term}'**
  String recallSpelling(String term);

  /// No description provided for @recallExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected answer'**
  String get recallExpected;

  /// No description provided for @recallAlsoAccepted.
  ///
  /// In en, this message translates to:
  /// **'Also accepted: {terms}'**
  String recallAlsoAccepted(String terms);

  /// No description provided for @recallHedged.
  ///
  /// In en, this message translates to:
  /// **'A known incorrect answer was given as well, so this could not be credited.'**
  String get recallHedged;

  /// No description provided for @recallExtraPenalty.
  ///
  /// In en, this message translates to:
  /// **'Incorrect extra items reduce the score.'**
  String get recallExtraPenalty;

  /// No description provided for @recallPartFound.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get recallPartFound;

  /// No description provided for @recallPartMissing.
  ///
  /// In en, this message translates to:
  /// **'Missing'**
  String get recallPartMissing;

  /// No description provided for @exerciseMatchInstruction.
  ///
  /// In en, this message translates to:
  /// **'Tap an answer, then tap the item it belongs to. You can also press and hold an answer to drag it.'**
  String get exerciseMatchInstruction;

  /// No description provided for @exerciseSequenceInstruction.
  ///
  /// In en, this message translates to:
  /// **'Put the items in order. Drag them, or use the arrows.'**
  String get exerciseSequenceInstruction;

  /// No description provided for @exerciseClozeInstruction.
  ///
  /// In en, this message translates to:
  /// **'Type the missing words. Small spelling slips are accepted.'**
  String get exerciseClozeInstruction;

  /// No description provided for @matchAnswersHeading.
  ///
  /// In en, this message translates to:
  /// **'Answers'**
  String get matchAnswersHeading;

  /// No description provided for @matchEmptySlot.
  ///
  /// In en, this message translates to:
  /// **'Choose an answer below'**
  String get matchEmptySlot;

  /// No description provided for @matchPlaceHere.
  ///
  /// In en, this message translates to:
  /// **'Tap to place the selected answer'**
  String get matchPlaceHere;

  /// No description provided for @matchCorrectMatches.
  ///
  /// In en, this message translates to:
  /// **'Correct matches'**
  String get matchCorrectMatches;

  /// No description provided for @itemsCorrect.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} correct'**
  String itemsCorrect(int earned, int total);

  /// No description provided for @itemsInPlace.
  ///
  /// In en, this message translates to:
  /// **'{earned} of {total} in place'**
  String itemsInPlace(int earned, int total);

  /// No description provided for @sequenceMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get sequenceMoveUp;

  /// No description provided for @sequenceMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get sequenceMoveDown;

  /// No description provided for @sequenceCorrectOrder.
  ///
  /// In en, this message translates to:
  /// **'Correct order'**
  String get sequenceCorrectOrder;

  /// No description provided for @clozeBlankLabel.
  ///
  /// In en, this message translates to:
  /// **'Blank {number}'**
  String clozeBlankLabel(int number);

  /// No description provided for @clozeExpected.
  ///
  /// In en, this message translates to:
  /// **'Blank {number}: {answer}'**
  String clozeExpected(int number, String answer);

  /// No description provided for @voiceStart.
  ///
  /// In en, this message translates to:
  /// **'Answer by voice'**
  String get voiceStart;

  /// No description provided for @voiceStop.
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get voiceStop;

  /// No description provided for @voiceRetry.
  ///
  /// In en, this message translates to:
  /// **'Speak again'**
  String get voiceRetry;

  /// No description provided for @voiceListening.
  ///
  /// In en, this message translates to:
  /// **'Listening… Say your answer.'**
  String get voiceListening;

  /// No description provided for @voiceReviewTranscript.
  ///
  /// In en, this message translates to:
  /// **'Check the transcript and correct it if needed before checking.'**
  String get voiceReviewTranscript;

  /// No description provided for @voiceUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Voice input isn’t available for this language on this device. You can type your answer instead.'**
  String get voiceUnavailable;

  /// No description provided for @voicePermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Microphone or speech recognition access was declined. You can type your answer, or allow access in your device settings.'**
  String get voicePermissionDenied;

  /// No description provided for @voiceNoSpeech.
  ///
  /// In en, this message translates to:
  /// **'Nothing was recognised. Try again or type your answer.'**
  String get voiceNoSpeech;

  /// No description provided for @voiceFailed.
  ///
  /// In en, this message translates to:
  /// **'Voice input stopped unexpectedly. Try again or type your answer.'**
  String get voiceFailed;

  /// No description provided for @voiceNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Voice answers'**
  String get voiceNoticeTitle;

  /// No description provided for @voiceNoticeBody.
  ///
  /// In en, this message translates to:
  /// **'Your device’s speech service turns what you say into text, which appears in the answer box for you to check. The app asks for on-device recognition. On some devices the system speech service (Apple or Google) may process audio online. The app does not record or keep audio. Spoken and typed answers are graded the same way, and recognition problems never count against you.'**
  String get voiceNoticeBody;

  /// No description provided for @voiceNoticeAccept.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get voiceNoticeAccept;

  /// No description provided for @voiceNoticeDecline.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get voiceNoticeDecline;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTitle;

  /// No description provided for @reviewDueCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exercise due} other{{count} exercises due}}'**
  String reviewDueCount(int count);

  /// No description provided for @reviewTileBody.
  ///
  /// In en, this message translates to:
  /// **'Spaced review of what you have practised'**
  String get reviewTileBody;

  /// No description provided for @reviewNothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due for review today.'**
  String get reviewNothingDue;

  /// No description provided for @reviewNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next review: {date}'**
  String reviewNextDue(String date);

  /// No description provided for @reviewEmpty.
  ///
  /// In en, this message translates to:
  /// **'Exercises you answer in lessons come back here, spaced over days and weeks, so you remember them.'**
  String get reviewEmpty;

  /// No description provided for @reviewStart.
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get reviewStart;

  /// No description provided for @reviewProgress.
  ///
  /// In en, this message translates to:
  /// **'Review {current} of {total}'**
  String reviewProgress(int current, int total);

  /// No description provided for @reviewComplete.
  ///
  /// In en, this message translates to:
  /// **'Review complete'**
  String get reviewComplete;

  /// No description provided for @reviewSummary.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} fully correct'**
  String reviewSummary(int correct, int total);

  /// No description provided for @reviewDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reviewDone;

  /// No description provided for @masteryTitle.
  ///
  /// In en, this message translates to:
  /// **'Mastery'**
  String get masteryTitle;

  /// No description provided for @masteryEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'By learning objective'**
  String get masteryEntrySubtitle;

  /// No description provided for @masteryIntro.
  ///
  /// In en, this message translates to:
  /// **'Mastery reflects what you have recalled correctly over time, not XP or time spent. Levels rise as you answer correctly on separate days and fall back when reviews are long overdue.'**
  String get masteryIntro;

  /// No description provided for @masteryUnassessed.
  ///
  /// In en, this message translates to:
  /// **'Unassessed'**
  String get masteryUnassessed;

  /// No description provided for @masteryDeveloping.
  ///
  /// In en, this message translates to:
  /// **'Developing'**
  String get masteryDeveloping;

  /// No description provided for @masteryProficient.
  ///
  /// In en, this message translates to:
  /// **'Proficient'**
  String get masteryProficient;

  /// No description provided for @masteryStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong'**
  String get masteryStrong;

  /// No description provided for @masteryMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get masteryMastered;

  /// No description provided for @masteryAnswered.
  ///
  /// In en, this message translates to:
  /// **'{attempted} of {total} exercises answered'**
  String masteryAnswered(int attempted, int total);

  /// No description provided for @masteryOverdue.
  ///
  /// In en, this message translates to:
  /// **'Review overdue'**
  String get masteryOverdue;

  /// No description provided for @masteryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No lessons are available for your profession yet.'**
  String get masteryEmpty;

  /// No description provided for @recommendedTitle.
  ///
  /// In en, this message translates to:
  /// **'Recommended for you'**
  String get recommendedTitle;

  /// No description provided for @recommendedStrengthen.
  ///
  /// In en, this message translates to:
  /// **'Strengthen · {lesson} · recent answers were mostly incorrect'**
  String recommendedStrengthen(String lesson);

  /// No description provided for @recommendedContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue where you left off'**
  String get recommendedContinue;

  /// No description provided for @recommendedStart.
  ///
  /// In en, this message translates to:
  /// **'Next lesson in your curriculum'**
  String get recommendedStart;

  /// No description provided for @recommendedExamSoon.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{Your exam is today.} =1{Your exam is tomorrow. Weak topics and reviews come first.} other{Your exam is in {days} days. Weak topics and reviews come first.}}'**
  String recommendedExamSoon(int days);

  /// No description provided for @profilePerformance.
  ///
  /// In en, this message translates to:
  /// **'Demonstrated performance'**
  String get profilePerformance;

  /// No description provided for @profileActivity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get profileActivity;

  /// No description provided for @streakTitle.
  ///
  /// In en, this message translates to:
  /// **'Practice streak'**
  String get streakTitle;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{None} =1{1 day} other{{count} days}}'**
  String streakDays(int count);

  /// No description provided for @streakLongest.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Longest: none yet} =1{Longest: 1 day} other{Longest: {count} days}}'**
  String streakLongest(int count);

  /// No description provided for @streakRestNote.
  ///
  /// In en, this message translates to:
  /// **'one rest day between practice days keeps a streak going'**
  String get streakRestNote;

  /// No description provided for @xpTitle.
  ///
  /// In en, this message translates to:
  /// **'XP'**
  String get xpTitle;

  /// No description provided for @xpValue.
  ///
  /// In en, this message translates to:
  /// **'{xp} XP'**
  String xpValue(int xp);

  /// No description provided for @achievementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievementsTitle;

  /// No description provided for @achievementsCount.
  ///
  /// In en, this message translates to:
  /// **'{unlocked} of {total} unlocked'**
  String achievementsCount(int unlocked, int total);

  /// No description provided for @achievementsIntro.
  ///
  /// In en, this message translates to:
  /// **'Achievements mark milestones in your learning. Once unlocked, they stay unlocked.'**
  String get achievementsIntro;

  /// No description provided for @achievementsPerformance.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get achievementsPerformance;

  /// No description provided for @achievementsEngagement.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get achievementsEngagement;

  /// No description provided for @achievementLocked.
  ///
  /// In en, this message translates to:
  /// **'Not yet unlocked'**
  String get achievementLocked;

  /// No description provided for @achievementUnlocked.
  ///
  /// In en, this message translates to:
  /// **'Unlocked {date}'**
  String achievementUnlocked(String date);

  /// No description provided for @achievementFirstAnswer.
  ///
  /// In en, this message translates to:
  /// **'First answer'**
  String get achievementFirstAnswer;

  /// No description provided for @achievementFirstAnswerDesc.
  ///
  /// In en, this message translates to:
  /// **'Answer your first exercise.'**
  String get achievementFirstAnswerDesc;

  /// No description provided for @achievementStreak3.
  ///
  /// In en, this message translates to:
  /// **'Three practice days'**
  String get achievementStreak3;

  /// No description provided for @achievementStreak3Desc.
  ///
  /// In en, this message translates to:
  /// **'Practise on 3 days in a streak.'**
  String get achievementStreak3Desc;

  /// No description provided for @achievementStreak7.
  ///
  /// In en, this message translates to:
  /// **'Seven practice days'**
  String get achievementStreak7;

  /// No description provided for @achievementStreak7Desc.
  ///
  /// In en, this message translates to:
  /// **'Practise on 7 days in a streak.'**
  String get achievementStreak7Desc;

  /// No description provided for @achievementStreak30.
  ///
  /// In en, this message translates to:
  /// **'Thirty practice days'**
  String get achievementStreak30;

  /// No description provided for @achievementStreak30Desc.
  ///
  /// In en, this message translates to:
  /// **'Practise on 30 days in a streak.'**
  String get achievementStreak30Desc;

  /// No description provided for @achievementXp500.
  ///
  /// In en, this message translates to:
  /// **'500 XP'**
  String get achievementXp500;

  /// No description provided for @achievementXp500Desc.
  ///
  /// In en, this message translates to:
  /// **'Earn 500 XP.'**
  String get achievementXp500Desc;

  /// No description provided for @achievementLessonComplete.
  ///
  /// In en, this message translates to:
  /// **'Lesson complete'**
  String get achievementLessonComplete;

  /// No description provided for @achievementLessonCompleteDesc.
  ///
  /// In en, this message translates to:
  /// **'Answer every exercise in a lesson.'**
  String get achievementLessonCompleteDesc;

  /// No description provided for @achievementSpacedPractice.
  ///
  /// In en, this message translates to:
  /// **'Spaced practice'**
  String get achievementSpacedPractice;

  /// No description provided for @achievementSpacedPracticeDesc.
  ///
  /// In en, this message translates to:
  /// **'Answer 10 exercises again on a later day.'**
  String get achievementSpacedPracticeDesc;

  /// No description provided for @achievementObjectiveStrong.
  ///
  /// In en, this message translates to:
  /// **'Strong recall'**
  String get achievementObjectiveStrong;

  /// No description provided for @achievementObjectiveStrongDesc.
  ///
  /// In en, this message translates to:
  /// **'Reach Strong in a learning objective.'**
  String get achievementObjectiveStrongDesc;

  /// No description provided for @achievementObjectiveMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get achievementObjectiveMastered;

  /// No description provided for @achievementObjectiveMasteredDesc.
  ///
  /// In en, this message translates to:
  /// **'Reach Mastered in a learning objective.'**
  String get achievementObjectiveMasteredDesc;

  /// No description provided for @caseResume.
  ///
  /// In en, this message translates to:
  /// **'Resume evaluation'**
  String get caseResume;

  /// No description provided for @caseLastResult.
  ///
  /// In en, this message translates to:
  /// **'Last completed: {score}'**
  String caseLastResult(String score);

  /// No description provided for @encounterTitle.
  ///
  /// In en, this message translates to:
  /// **'Evaluation'**
  String get encounterTitle;

  /// No description provided for @encounterSaved.
  ///
  /// In en, this message translates to:
  /// **'Your progress is saved.'**
  String get encounterSaved;

  /// No description provided for @encounterTabHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get encounterTabHistory;

  /// No description provided for @encounterTabExam.
  ///
  /// In en, this message translates to:
  /// **'Examination'**
  String get encounterTabExam;

  /// No description provided for @encounterTabAssessment.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get encounterTabAssessment;

  /// No description provided for @encounterTabPlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get encounterTabPlan;

  /// No description provided for @encounterHistoryIntro.
  ///
  /// In en, this message translates to:
  /// **'Ask the patient questions in your own words, or choose a suggested question. Only what you ask is revealed.'**
  String get encounterHistoryIntro;

  /// No description provided for @encounterAskHint.
  ///
  /// In en, this message translates to:
  /// **'Ask the patient a question'**
  String get encounterAskHint;

  /// No description provided for @encounterAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask'**
  String get encounterAsk;

  /// No description provided for @encounterYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get encounterYou;

  /// No description provided for @encounterPatient.
  ///
  /// In en, this message translates to:
  /// **'Patient'**
  String get encounterPatient;

  /// No description provided for @encounterSuggested.
  ///
  /// In en, this message translates to:
  /// **'Suggested questions'**
  String get encounterSuggested;

  /// No description provided for @encounterUnrecognized.
  ///
  /// In en, this message translates to:
  /// **'The simulator can\'t answer that in this case. Try rephrasing, or choose a suggested question.'**
  String get encounterUnrecognized;

  /// No description provided for @encounterAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'That question could mean more than one thing. Try asking about one thing at a time.'**
  String get encounterAmbiguous;

  /// No description provided for @historyPresent.
  ///
  /// In en, this message translates to:
  /// **'Reported'**
  String get historyPresent;

  /// No description provided for @historyAbsent.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get historyAbsent;

  /// No description provided for @historyUnknown.
  ///
  /// In en, this message translates to:
  /// **'Patient doesn\'t know'**
  String get historyUnknown;

  /// No description provided for @historyNotUnderstood.
  ///
  /// In en, this message translates to:
  /// **'Not understood'**
  String get historyNotUnderstood;

  /// No description provided for @encounterExamIntro.
  ///
  /// In en, this message translates to:
  /// **'Choose assessments to perform. Each result stays hidden until you perform it.'**
  String get encounterExamIntro;

  /// No description provided for @encounterExamSearch.
  ///
  /// In en, this message translates to:
  /// **'Search assessments'**
  String get encounterExamSearch;

  /// No description provided for @encounterExamNone.
  ///
  /// In en, this message translates to:
  /// **'No assessment in this case matches your search.'**
  String get encounterExamNone;

  /// No description provided for @examObservation.
  ///
  /// In en, this message translates to:
  /// **'Observation'**
  String get examObservation;

  /// No description provided for @examPalpation.
  ///
  /// In en, this message translates to:
  /// **'Palpation'**
  String get examPalpation;

  /// No description provided for @examRom.
  ///
  /// In en, this message translates to:
  /// **'Range of motion'**
  String get examRom;

  /// No description provided for @examStrength.
  ///
  /// In en, this message translates to:
  /// **'Strength'**
  String get examStrength;

  /// No description provided for @examSpecialTest.
  ///
  /// In en, this message translates to:
  /// **'Special tests'**
  String get examSpecialTest;

  /// No description provided for @examNeuro.
  ///
  /// In en, this message translates to:
  /// **'Neurological and vascular'**
  String get examNeuro;

  /// No description provided for @findingNotAssessed.
  ///
  /// In en, this message translates to:
  /// **'Not assessed'**
  String get findingNotAssessed;

  /// No description provided for @findingPointTender.
  ///
  /// In en, this message translates to:
  /// **'Point tenderness'**
  String get findingPointTender;

  /// No description provided for @findingDiffuseTender.
  ///
  /// In en, this message translates to:
  /// **'Diffuse tenderness'**
  String get findingDiffuseTender;

  /// No description provided for @findingAlteredSensation.
  ///
  /// In en, this message translates to:
  /// **'Altered sensation'**
  String get findingAlteredSensation;

  /// No description provided for @findingNormal.
  ///
  /// In en, this message translates to:
  /// **'No abnormal finding'**
  String get findingNormal;

  /// No description provided for @findingAbnormal.
  ///
  /// In en, this message translates to:
  /// **'Abnormal finding'**
  String get findingAbnormal;

  /// No description provided for @encounterImpression.
  ///
  /// In en, this message translates to:
  /// **'Primary impression'**
  String get encounterImpression;

  /// No description provided for @encounterImpressionHint.
  ///
  /// In en, this message translates to:
  /// **'Your most likely clinical impression'**
  String get encounterImpressionHint;

  /// No description provided for @encounterDifferentials.
  ///
  /// In en, this message translates to:
  /// **'Differential diagnoses'**
  String get encounterDifferentials;

  /// No description provided for @encounterDifferentialsHint.
  ///
  /// In en, this message translates to:
  /// **'One per line'**
  String get encounterDifferentialsHint;

  /// No description provided for @encounterEvidence.
  ///
  /// In en, this message translates to:
  /// **'Supporting findings'**
  String get encounterEvidence;

  /// No description provided for @encounterEvidenceIntro.
  ///
  /// In en, this message translates to:
  /// **'Select the findings that support your impression.'**
  String get encounterEvidenceIntro;

  /// No description provided for @encounterEvidenceEmpty.
  ///
  /// In en, this message translates to:
  /// **'Findings you obtain in History and Examination appear here.'**
  String get encounterEvidenceEmpty;

  /// No description provided for @encounterPlanIntro.
  ///
  /// In en, this message translates to:
  /// **'Select every action you would take.'**
  String get encounterPlanIntro;

  /// No description provided for @encounterFinish.
  ///
  /// In en, this message translates to:
  /// **'Finish and see report'**
  String get encounterFinish;

  /// No description provided for @encounterFinishTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit your evaluation?'**
  String get encounterFinishTitle;

  /// No description provided for @encounterFinishBody.
  ///
  /// In en, this message translates to:
  /// **'You can\'t change your answers after submitting.'**
  String get encounterFinishBody;

  /// No description provided for @encounterFinishConfirm.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get encounterFinishConfirm;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance report'**
  String get reportTitle;

  /// No description provided for @reportOverall.
  ///
  /// In en, this message translates to:
  /// **'Overall score'**
  String get reportOverall;

  /// No description provided for @reportDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'An educational score for this simulated case. It does not establish clinical competency.'**
  String get reportDisclaimer;

  /// No description provided for @reportSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get reportSafety;

  /// No description provided for @reportSafetyCapped.
  ///
  /// In en, this message translates to:
  /// **'Overall score capped at {cap} because of a safety issue.'**
  String reportSafetyCapped(String cap);

  /// No description provided for @safetyUnsafeAction.
  ///
  /// In en, this message translates to:
  /// **'Unsafe action chosen'**
  String get safetyUnsafeAction;

  /// No description provided for @safetyContraindicated.
  ///
  /// In en, this message translates to:
  /// **'Contraindicated assessment performed'**
  String get safetyContraindicated;

  /// No description provided for @safetyMissedCritical.
  ///
  /// In en, this message translates to:
  /// **'Safety-critical action missed'**
  String get safetyMissedCritical;

  /// No description provided for @safetyMissedRedFlag.
  ///
  /// In en, this message translates to:
  /// **'Red-flag question not asked'**
  String get safetyMissedRedFlag;

  /// No description provided for @reportSections.
  ///
  /// In en, this message translates to:
  /// **'By section'**
  String get reportSections;

  /// No description provided for @sectionHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get sectionHistory;

  /// No description provided for @sectionExam.
  ///
  /// In en, this message translates to:
  /// **'Examination'**
  String get sectionExam;

  /// No description provided for @sectionReasoning.
  ///
  /// In en, this message translates to:
  /// **'Clinical reasoning'**
  String get sectionReasoning;

  /// No description provided for @sectionManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get sectionManagement;

  /// No description provided for @reportImpression.
  ///
  /// In en, this message translates to:
  /// **'Your impression'**
  String get reportImpression;

  /// No description provided for @reportNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'No answer given'**
  String get reportNoAnswer;

  /// No description provided for @reportImpressionAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get reportImpressionAccepted;

  /// No description provided for @reportImpressionPartial.
  ///
  /// In en, this message translates to:
  /// **'Partly accepted'**
  String get reportImpressionPartial;

  /// No description provided for @reportImpressionNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get reportImpressionNotAccepted;

  /// No description provided for @reportImpressionHedged.
  ///
  /// In en, this message translates to:
  /// **'More than one impression was named, so none is credited.'**
  String get reportImpressionHedged;

  /// No description provided for @reportExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected: {impression}'**
  String reportExpected(String impression);

  /// No description provided for @reportDifferentials.
  ///
  /// In en, this message translates to:
  /// **'Differentials'**
  String get reportDifferentials;

  /// No description provided for @reportDifferentialsNamed.
  ///
  /// In en, this message translates to:
  /// **'You considered'**
  String get reportDifferentialsNamed;

  /// No description provided for @reportDifferentialsMissed.
  ///
  /// In en, this message translates to:
  /// **'Also worth considering'**
  String get reportDifferentialsMissed;

  /// No description provided for @reportDifferentialsUnlikely.
  ///
  /// In en, this message translates to:
  /// **'Less likely here'**
  String get reportDifferentialsUnlikely;

  /// No description provided for @reportDifferentialsUnmatched.
  ///
  /// In en, this message translates to:
  /// **'Not recognised by this case'**
  String get reportDifferentialsUnmatched;

  /// No description provided for @reportEvidence.
  ///
  /// In en, this message translates to:
  /// **'Supporting findings'**
  String get reportEvidence;

  /// No description provided for @reportEvidenceCited.
  ///
  /// In en, this message translates to:
  /// **'Key findings you cited'**
  String get reportEvidenceCited;

  /// No description provided for @reportEvidenceMissed.
  ///
  /// In en, this message translates to:
  /// **'Key findings not cited'**
  String get reportEvidenceMissed;

  /// No description provided for @reportMissedHistory.
  ///
  /// In en, this message translates to:
  /// **'Key questions not asked'**
  String get reportMissedHistory;

  /// No description provided for @reportMissedExam.
  ///
  /// In en, this message translates to:
  /// **'Key assessments not performed'**
  String get reportMissedExam;

  /// No description provided for @reportUnnecessary.
  ///
  /// In en, this message translates to:
  /// **'Assessments that added little here'**
  String get reportUnnecessary;

  /// No description provided for @reportManagement.
  ///
  /// In en, this message translates to:
  /// **'Management'**
  String get reportManagement;

  /// No description provided for @managementChosen.
  ///
  /// In en, this message translates to:
  /// **'Chosen'**
  String get managementChosen;

  /// No description provided for @managementNotChosen.
  ///
  /// In en, this message translates to:
  /// **'Not chosen'**
  String get managementNotChosen;

  /// No description provided for @managementAppropriate.
  ///
  /// In en, this message translates to:
  /// **'Appropriate'**
  String get managementAppropriate;

  /// No description provided for @managementAcceptable.
  ///
  /// In en, this message translates to:
  /// **'Acceptable'**
  String get managementAcceptable;

  /// No description provided for @managementUnnecessary.
  ///
  /// In en, this message translates to:
  /// **'Unnecessary'**
  String get managementUnnecessary;

  /// No description provided for @managementUnsafe.
  ///
  /// In en, this message translates to:
  /// **'Unsafe'**
  String get managementUnsafe;

  /// No description provided for @reportSummary.
  ///
  /// In en, this message translates to:
  /// **'Case summary'**
  String get reportSummary;

  /// No description provided for @reportTimeline.
  ///
  /// In en, this message translates to:
  /// **'Examination timeline'**
  String get reportTimeline;

  /// No description provided for @reportDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get reportDone;

  /// No description provided for @reportUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This report is unavailable because the case has changed since it was completed.'**
  String get reportUnavailable;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percent(int value);

  /// No description provided for @dictate.
  ///
  /// In en, this message translates to:
  /// **'Dictate'**
  String get dictate;

  /// No description provided for @encounterTabNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get encounterTabNote;

  /// No description provided for @noteIntro.
  ///
  /// In en, this message translates to:
  /// **'Write your SOAP note. Filling from your examination adds only what you asked and assessed; you can edit everything before submitting.'**
  String get noteIntro;

  /// No description provided for @noteFill.
  ///
  /// In en, this message translates to:
  /// **'Fill from my examination'**
  String get noteFill;

  /// No description provided for @noteSubjective.
  ///
  /// In en, this message translates to:
  /// **'Subjective'**
  String get noteSubjective;

  /// No description provided for @noteObjective.
  ///
  /// In en, this message translates to:
  /// **'Objective'**
  String get noteObjective;

  /// No description provided for @noteAssessment.
  ///
  /// In en, this message translates to:
  /// **'Assessment'**
  String get noteAssessment;

  /// No description provided for @notePlan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get notePlan;

  /// No description provided for @noteImpressionLine.
  ///
  /// In en, this message translates to:
  /// **'Impression: {impression}'**
  String noteImpressionLine(String impression);

  /// No description provided for @noteDifferentialsLine.
  ///
  /// In en, this message translates to:
  /// **'Differentials: {list}'**
  String noteDifferentialsLine(String list);

  /// No description provided for @sectionDocumentation.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get sectionDocumentation;

  /// No description provided for @reportNote.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get reportNote;

  /// No description provided for @reportNoteEmpty.
  ///
  /// In en, this message translates to:
  /// **'No note was written.'**
  String get reportNoteEmpty;

  /// No description provided for @noteFromExam.
  ///
  /// In en, this message translates to:
  /// **'From your examination'**
  String get noteFromExam;

  /// No description provided for @noteAddedByYou.
  ///
  /// In en, this message translates to:
  /// **'Added by you'**
  String get noteAddedByYou;

  /// No description provided for @reportNoteMissing.
  ///
  /// In en, this message translates to:
  /// **'Not documented'**
  String get reportNoteMissing;

  /// No description provided for @reportNoteInaccurate.
  ///
  /// In en, this message translates to:
  /// **'Inaccurate'**
  String get reportNoteInaccurate;

  /// No description provided for @reportNoteUnassessed.
  ///
  /// In en, this message translates to:
  /// **'Documented but not assessed'**
  String get reportNoteUnassessed;

  /// No description provided for @reportNoteUnassessedDetail.
  ///
  /// In en, this message translates to:
  /// **'You did not perform this in the encounter, so it should not be in your note.'**
  String get reportNoteUnassessedDetail;

  /// No description provided for @reportNoteExample.
  ///
  /// In en, this message translates to:
  /// **'Example note'**
  String get reportNoteExample;

  /// No description provided for @caseLevel.
  ///
  /// In en, this message translates to:
  /// **'Level'**
  String get caseLevel;

  /// No description provided for @levelBeginnerHelp.
  ///
  /// In en, this message translates to:
  /// **'Suggested questions, a list of relevant assessments, and a teaching note after each one.'**
  String get levelBeginnerHelp;

  /// No description provided for @levelIntermediateHelp.
  ///
  /// In en, this message translates to:
  /// **'Suggested questions on request and a searchable list of every assessment.'**
  String get levelIntermediateHelp;

  /// No description provided for @levelAdvancedHelp.
  ///
  /// In en, this message translates to:
  /// **'No suggestions. Name each question and assessment from memory; feedback comes after you submit.'**
  String get levelAdvancedHelp;

  /// No description provided for @encounterShowSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Show suggested questions'**
  String get encounterShowSuggestions;

  /// No description provided for @encounterRecallIntro.
  ///
  /// In en, this message translates to:
  /// **'Name an assessment to perform, such as a test or a structure to palpate. Only assessments in this case can be performed.'**
  String get encounterRecallIntro;

  /// No description provided for @encounterRecallHint.
  ///
  /// In en, this message translates to:
  /// **'Assessment to perform'**
  String get encounterRecallHint;

  /// No description provided for @encounterPerform.
  ///
  /// In en, this message translates to:
  /// **'Perform'**
  String get encounterPerform;

  /// No description provided for @encounterExamUnrecognized.
  ///
  /// In en, this message translates to:
  /// **'That assessment isn\'t available in this case. Check the name, or try another assessment.'**
  String get encounterExamUnrecognized;

  /// No description provided for @encounterExamAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'That could mean more than one assessment. Be more specific.'**
  String get encounterExamAmbiguous;

  /// No description provided for @encounterExamRepeat.
  ///
  /// In en, this message translates to:
  /// **'Already performed.'**
  String get encounterExamRepeat;

  /// No description provided for @teachingNote.
  ///
  /// In en, this message translates to:
  /// **'Teaching note'**
  String get teachingNote;

  /// No description provided for @reportLevel.
  ///
  /// In en, this message translates to:
  /// **'Level: {level}'**
  String reportLevel(String level);

  /// No description provided for @achievementFirstCase.
  ///
  /// In en, this message translates to:
  /// **'First case'**
  String get achievementFirstCase;

  /// No description provided for @achievementFirstCaseDesc.
  ///
  /// In en, this message translates to:
  /// **'Complete a clinical case.'**
  String get achievementFirstCaseDesc;

  /// No description provided for @achievementSafeCase.
  ///
  /// In en, this message translates to:
  /// **'Safe and thorough'**
  String get achievementSafeCase;

  /// No description provided for @achievementSafeCaseDesc.
  ///
  /// In en, this message translates to:
  /// **'Score 80% or more on a clinical case with no safety issue.'**
  String get achievementSafeCaseDesc;

  /// No description provided for @reportProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get reportProgress;

  /// No description provided for @reportXpEarned.
  ///
  /// In en, this message translates to:
  /// **'+{xp} XP'**
  String reportXpEarned(int xp);

  /// No description provided for @reportXpNote.
  ///
  /// In en, this message translates to:
  /// **'XP reflects activity, not clinical skill.'**
  String get reportXpNote;

  /// No description provided for @reportXpNone.
  ///
  /// In en, this message translates to:
  /// **'No new XP: this case already earned XP today.'**
  String get reportXpNone;

  /// No description provided for @reportMasteryChange.
  ///
  /// In en, this message translates to:
  /// **'{before} → {after}'**
  String reportMasteryChange(String before, String after);

  /// No description provided for @reportRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended lessons'**
  String get reportRecommended;

  /// No description provided for @masteryCases.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 clinical case} other{{count} clinical cases}}'**
  String masteryCases(int count);

  /// No description provided for @examsDemoBank.
  ///
  /// In en, this message translates to:
  /// **'Practice questions are demo content: original questions, not professionally reviewed and not taken from any official examination.'**
  String get examsDemoBank;

  /// No description provided for @examsResumeTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam in progress'**
  String get examsResumeTitle;

  /// No description provided for @examsResumeBody.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} answered'**
  String examsResumeBody(int answered, int total);

  /// No description provided for @examsResume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get examsResume;

  /// No description provided for @examsDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get examsDiscard;

  /// No description provided for @examsDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard the exam in progress? Its answers will be lost.'**
  String get examsDiscardConfirm;

  /// No description provided for @examsBaselineStart.
  ///
  /// In en, this message translates to:
  /// **'Start baseline'**
  String get examsBaselineStart;

  /// No description provided for @examsBaselineRetake.
  ///
  /// In en, this message translates to:
  /// **'Retake baseline'**
  String get examsBaselineRetake;

  /// No description provided for @examsBaselineRecommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended first. It shows your strengths and weaknesses by domain and builds your study plan.'**
  String get examsBaselineRecommended;

  /// No description provided for @examsBaselineOriginal.
  ///
  /// In en, this message translates to:
  /// **'Original baseline: {percent}% on {date}'**
  String examsBaselineOriginal(int percent, String date);

  /// No description provided for @examsBaselineReassess.
  ///
  /// In en, this message translates to:
  /// **'It has been {days} days since your last baseline. Retaking it shows your progress; your original result is kept.'**
  String examsBaselineReassess(int days);

  /// No description provided for @examsNewExam.
  ///
  /// In en, this message translates to:
  /// **'New practice exam'**
  String get examsNewExam;

  /// No description provided for @examsFormatQuick.
  ///
  /// In en, this message translates to:
  /// **'Quick'**
  String get examsFormatQuick;

  /// No description provided for @examsFormatShort.
  ///
  /// In en, this message translates to:
  /// **'Short'**
  String get examsFormatShort;

  /// No description provided for @examsFormatDomain.
  ///
  /// In en, this message translates to:
  /// **'Single domain'**
  String get examsFormatDomain;

  /// No description provided for @examsFormatMixed.
  ///
  /// In en, this message translates to:
  /// **'Mixed'**
  String get examsFormatMixed;

  /// No description provided for @examsFormatFull.
  ///
  /// In en, this message translates to:
  /// **'Full simulated exam'**
  String get examsFormatFull;

  /// No description provided for @examsFormatCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get examsFormatCustom;

  /// No description provided for @examsChooseDomain.
  ///
  /// In en, this message translates to:
  /// **'Domain'**
  String get examsChooseDomain;

  /// No description provided for @examsChooseDomains.
  ///
  /// In en, this message translates to:
  /// **'Domains'**
  String get examsChooseDomains;

  /// No description provided for @examsQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get examsQuestionCount;

  /// No description provided for @examsModeStudy.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get examsModeStudy;

  /// No description provided for @examsModeExam.
  ///
  /// In en, this message translates to:
  /// **'Exam'**
  String get examsModeExam;

  /// No description provided for @examsModeStudyHelp.
  ///
  /// In en, this message translates to:
  /// **'Feedback, explanations and hints after each question.'**
  String get examsModeStudyHelp;

  /// No description provided for @examsModeExamHelp.
  ///
  /// In en, this message translates to:
  /// **'No hints, feedback or grading until you submit.'**
  String get examsModeExamHelp;

  /// No description provided for @examsTimed.
  ///
  /// In en, this message translates to:
  /// **'Timed'**
  String get examsTimed;

  /// No description provided for @examsTimedHelp.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes for {count} questions. This is practice timing, not the official exam\'s.'**
  String examsTimedHelp(int minutes, int count);

  /// No description provided for @examsStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get examsStart;

  /// No description provided for @examsShortfall.
  ///
  /// In en, this message translates to:
  /// **'The demo bank has {available, plural, =1{1 question} other{{available} questions}} for this choice, so this exam will have {available} instead of {requested}.'**
  String examsShortfall(int available, int requested);

  /// No description provided for @examsNoQuestions.
  ///
  /// In en, this message translates to:
  /// **'No questions are available for this choice yet.'**
  String get examsNoQuestions;

  /// No description provided for @examsReplaceConfirm.
  ///
  /// In en, this message translates to:
  /// **'Starting a new exam discards the one in progress.'**
  String get examsReplaceConfirm;

  /// No description provided for @examsHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get examsHistory;

  /// No description provided for @examsHistoryItem.
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {correct} of {total} correct'**
  String examsHistoryItem(int percent, int correct, int total);

  /// No description provided for @examsKindBaseline.
  ///
  /// In en, this message translates to:
  /// **'Baseline'**
  String get examsKindBaseline;

  /// No description provided for @examsKindPractice.
  ///
  /// In en, this message translates to:
  /// **'Practice'**
  String get examsKindPractice;

  /// No description provided for @examsFocusNext.
  ///
  /// In en, this message translates to:
  /// **'Focus next'**
  String get examsFocusNext;

  /// No description provided for @examsPractiseDomain.
  ///
  /// In en, this message translates to:
  /// **'Practise this domain'**
  String get examsPractiseDomain;

  /// No description provided for @examsProgressByDomain.
  ///
  /// In en, this message translates to:
  /// **'Progress by domain'**
  String get examsProgressByDomain;

  /// No description provided for @examsDomainProgress.
  ///
  /// In en, this message translates to:
  /// **'{percent}% across {total} questions'**
  String examsDomainProgress(int percent, int total);

  /// No description provided for @examsDomainBaseline.
  ///
  /// In en, this message translates to:
  /// **'Baseline {percent}%'**
  String examsDomainBaseline(int percent);

  /// No description provided for @examsIntegrityTitle.
  ///
  /// In en, this message translates to:
  /// **'Before you begin'**
  String get examsIntegrityTitle;

  /// No description provided for @examsIntegrityStatement.
  ///
  /// In en, this message translates to:
  /// **'Please refrain from using outside resources, including textbooks, notes, search engines and artificial intelligence, when answering these questions. This assessment is designed to identify your current strengths and weaknesses so that MVP can personalize your learning experience.'**
  String get examsIntegrityStatement;

  /// No description provided for @examsIntegrityAgree.
  ///
  /// In en, this message translates to:
  /// **'I understand and will answer without outside resources'**
  String get examsIntegrityAgree;

  /// No description provided for @examsBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get examsBegin;

  /// No description provided for @examsQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total}'**
  String examsQuestionOf(int number, int total);

  /// No description provided for @examsFlag.
  ///
  /// In en, this message translates to:
  /// **'Flag for review'**
  String get examsFlag;

  /// No description provided for @examsUnflag.
  ///
  /// In en, this message translates to:
  /// **'Remove flag'**
  String get examsUnflag;

  /// No description provided for @examsFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get examsFlagged;

  /// No description provided for @examsNavigator.
  ///
  /// In en, this message translates to:
  /// **'All questions'**
  String get examsNavigator;

  /// No description provided for @examsPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get examsPrevious;

  /// No description provided for @examsNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get examsNext;

  /// No description provided for @examsReview.
  ///
  /// In en, this message translates to:
  /// **'Review and submit'**
  String get examsReview;

  /// No description provided for @examsCheck.
  ///
  /// In en, this message translates to:
  /// **'Check answer'**
  String get examsCheck;

  /// No description provided for @examsHint.
  ///
  /// In en, this message translates to:
  /// **'Show hint'**
  String get examsHint;

  /// No description provided for @examsHintLabel.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get examsHintLabel;

  /// No description provided for @examsExplanation.
  ///
  /// In en, this message translates to:
  /// **'Explanation'**
  String get examsExplanation;

  /// No description provided for @examsReferences.
  ///
  /// In en, this message translates to:
  /// **'References'**
  String get examsReferences;

  /// No description provided for @examsReferencesPending.
  ///
  /// In en, this message translates to:
  /// **'No references yet. They are added during professional review.'**
  String get examsReferencesPending;

  /// No description provided for @examsCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct answer: {answer}'**
  String examsCorrectAnswer(String answer);

  /// No description provided for @examsTimeRemaining.
  ///
  /// In en, this message translates to:
  /// **'{time} left'**
  String examsTimeRemaining(String time);

  /// No description provided for @examsTimeElapsed.
  ///
  /// In en, this message translates to:
  /// **'{time} elapsed'**
  String examsTimeElapsed(String time);

  /// No description provided for @examsAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get examsAnswered;

  /// No description provided for @examsUnanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get examsUnanswered;

  /// No description provided for @examsCurrent.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get examsCurrent;

  /// No description provided for @examsClearAnswer.
  ///
  /// In en, this message translates to:
  /// **'Clear answer'**
  String get examsClearAnswer;

  /// No description provided for @examsSubmitTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit exam?'**
  String get examsSubmitTitle;

  /// No description provided for @examsSubmitBody.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} questions answered.'**
  String examsSubmitBody(int answered, int total);

  /// No description provided for @examsSubmitUnanswered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 unanswered question will be marked incorrect.} other{{count} unanswered questions will be marked incorrect.}}'**
  String examsSubmitUnanswered(int count);

  /// No description provided for @examsSubmitFlagged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question is still flagged.} other{{count} questions are still flagged.}}'**
  String examsSubmitFlagged(int count);

  /// No description provided for @examsSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get examsSubmit;

  /// No description provided for @examsKeepWorking.
  ///
  /// In en, this message translates to:
  /// **'Keep working'**
  String get examsKeepWorking;

  /// No description provided for @examsTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time is up, so your exam was submitted.'**
  String get examsTimeUp;

  /// No description provided for @examsResultTitle.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get examsResultTitle;

  /// No description provided for @examsResultScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String examsResultScore(int correct, int total);

  /// No description provided for @examsResultPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String examsResultPercent(int percent);

  /// No description provided for @examsResultNotScaled.
  ///
  /// In en, this message translates to:
  /// **'Percentage of demo questions answered correctly. This is not an official BOC scaled score and does not predict your result.'**
  String get examsResultNotScaled;

  /// No description provided for @examsResultTime.
  ///
  /// In en, this message translates to:
  /// **'Time: {time}'**
  String examsResultTime(String time);

  /// No description provided for @examsResultPace.
  ///
  /// In en, this message translates to:
  /// **'About {time} per answered question'**
  String examsResultPace(String time);

  /// No description provided for @examsByDomain.
  ///
  /// In en, this message translates to:
  /// **'By domain'**
  String get examsByDomain;

  /// No description provided for @examsBySubject.
  ///
  /// In en, this message translates to:
  /// **'By subject'**
  String get examsBySubject;

  /// No description provided for @examsByRegion.
  ///
  /// In en, this message translates to:
  /// **'By body region'**
  String get examsByRegion;

  /// No description provided for @examsBySkill.
  ///
  /// In en, this message translates to:
  /// **'By clinical skill'**
  String get examsBySkill;

  /// No description provided for @examsByObjective.
  ///
  /// In en, this message translates to:
  /// **'By learning objective'**
  String get examsByObjective;

  /// No description provided for @examsVsBaseline.
  ///
  /// In en, this message translates to:
  /// **'Compared with your original baseline'**
  String get examsVsBaseline;

  /// No description provided for @examsChange.
  ///
  /// In en, this message translates to:
  /// **'{before}% → {after}%'**
  String examsChange(int before, int after);

  /// No description provided for @examsStudyPlan.
  ///
  /// In en, this message translates to:
  /// **'Your study plan'**
  String get examsStudyPlan;

  /// No description provided for @examsStudyPlanEmpty.
  ///
  /// In en, this message translates to:
  /// **'Every domain is at 80% or above. Keep practising with mixed exams.'**
  String get examsStudyPlanEmpty;

  /// No description provided for @examsStudyLessons.
  ///
  /// In en, this message translates to:
  /// **'Lessons to review'**
  String get examsStudyLessons;

  /// No description provided for @examsQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get examsQuestions;

  /// No description provided for @examsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get examsFilterAll;

  /// No description provided for @examsFilterIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get examsFilterIncorrect;

  /// No description provided for @examsFilterFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get examsFilterFlagged;

  /// No description provided for @examsYourAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer: {answer}'**
  String examsYourAnswer(String answer);

  /// No description provided for @examsNoAnswer.
  ///
  /// In en, this message translates to:
  /// **'Not answered'**
  String get examsNoAnswer;

  /// No description provided for @examsMissing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 question is no longer in the bank and was not scored.} other{{count} questions are no longer in the bank and were not scored.}}'**
  String examsMissing(int count);

  /// No description provided for @examsDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get examsDone;

  /// No description provided for @examsOriginalBaseline.
  ///
  /// In en, this message translates to:
  /// **'Original baseline'**
  String get examsOriginalBaseline;

  /// No description provided for @masteryExams.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 exam question} other{{count} exam questions}}'**
  String masteryExams(int count);

  /// No description provided for @examsCorrectOption.
  ///
  /// In en, this message translates to:
  /// **'Correct answer'**
  String get examsCorrectOption;

  /// No description provided for @examsYourChoice.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get examsYourChoice;

  /// No description provided for @examsQuestionNumber.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String examsQuestionNumber(int number);

  /// No description provided for @examsMode.
  ///
  /// In en, this message translates to:
  /// **'Mode'**
  String get examsMode;

  /// No description provided for @examsFormatTestlets.
  ///
  /// In en, this message translates to:
  /// **'Clinical testlets'**
  String get examsFormatTestlets;

  /// No description provided for @examsFormatTestletsHelp.
  ///
  /// In en, this message translates to:
  /// **'Scenarios with several questions each, asked together.'**
  String get examsFormatTestletsHelp;

  /// No description provided for @examsScenario.
  ///
  /// In en, this message translates to:
  /// **'Clinical scenario'**
  String get examsScenario;

  /// No description provided for @examsScenarioPart.
  ///
  /// In en, this message translates to:
  /// **'Question {number} of {total} in this scenario'**
  String examsScenarioPart(int number, int total);

  /// No description provided for @examsByTestlet.
  ///
  /// In en, this message translates to:
  /// **'By clinical scenario'**
  String get examsByTestlet;

  /// No description provided for @examsTestletRounding.
  ///
  /// In en, this message translates to:
  /// **'Scenarios are kept whole, so the exam can have a few questions fewer than chosen.'**
  String get examsTestletRounding;

  /// No description provided for @examsChooseSubjects.
  ///
  /// In en, this message translates to:
  /// **'Subjects'**
  String get examsChooseSubjects;

  /// No description provided for @examsSubjectsHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose none for every subject. A clinical scenario is included whole if any of its questions is in a chosen subject.'**
  String get examsSubjectsHelp;

  /// No description provided for @regionUS.
  ///
  /// In en, this message translates to:
  /// **'United States'**
  String get regionUS;

  /// No description provided for @regionCA.
  ///
  /// In en, this message translates to:
  /// **'Canada'**
  String get regionCA;

  /// No description provided for @regionMX.
  ///
  /// In en, this message translates to:
  /// **'Mexico'**
  String get regionMX;

  /// No description provided for @regionBR.
  ///
  /// In en, this message translates to:
  /// **'Brazil'**
  String get regionBR;

  /// No description provided for @regionAR.
  ///
  /// In en, this message translates to:
  /// **'Argentina'**
  String get regionAR;

  /// No description provided for @regionCO.
  ///
  /// In en, this message translates to:
  /// **'Colombia'**
  String get regionCO;

  /// No description provided for @regionCL.
  ///
  /// In en, this message translates to:
  /// **'Chile'**
  String get regionCL;

  /// No description provided for @regionES.
  ///
  /// In en, this message translates to:
  /// **'Spain'**
  String get regionES;

  /// No description provided for @regionGB.
  ///
  /// In en, this message translates to:
  /// **'United Kingdom'**
  String get regionGB;

  /// No description provided for @regionIE.
  ///
  /// In en, this message translates to:
  /// **'Ireland'**
  String get regionIE;

  /// No description provided for @regionFR.
  ///
  /// In en, this message translates to:
  /// **'France'**
  String get regionFR;

  /// No description provided for @regionIT.
  ///
  /// In en, this message translates to:
  /// **'Italy'**
  String get regionIT;

  /// No description provided for @regionDE.
  ///
  /// In en, this message translates to:
  /// **'Germany'**
  String get regionDE;

  /// No description provided for @regionJP.
  ///
  /// In en, this message translates to:
  /// **'Japan'**
  String get regionJP;

  /// No description provided for @regionCN.
  ///
  /// In en, this message translates to:
  /// **'China'**
  String get regionCN;

  /// No description provided for @regionAU.
  ///
  /// In en, this message translates to:
  /// **'Australia'**
  String get regionAU;

  /// No description provided for @regionNZ.
  ///
  /// In en, this message translates to:
  /// **'New Zealand'**
  String get regionNZ;

  /// No description provided for @regionOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get regionOther;

  /// No description provided for @settingsEntrySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Language, accessibility, privacy, downloads and more'**
  String get settingsEntrySubtitle;

  /// No description provided for @settingsLearning.
  ///
  /// In en, this message translates to:
  /// **'Learning'**
  String get settingsLearning;

  /// No description provided for @settingsRegion.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get settingsRegion;

  /// No description provided for @settingsDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get settingsDailyGoal;

  /// No description provided for @settingsDailyGoalValue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} minutes a day'**
  String settingsDailyGoalValue(int minutes);

  /// No description provided for @settingsExamDate.
  ///
  /// In en, this message translates to:
  /// **'Exam date'**
  String get settingsExamDate;

  /// No description provided for @settingsExamDateNone.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get settingsExamDateNone;

  /// No description provided for @settingsExamDateClear.
  ///
  /// In en, this message translates to:
  /// **'Clear exam date'**
  String get settingsExamDateClear;

  /// No description provided for @settingsLanguages.
  ///
  /// In en, this message translates to:
  /// **'Languages'**
  String get settingsLanguages;

  /// No description provided for @settingsAppLanguage.
  ///
  /// In en, this message translates to:
  /// **'App language'**
  String get settingsAppLanguage;

  /// No description provided for @settingsContentLanguage.
  ///
  /// In en, this message translates to:
  /// **'Content language'**
  String get settingsContentLanguage;

  /// No description provided for @settingsSpeechLanguage.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition language'**
  String get settingsSpeechLanguage;

  /// No description provided for @settingsSameAsApp.
  ///
  /// In en, this message translates to:
  /// **'Same as app language'**
  String get settingsSameAsApp;

  /// No description provided for @settingsSameAsContent.
  ///
  /// In en, this message translates to:
  /// **'Same as content language'**
  String get settingsSameAsContent;

  /// No description provided for @settingsLanguagesNote.
  ///
  /// In en, this message translates to:
  /// **'Content not yet available in the chosen language is shown in English. Translations are not professionally reviewed yet.'**
  String get settingsLanguagesNote;

  /// No description provided for @settingsAccessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get settingsAccessibility;

  /// No description provided for @settingsTextSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// No description provided for @settingsTextSizeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsTextSizeSystem;

  /// No description provided for @settingsTextSizeHelp.
  ///
  /// In en, this message translates to:
  /// **'Larger sizes are applied on top of your device\'s text size.'**
  String get settingsTextSizeHelp;

  /// No description provided for @settingsReduceMotion.
  ///
  /// In en, this message translates to:
  /// **'Reduce motion'**
  String get settingsReduceMotion;

  /// No description provided for @settingsReduceMotionHelp.
  ///
  /// In en, this message translates to:
  /// **'Turns off page animations. Your device\'s reduce-motion setting is always followed.'**
  String get settingsReduceMotionHelp;

  /// No description provided for @settingsVoiceAlternative.
  ///
  /// In en, this message translates to:
  /// **'Every voice feature has a typed alternative, and nothing requires precise touch: lists and buttons work with screen readers and keyboards.'**
  String get settingsVoiceAlternative;

  /// No description provided for @settingsPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacy;

  /// No description provided for @settingsVoiceProcessing.
  ///
  /// In en, this message translates to:
  /// **'Voice processing'**
  String get settingsVoiceProcessing;

  /// No description provided for @settingsVoiceAccepted.
  ///
  /// In en, this message translates to:
  /// **'You accepted the voice notice on {date}.'**
  String settingsVoiceAccepted(String date);

  /// No description provided for @settingsVoiceNotAccepted.
  ///
  /// In en, this message translates to:
  /// **'Not accepted. The notice is shown the first time you use the microphone.'**
  String get settingsVoiceNotAccepted;

  /// No description provided for @settingsVoiceWithdraw.
  ///
  /// In en, this message translates to:
  /// **'Withdraw'**
  String get settingsVoiceWithdraw;

  /// No description provided for @settingsVoiceWithdrawn.
  ///
  /// In en, this message translates to:
  /// **'Voice input is off until you accept the notice again.'**
  String get settingsVoiceWithdrawn;

  /// No description provided for @settingsLocalData.
  ///
  /// In en, this message translates to:
  /// **'Your profile, progress, cases and exams are stored only on this device. Nothing is sent to a server in this build.'**
  String get settingsLocalData;

  /// No description provided for @settingsExport.
  ///
  /// In en, this message translates to:
  /// **'Export my data'**
  String get settingsExport;

  /// No description provided for @settingsExportTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get settingsExportTitle;

  /// No description provided for @settingsExportBody.
  ///
  /// In en, this message translates to:
  /// **'{tables} tables, {rows} records. Copy the JSON to keep it.'**
  String settingsExportBody(int tables, int rows);

  /// No description provided for @settingsCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get settingsCopy;

  /// No description provided for @settingsCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get settingsCopied;

  /// No description provided for @settingsDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete my learning data'**
  String get settingsDelete;

  /// No description provided for @settingsDeleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete all progress, answers, reviews, achievements, cases and exams on this device? This cannot be undone. Your profile, settings and access are kept.'**
  String get settingsDeleteConfirm;

  /// No description provided for @settingsDeleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get settingsDeleteAction;

  /// No description provided for @settingsDeleted.
  ///
  /// In en, this message translates to:
  /// **'Your learning data was deleted.'**
  String get settingsDeleted;

  /// No description provided for @settingsDownloads.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get settingsDownloads;

  /// No description provided for @settingsDownloadsNote.
  ///
  /// In en, this message translates to:
  /// **'Content is bundled with the app in this build. Downloading, updating and removing packages will arrive with the content service.'**
  String get settingsDownloadsNote;

  /// No description provided for @settingsPackage.
  ///
  /// In en, this message translates to:
  /// **'Version {version} · {items} items · {channel}'**
  String settingsPackage(int version, int items, String channel);

  /// No description provided for @settingsAccount.
  ///
  /// In en, this message translates to:
  /// **'Access and account'**
  String get settingsAccount;

  /// No description provided for @settingsAccountNote.
  ///
  /// In en, this message translates to:
  /// **'Accounts and sync are not available in this build.'**
  String get settingsAccountNote;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsInAppNote.
  ///
  /// In en, this message translates to:
  /// **'These updates are shown in the app. Notifications on your device need the notification service, which is not connected in this build.'**
  String get notificationsInAppNote;

  /// No description provided for @inboxReviewsBody.
  ///
  /// In en, this message translates to:
  /// **'Reviewing now keeps what you\'ve learned.'**
  String get inboxReviewsBody;

  /// No description provided for @inboxDailyCaseBody.
  ///
  /// In en, this message translates to:
  /// **'Today\'s clinical case is ready.'**
  String get inboxDailyCaseBody;

  /// No description provided for @inboxCaseInProgress.
  ///
  /// In en, this message translates to:
  /// **'Case in progress: {title}'**
  String inboxCaseInProgress(String title);

  /// No description provided for @inboxCaseInProgressBody.
  ///
  /// In en, this message translates to:
  /// **'Continue where you stopped.'**
  String get inboxCaseInProgressBody;

  /// No description provided for @inboxExamInProgressBody.
  ///
  /// In en, this message translates to:
  /// **'{answered} of {total} answered. Continue where you stopped.'**
  String inboxExamInProgressBody(int answered, int total);

  /// No description provided for @inboxBaselineTitle.
  ///
  /// In en, this message translates to:
  /// **'Baseline assessment available'**
  String get inboxBaselineTitle;

  /// No description provided for @inboxBaselineBody.
  ///
  /// In en, this message translates to:
  /// **'It shows your strengths and weaknesses by domain.'**
  String get inboxBaselineBody;

  /// No description provided for @inboxReassessTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a new baseline'**
  String get inboxReassessTitle;

  /// No description provided for @inboxAchievementTitle.
  ///
  /// In en, this message translates to:
  /// **'Achievement: {title}'**
  String inboxAchievementTitle(String title);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'de',
    'en',
    'es',
    'fr',
    'it',
    'ja',
    'pt',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'es':
      {
        switch (locale.countryCode) {
          case 'ES':
            return AppLocalizationsEsEs();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
