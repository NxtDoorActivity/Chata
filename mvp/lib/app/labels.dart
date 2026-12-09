import '../features/learn/domain/curriculum.dart';
import '../features/profile/domain/user_profile.dart';
import '../l10n/generated/app_localizations.dart';

/// Localized labels for domain enums.
extension DomainLabels on AppLocalizations {
  String profession(Profession p) => switch (p) {
    Profession.athleticTraining => professionAthleticTraining,
    Profession.physiotherapy => professionPhysiotherapy,
  };

  String learnerStatus(LearnerStatus s) => switch (s) {
    LearnerStatus.undergraduate => statusUndergraduate,
    LearnerStatus.graduate => statusGraduate,
    LearnerStatus.examCandidate => statusExamCandidate,
    LearnerStatus.recentlyCertified => statusRecentlyCertified,
    LearnerStatus.practicing => statusPracticing,
  };

  String objective(LearningObjectiveKind o) => switch (o) {
    LearningObjectiveKind.academic => objectiveAcademic,
    LearningObjectiveKind.certification => objectiveCertification,
    LearningObjectiveKind.retention => objectiveRetention,
    LearningObjectiveKind.clinicalReasoning => objectiveClinicalReasoning,
    LearningObjectiveKind.evidenceBasedPractice => objectiveEbp,
  };

  String interest(ResearchInterest i) => switch (i) {
    ResearchInterest.orthopedicInjuries => interestOrthopedicInjuries,
    ResearchInterest.rehabilitation => interestRehabilitation,
    ResearchInterest.sportsMedicine => interestSportsMedicine,
    ResearchInterest.biomechanics => interestBiomechanics,
    ResearchInterest.pharmacology => interestPharmacology,
    ResearchInterest.emergencyMedicine => interestEmergencyMedicine,
    ResearchInterest.neurologicalRehabilitation =>
      interestNeurologicalRehabilitation,
    ResearchInterest.strengthConditioning => interestStrengthConditioning,
    ResearchInterest.sportsNutrition => interestSportsNutrition,
    ResearchInterest.therapeuticModalities => interestTherapeuticModalities,
    ResearchInterest.injuryPrevention => interestInjuryPrevention,
    ResearchInterest.mentalHealth => interestMentalHealth,
    ResearchInterest.generalMedicalConditions =>
      interestGeneralMedicalConditions,
  };

  String difficulty(String d) => switch (d) {
    'beginner' => difficultyBeginner,
    'intermediate' => difficultyIntermediate,
    'advanced' => difficultyAdvanced,
    _ => d,
  };

  /// Region names in the interface language (codes from `regionCodes`).
  String region(String code) => switch (code) {
    'US' => regionUS,
    'CA' => regionCA,
    'MX' => regionMX,
    'BR' => regionBR,
    'AR' => regionAR,
    'CO' => regionCO,
    'CL' => regionCL,
    'ES' => regionES,
    'GB' => regionGB,
    'IE' => regionIE,
    'FR' => regionFR,
    'IT' => regionIT,
    'DE' => regionDE,
    'JP' => regionJP,
    'CN' => regionCN,
    'AU' => regionAU,
    'NZ' => regionNZ,
    _ => regionOther,
  };
}
