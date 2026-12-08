import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mvp_sports_medicine/app/locales.dart';
import 'package:mvp_sports_medicine/features/learn/domain/curriculum.dart';
import 'package:mvp_sports_medicine/features/onboarding/application/onboarding_controller.dart';
import 'package:mvp_sports_medicine/features/profile/domain/user_profile.dart';
import 'package:material_ui/material_ui.dart' show Locale;

import '../support/harness.dart';

void main() {
  late ProviderContainer container;
  OnboardingController c() =>
      container.read(onboardingControllerProvider.notifier);
  OnboardingDraft d() => container.read(onboardingControllerProvider);

  setUp(() => container = ProviderContainer());
  tearDown(() => container.dispose());

  test('required steps block progress until answered', () {
    c().next(); // welcome -> language (preselected from device)
    expect(d().step, OnboardingStep.language);
    c().next();
    expect(d().step, OnboardingStep.region);
    c().next();
    expect(d().step, OnboardingStep.region, reason: 'region is required');
    c().update((x) => x.copyWith(region: 'US'));
    c().next();
    expect(d().step, OnboardingStep.profession);
    c().next();
    expect(d().step, OnboardingStep.profession);
  });

  test('optional steps can be passed without answers', () {
    c().update(
      (x) => x.copyWith(
        step: OnboardingStep.examDate,
        region: 'ES',
        profession: Profession.physiotherapy,
        learnerStatus: LearnerStatus.practicing,
        objectives: {LearningObjectiveKind.retention},
      ),
    );
    c().next();
    c().next();
    c().next();
    c().next();
    expect(d().step, OnboardingStep.trial);
    final p = c().toProfile(testNow);
    expect(p.examDate, isNull);
    expect(p.researchInterests, isEmpty);
    expect(p.notifyDailyCase, isFalse, reason: 'notifications are opt-in');
  });

  test('profile cannot be built from an incomplete draft', () {
    expect(() => c().toProfile(testNow), throwsStateError);
  });

  test('device locales map to launch locales', () {
    expect(matchSupportedTag(const Locale('es', 'MX')), 'es-419');
    expect(matchSupportedTag(const Locale('es', 'ES')), 'es-ES');
    expect(matchSupportedTag(const Locale('pt', 'PT')), 'pt-BR');
    expect(matchSupportedTag(const Locale('zh', 'TW')), 'zh-CN');
    expect(matchSupportedTag(const Locale('ko', 'KR')), 'en-US');
    expect(matchSupportedTag(const Locale('de', 'DE')), 'de-DE');
  });
}
