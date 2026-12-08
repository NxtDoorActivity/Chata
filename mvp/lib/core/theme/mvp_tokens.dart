import 'package:material_ui/material_ui.dart';

import 'mvp_colors.dart';

/// Semantic colour tokens. Every clinical finding colour has a matching
/// label and icon in [FindingKind] so colour is never the only signal.
@immutable
class MvpTokens extends ThemeExtension<MvpTokens> {
  const MvpTokens({
    required this.textPrimary,
    required this.textSecondary,
    required this.background,
    required this.surface,
    required this.surfaceElevated,
    required this.border,
    required this.success,
    required this.warning,
    required this.error,
    required this.selection,
    required this.onSelection,
    required this.brandAccent,
    required this.findingPointTender,
    required this.findingDiffuseTender,
    required this.findingAlteredSensation,
    required this.findingNormal,
    required this.findingNotAssessed,
  });

  final Color textPrimary;
  final Color textSecondary;
  final Color background;
  final Color surface;
  final Color surfaceElevated;
  final Color border;
  final Color success;
  final Color warning;
  final Color error;
  final Color selection;
  final Color onSelection;
  final Color brandAccent;
  final Color findingPointTender;
  final Color findingDiffuseTender;
  final Color findingAlteredSensation;
  final Color findingNormal;
  final Color findingNotAssessed;

  static const light = MvpTokens(
    textPrimary: MvpBrand.midnightNavy,
    textSecondary: Color(0xFF486581),
    background: MvpBrand.coolGray,
    surface: MvpBrand.clinicalWhite,
    surfaceElevated: MvpBrand.clinicalWhite,
    border: Color(0xFFD9E2EC),
    success: Color(0xFF067647),
    warning: Color(0xFFB54708),
    error: Color(0xFFB42318),
    selection: MvpBrand.tealStrong,
    onSelection: MvpBrand.clinicalWhite,
    brandAccent: MvpBrand.medicalTeal,
    findingPointTender: Color(0xFFB42318),
    findingDiffuseTender: Color(0xFFC4320A),
    findingAlteredSensation: Color(0xFF1D4ED8),
    findingNormal: MvpBrand.tealStrong,
    findingNotAssessed: Color(0xFF627D98),
  );

  static const dark = MvpTokens(
    textPrimary: MvpBrand.coolGray,
    textSecondary: Color(0xFFB6C4D2),
    background: MvpBrand.navyDeep,
    surface: MvpBrand.midnightNavy,
    surfaceElevated: MvpBrand.navyRaised,
    border: Color(0xFF243B53),
    success: Color(0xFF75E0A7),
    warning: Color(0xFFFEC84B),
    error: Color(0xFFFDA29B),
    selection: MvpBrand.softMint,
    onSelection: MvpBrand.navyDeep,
    brandAccent: MvpBrand.creamGold,
    findingPointTender: Color(0xFFFDA29B),
    findingDiffuseTender: Color(0xFFF79009),
    findingAlteredSensation: Color(0xFF93C5FD),
    findingNormal: MvpBrand.softMint,
    findingNotAssessed: Color(0xFF9AA9B8),
  );

  @override
  MvpTokens copyWith() => this;

  @override
  MvpTokens lerp(MvpTokens? other, double t) {
    if (other == null) return this;
    Color l(Color a, Color b) => Color.lerp(a, b, t)!;
    return MvpTokens(
      textPrimary: l(textPrimary, other.textPrimary),
      textSecondary: l(textSecondary, other.textSecondary),
      background: l(background, other.background),
      surface: l(surface, other.surface),
      surfaceElevated: l(surfaceElevated, other.surfaceElevated),
      border: l(border, other.border),
      success: l(success, other.success),
      warning: l(warning, other.warning),
      error: l(error, other.error),
      selection: l(selection, other.selection),
      onSelection: l(onSelection, other.onSelection),
      brandAccent: l(brandAccent, other.brandAccent),
      findingPointTender: l(findingPointTender, other.findingPointTender),
      findingDiffuseTender: l(findingDiffuseTender, other.findingDiffuseTender),
      findingAlteredSensation: l(
        findingAlteredSensation,
        other.findingAlteredSensation,
      ),
      findingNormal: l(findingNormal, other.findingNormal),
      findingNotAssessed: l(findingNotAssessed, other.findingNotAssessed),
    );
  }
}

/// Clinical finding categories from spec §18.5, each with a colour,
/// an icon and a text label.
enum FindingKind {
  pointTender(Icons.adjust),
  diffuseTender(Icons.blur_on),
  alteredSensation(Icons.grain),
  normal(Icons.check_circle_outline),
  notAssessed(Icons.radio_button_unchecked);

  const FindingKind(this.icon);
  final IconData icon;

  Color color(MvpTokens t) => switch (this) {
    pointTender => t.findingPointTender,
    diffuseTender => t.findingDiffuseTender,
    alteredSensation => t.findingAlteredSensation,
    normal => t.findingNormal,
    notAssessed => t.findingNotAssessed,
  };
}

extension MvpTokensX on BuildContext {
  MvpTokens get tokens => Theme.of(this).extension<MvpTokens>()!;
}
