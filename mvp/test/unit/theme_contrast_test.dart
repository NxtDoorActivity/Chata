import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mvp_sports_medicine/core/theme/mvp_colors.dart';
import 'package:mvp_sports_medicine/core/theme/mvp_tokens.dart';

double _luminance(Color c) {
  double ch(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * ch(c.r) + 0.7152 * ch(c.g) + 0.0722 * ch(c.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a), lb = _luminance(b);
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

void main() {
  for (final (name, t) in [
    ('light', MvpTokens.light),
    ('dark', MvpTokens.dark),
  ]) {
    group('$name tokens meet WCAG AA (4.5:1) for text', () {
      final surfaces = {'background': t.background, 'surface': t.surface};
      final texts = {
        'textPrimary': t.textPrimary,
        'textSecondary': t.textSecondary,
        'success': t.success,
        'warning': t.warning,
        'error': t.error,
        'selection': t.selection,
        'findingPointTender': t.findingPointTender,
        'findingDiffuseTender': t.findingDiffuseTender,
        'findingAlteredSensation': t.findingAlteredSensation,
        'findingNormal': t.findingNormal,
      };
      for (final s in surfaces.entries) {
        for (final x in texts.entries) {
          test('${x.key} on ${s.key}', () {
            expect(contrast(x.value, s.value), greaterThanOrEqualTo(4.5));
          });
        }
      }
      test('onSelection on selection', () {
        expect(contrast(t.onSelection, t.selection), greaterThanOrEqualTo(4.5));
      });
      test('not-assessed marker is a visible non-text element (3:1)', () {
        expect(
          contrast(t.findingNotAssessed, t.surface),
          greaterThanOrEqualTo(3),
        );
      });
    });
  }

  test('logo colours keep strong contrast', () {
    expect(contrast(MvpBrand.creamGold, MvpBrand.midnightNavy), greaterThan(7));
  });

  test('finding kinds each have a distinct icon', () {
    final icons = FindingKind.values.map((k) => k.icon).toSet();
    expect(icons, hasLength(FindingKind.values.length));
  });
}
