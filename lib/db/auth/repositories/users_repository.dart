import 'package:nimazapp/db/auth/models/user_profile_model.dart';
import 'package:nimazapp/db/core/supabase_service.dart';

class UsersRepository {
  const UsersRepository();

  static const _table = 'users';

  Future<UserProfileModel?> fetchProfile(String userId) async {
    final data = await SupabaseService.client
        .from(_table)
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (data == null) return null;
    return UserProfileModel.fromJson(data);
  }

  Future<void> upsertProfile({
    required String id,
    required String email,
    required String fullName,
    String phone = '',
    String city = '',
  }) async {
    await SupabaseService.client.from(_table).upsert({
      'id': id,
      'email': email,
      'full_name': fullName,
      'phone': phone,
      'city': city,
    });
  }

  Future<void> updateProfile({
    required String id,
    required String fullName,
    required String phone,
    required String city,
    double? latitude,
    double? longitude,
    int? prayerCalcMethod,
  }) async {
    final payload = <String, dynamic>{
      'full_name': fullName,
      'phone': phone,
      'city': city,
    };
    if (latitude != null) payload['latitude'] = latitude;
    if (longitude != null) payload['longitude'] = longitude;
    if (prayerCalcMethod != null) payload['prayer_calc_method'] = prayerCalcMethod;

    await SupabaseService.client.from(_table).update(payload).eq('id', id);
  }

  Future<void> updatePrayerCalcMethod({
    required String id,
    required int method,
  }) async {
    await SupabaseService.client.from(_table).update({
      'prayer_calc_method': method,
    }).eq('id', id);
  }

  Future<void> updatePrayerPreferences({
    required String id,
    int? asrJuristic,
    int? iqamahOffset,
    bool? mosqueMode,
  }) async {
    final payload = <String, dynamic>{};
    if (asrJuristic != null) payload['asr_juristic_method'] = asrJuristic;
    if (iqamahOffset != null) payload['iqamah_offset_minutes'] = iqamahOffset;
    if (mosqueMode != null) payload['mosque_mode_enabled'] = mosqueMode;
    if (payload.isEmpty) return;
    await SupabaseService.client.from(_table).update(payload).eq('id', id);
  }
}
