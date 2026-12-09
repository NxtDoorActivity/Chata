import '../../../core/theme/mvp_tokens.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../domain/case_report.dart';
import '../domain/clinical_case.dart';

String examCategoryLabel(AppLocalizations l, ExamCategory c) => switch (c) {
  ExamCategory.observation => l.examObservation,
  ExamCategory.palpation => l.examPalpation,
  ExamCategory.rom => l.examRom,
  ExamCategory.strength => l.examStrength,
  ExamCategory.specialTest => l.examSpecialTest,
  ExamCategory.neuro => l.examNeuro,
};

/// Palpation findings use the spec's finding colours and icons.
FindingKind? findingKindOf(ExamItem x) => switch (x.palpation) {
  PalpationFinding.pointTender => FindingKind.pointTender,
  PalpationFinding.diffuseTender => FindingKind.diffuseTender,
  PalpationFinding.alteredSensation => FindingKind.alteredSensation,
  PalpationFinding.normal => FindingKind.normal,
  null => null,
};

/// The text equivalent of a finding's colour and icon.
String findingLabel(AppLocalizations l, ExamItem x) => switch (x.palpation) {
  PalpationFinding.pointTender => l.findingPointTender,
  PalpationFinding.diffuseTender => l.findingDiffuseTender,
  PalpationFinding.alteredSensation => l.findingAlteredSensation,
  PalpationFinding.normal => l.findingNormal,
  null => x.abnormal ? l.findingAbnormal : l.findingNormal,
};

String sectionLabel(AppLocalizations l, ReportSection s) => switch (s) {
  ReportSection.history => l.sectionHistory,
  ReportSection.exam => l.sectionExam,
  ReportSection.reasoning => l.sectionReasoning,
  ReportSection.management => l.sectionManagement,
  ReportSection.documentation => l.sectionDocumentation,
};

String safetyLabel(AppLocalizations l, SafetyIssueKind k) => switch (k) {
  SafetyIssueKind.unsafeAction => l.safetyUnsafeAction,
  SafetyIssueKind.contraindicatedAssessment => l.safetyContraindicated,
  SafetyIssueKind.missedCritical => l.safetyMissedCritical,
  SafetyIssueKind.missedRedFlag => l.safetyMissedRedFlag,
};

String managementKindLabel(AppLocalizations l, ManagementKind k) => switch (k) {
  ManagementKind.appropriate => l.managementAppropriate,
  ManagementKind.acceptable => l.managementAcceptable,
  ManagementKind.unnecessary => l.managementUnnecessary,
  ManagementKind.unsafe => l.managementUnsafe,
};

String soapLabel(AppLocalizations l, SoapSection s) => switch (s) {
  SoapSection.subjective => l.noteSubjective,
  SoapSection.objective => l.noteObjective,
  SoapSection.assessment => l.noteAssessment,
  SoapSection.plan => l.notePlan,
};

String difficultyHelp(AppLocalizations l, CaseDifficulty d) => switch (d) {
  CaseDifficulty.beginner => l.levelBeginnerHelp,
  CaseDifficulty.intermediate => l.levelIntermediateHelp,
  CaseDifficulty.advanced => l.levelAdvancedHelp,
};
