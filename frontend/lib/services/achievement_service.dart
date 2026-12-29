/// Kontrak & implementasi Supabase-native untuk modul Achievement (gamifikasi).
library;

import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/config/supabase_config.dart';
import '../models/user/achievement.dart';

abstract class AchievementService {
  Future<List<Achievement>> getUserAchievements(String userId);
}

class SupabaseAchievementService implements AchievementService {
  final SupabaseClient _client;

  SupabaseAchievementService({SupabaseClient? client})
    : _client = client ?? SupabaseConfig.client;

  String _resolveUserId(String userId) {
    final trimmed = userId.trim();
    if (trimmed.isNotEmpty) return trimmed;
    return _client.auth.currentUser?.id ?? '';
  }

  @override
  Future<List<Achievement>> getUserAchievements(String userId) async {
    final targetId = _resolveUserId(userId);
    if (targetId.isEmpty) return [];

    final (masterRows, userRows) = await (
      _client
          .from('achievements')
          .select(
            'id, name, description, icon_url, rule_type, rule_value, '
            'achievement_rewards(vouchers(code, title))',
          )
          .order('rule_type', ascending: false)
          .order('rule_value', ascending: true),
      _client
          .from('user_achievements')
          .select('achievement_id, acquired_at')
          .eq('user_data_id', targetId),
    ).wait;

    final unlockedMap = <String, DateTime>{};
    for (final raw in (userRows as List<dynamic>)) {
      if (raw is! Map<String, dynamic>) continue;
      final achId = raw['achievement_id']?.toString() ?? '';
      final dt = DateTime.tryParse(raw['acquired_at']?.toString() ?? '');
      if (achId.isNotEmpty && dt != null) {
        unlockedMap[achId] = dt.toLocal();
      }
    }

    final result = <Achievement>[];
    for (final raw in (masterRows as List<dynamic>)) {
      if (raw is! Map<String, dynamic>) continue;
      final id = raw['id']?.toString() ?? '';
      if (id.isEmpty) continue;

      String? rewardTitle;
      String? rewardCode;
      final rewards = raw['achievement_rewards'];
      if (rewards is List && rewards.isNotEmpty) {
        final firstReward = rewards.first;
        if (firstReward is Map<String, dynamic>) {
          final voucher = firstReward['vouchers'];
          if (voucher is Map<String, dynamic>) {
            rewardTitle = voucher['title']?.toString();
            rewardCode = voucher['code']?.toString();
          }
        }
      }

      result.add(
        Achievement(
          id: id,
          name: raw['name']?.toString() ?? '',
          description: raw['description']?.toString() ?? '',
          iconUrl: raw['icon_url']?.toString(),
          ruleType: AchievementRuleType.fromDb(raw['rule_type']?.toString()),
          ruleValue: (raw['rule_value'] as num?)?.toInt() ?? 1,
          rewardVoucherTitle: rewardTitle,
          rewardVoucherCode: rewardCode,
          acquiredAt: unlockedMap[id],
        ),
      );
    }

    return result;
  }
}
