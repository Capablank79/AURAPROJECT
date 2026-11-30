import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/models/profile_model.dart';
import '../../../core/providers/app_providers.dart';

class GraderQuotaState {
  const GraderQuotaState({
    required this.usedToday,
    required this.dailyLimit,
    required this.isUnlimited,
  });

  final int usedToday;
  final int dailyLimit;
  final bool isUnlimited;

  int get remaining =>
      isUnlimited ? dailyLimit : (dailyLimit - usedToday).clamp(0, dailyLimit);

  bool get canGrade => isUnlimited || usedToday < dailyLimit;
}

class GraderQuotaService {
  GraderQuotaService(this._preferences, {DateTime Function()? nowProvider})
    : _nowProvider = nowProvider ?? DateTime.now;

  static const int freeDailyLimit = 2;
  static const _dateKey = 'grader_quota_date';
  static const _countKey = 'grader_quota_count';

  final SharedPreferences _preferences;
  final DateTime Function() _nowProvider;

  String _todayIso() {
    final now = _nowProvider();
    final y = now.year.toString().padLeft(4, '0');
    final m = now.month.toString().padLeft(2, '0');
    final d = now.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  GraderQuotaState readState(ProfileModel? profile) {
    final unlimited = (profile?.isPro ?? false) || (profile?.isAdmin ?? false);
    final today = _todayIso();
    final savedDate = _preferences.getString(_dateKey);
    final count = savedDate == today ? (_preferences.getInt(_countKey) ?? 0) : 0;
    return GraderQuotaState(
      usedToday: count,
      dailyLimit: freeDailyLimit,
      isUnlimited: unlimited,
    );
  }

  Future<bool> consumeAttempt(ProfileModel? profile) async {
    final current = readState(profile);
    if (current.isUnlimited) {
      return true;
    }
    if (!current.canGrade) {
      return false;
    }
    await _preferences.setString(_dateKey, _todayIso());
    await _preferences.setInt(_countKey, current.usedToday + 1);
    return true;
  }
}

final graderQuotaServiceProvider = Provider<GraderQuotaService>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return GraderQuotaService(prefs);
});
