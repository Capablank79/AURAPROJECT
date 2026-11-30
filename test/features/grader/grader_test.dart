import 'package:aura_deck/core/models/profile_model.dart';
import 'package:aura_deck/features/grader/data/grader_quota_service.dart';
import 'package:aura_deck/features/grader/domain/centering_calculator.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('CenteringCalculator', () {
    test('evaluates 50/50 centering as PSA 10 and BGS 10 Black Label', () {
      final result = CenteringCalculator.calculate(
        outerRect: const CenteringRect(left: 0.1, top: 0.1, right: 0.9, bottom: 0.9),
        innerRect: const CenteringRect(left: 0.2, top: 0.2, right: 0.8, bottom: 0.8),
      );

      expect(result.leftPercent, 50);
      expect(result.rightPercent, 50);
      expect(result.topPercent, 50);
      expect(result.bottomPercent, 50);
      expect(result.psaTier, PsaGradeTier.psa10);
      expect(result.bgsTier, BgsGradeTier.bgs10Black);
    });

    test('evaluates 60/40 worst axis as PSA 9 and BGS 9', () {
      final result = CenteringCalculator.calculate(
        outerRect: const CenteringRect(left: 0.0, top: 0.0, right: 1.0, bottom: 1.0),
        innerRect: const CenteringRect(left: 0.12, top: 0.10, right: 0.92, bottom: 0.90),
      );

      expect(result.leftPercent, 60);
      expect(result.rightPercent, 40);
      expect(result.psaTier, PsaGradeTier.psa9);
      expect(result.bgsTier, BgsGradeTier.bgs9);
    });

    test('evaluates > 65/35 as PSA 7 or lower', () {
      final result = CenteringCalculator.calculate(
        outerRect: const CenteringRect(left: 0.0, top: 0.0, right: 1.0, bottom: 1.0),
        innerRect: const CenteringRect(left: 0.14, top: 0.10, right: 0.94, bottom: 0.90),
      );

      expect(result.leftPercent, 70);
      expect(result.rightPercent, 30);
      expect(result.psaTier, PsaGradeTier.psa7OrLower);
    });
  });

  group('GraderQuotaService', () {
    test('enforces 2 free checks per day and resets on next day', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      var currentDay = DateTime(2026, 11, 28);
      final service = GraderQuotaService(prefs, nowProvider: () => currentDay);
      final freeProfile = ProfileModel(
        id: 'u1',
        username: 'freeuser',
        preferredLanguage: 'es',
        isPro: false,
        isAdmin: false,
        extraBinderCredits: 0,
        createdAt: DateTime.utc(2026),
      );

      expect(service.readState(freeProfile).remaining, 2);
      expect(await service.consumeAttempt(freeProfile), isTrue);
      expect(await service.consumeAttempt(freeProfile), isTrue);
      expect(await service.consumeAttempt(freeProfile), isFalse);
      expect(service.readState(freeProfile).remaining, 0);

      currentDay = DateTime(2026, 11, 29);
      expect(service.readState(freeProfile).remaining, 2);
      expect(await service.consumeAttempt(freeProfile), isTrue);
    });

    test('allows unlimited checks for Pro users', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final service = GraderQuotaService(prefs);
      final proProfile = ProfileModel(
        id: 'u2',
        username: 'prouser',
        preferredLanguage: 'es',
        isPro: true,
        isAdmin: false,
        extraBinderCredits: 0,
        createdAt: DateTime.utc(2026),
      );

      expect(service.readState(proProfile).isUnlimited, isTrue);
      expect(await service.consumeAttempt(proProfile), isTrue);
      expect(await service.consumeAttempt(proProfile), isTrue);
      expect(await service.consumeAttempt(proProfile), isTrue);
    });
  });
}
