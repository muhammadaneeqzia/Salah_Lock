import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nimazapp/db/auth/models/user_profile_model.dart';
import 'package:nimazapp/db/auth/providers/auth_providers.dart';
import 'package:nimazapp/db/auth/repositories/users_repository.dart';
import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/prayer/utils/prayer_location_resolver.dart';

const _keyName = 'profile_name';
const _keyEmail = 'profile_email';
const _keyPhone = 'profile_phone';
const _keyCity = 'profile_city';
const _keySavedEmail = 'saved_login_email';

class UserProfile {
  const UserProfile({
    this.name = '',
    this.email = '',
    this.phone = '',
    this.city = '',
    this.latitude,
    this.longitude,
    this.prayerCalcMethod = 1,
    this.asrJuristicMethod = 0,
    this.iqamahOffsetMinutes = 0,
    this.mosqueModeEnabled = false,
    this.streakCount = 0,
    this.focusSessionEnabled = false,
    this.isLoading = true,
  });

  final String name;
  final String email;
  final String phone;
  final String city;
  final double? latitude;
  final double? longitude;
  final int prayerCalcMethod;
  final int asrJuristicMethod;
  final int iqamahOffsetMinutes;
  final bool mosqueModeEnabled;
  final int streakCount;
  final bool focusSessionEnabled;
  final bool isLoading;

  String get initial =>
      name.trim().isNotEmpty ? name.trim()[0].toUpperCase() : '?';

  String get displayName => name.trim().isNotEmpty ? name.trim() : 'User';

  UserProfile copyWith({
    String? name,
    String? email,
    String? phone,
    String? city,
    double? latitude,
    double? longitude,
    int? prayerCalcMethod,
    int? asrJuristicMethod,
    int? iqamahOffsetMinutes,
    bool? mosqueModeEnabled,
    int? streakCount,
    bool? focusSessionEnabled,
    bool? isLoading,
  }) {
    return UserProfile(
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      city: city ?? this.city,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      prayerCalcMethod: prayerCalcMethod ?? this.prayerCalcMethod,
      asrJuristicMethod: asrJuristicMethod ?? this.asrJuristicMethod,
      iqamahOffsetMinutes: iqamahOffsetMinutes ?? this.iqamahOffsetMinutes,
      mosqueModeEnabled: mosqueModeEnabled ?? this.mosqueModeEnabled,
      streakCount: streakCount ?? this.streakCount,
      focusSessionEnabled: focusSessionEnabled ?? this.focusSessionEnabled,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class UserProfileNotifier extends StateNotifier<UserProfile> {
  UserProfileNotifier(this._users) : super(const UserProfile()) {
    _bootstrap();
  }

  final UsersRepository _users;
  StreamSubscription<List<Map<String, dynamic>>>? _userSub;

  Future<void> _bootstrap() async {
    await _loadLocal();
    if (SupabaseService.hasSession) {
      await syncFromSupabase();
      _listenRealtime();
    } else {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _loadLocal() async {
    final prefs = await SharedPreferences.getInstance();
    state = state.copyWith(
      name: prefs.getString(_keyName) ?? '',
      email: prefs.getString(_keyEmail) ?? '',
      phone: prefs.getString(_keyPhone) ?? '',
      city: prefs.getString(_keyCity) ?? '',
      isLoading: SupabaseService.hasSession,
    );
  }

  Future<void> _persistLocal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyName, state.name);
    await prefs.setString(_keyEmail, state.email);
    await prefs.setString(_keyPhone, state.phone);
    await prefs.setString(_keyCity, state.city);
  }

  void _listenRealtime() {
    _userSub?.cancel();
    final userId = SupabaseService.currentUser?.id;
    if (userId == null) return;

    _userSub = SupabaseService.client
        .from('users')
        .stream(primaryKey: ['id'])
        .eq('id', userId)
        .listen((rows) {
      if (rows.isEmpty) return;
      _applyModel(UserProfileModel.fromJson(rows.first));
    });
  }

  void _applyModel(UserProfileModel profile) {
    state = UserProfile(
      name: profile.fullName.isNotEmpty ? profile.fullName : state.displayName,
      email: profile.email.isNotEmpty ? profile.email : state.email,
      phone: profile.phone,
      city: profile.city.isNotEmpty ? profile.city : state.city,
      latitude: profile.latitude,
      longitude: profile.longitude,
      prayerCalcMethod: profile.prayerCalcMethod,
      asrJuristicMethod: profile.asrJuristicMethod,
      iqamahOffsetMinutes: profile.iqamahOffsetMinutes,
      mosqueModeEnabled: profile.mosqueModeEnabled,
      streakCount: profile.streakCount,
      focusSessionEnabled: profile.focusSessionEnabled,
      isLoading: false,
    );
  }

  Future<void> syncFromSupabase() async {
    final user = SupabaseService.currentUser;
    if (user == null) {
      state = state.copyWith(isLoading: false);
      return;
    }

    state = state.copyWith(isLoading: true);

    try {
      var profile = await _users.fetchProfile(user.id);
      if (profile == null) {
        final name = user.userMetadata?['full_name'] as String? ?? '';
        await _users.upsertProfile(
          id: user.id,
          email: user.email ?? '',
          fullName: name,
        );
        profile = await _users.fetchProfile(user.id);
      }
      if (profile == null) {
        state = state.copyWith(
          name: user.userMetadata?['full_name'] as String? ?? 'User',
          email: user.email ?? state.email,
          isLoading: false,
        );
        await _persistLocal();
        return;
      }

      _applyModel(profile);
      await _persistLocal();
      _listenRealtime();
    } catch (_) {
      state = state.copyWith(
        name: user.userMetadata?['full_name'] as String? ?? state.displayName,
        email: user.email ?? state.email,
        isLoading: false,
      );
      await _persistLocal();
    }
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
    required String city,
  }) async {
    state = state.copyWith(
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      city: city.trim(),
    );
    await _persistLocal();

    final user = SupabaseService.currentUser;
    if (user != null) {
      final coords = PrayerLocationResolver.fromCity(state.city);
      await _users.updateProfile(
        id: user.id,
        fullName: state.name,
        phone: state.phone,
        city: state.city,
        latitude: coords.latitude,
        longitude: coords.longitude,
      );
      state = state.copyWith(
        latitude: coords.latitude,
        longitude: coords.longitude,
      );
    }
  }

  Future<void> saveLoginEmail(String email) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keySavedEmail, email.trim());
  }

  Future<String?> getSavedLoginEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keySavedEmail);
  }

  Future<void> clearSavedLoginEmail() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keySavedEmail);
  }

  @override
  void dispose() {
    _userSub?.cancel();
    super.dispose();
  }
}

final userProfileProvider =
    StateNotifierProvider<UserProfileNotifier, UserProfile>((ref) {
  final notifier = UserProfileNotifier(ref.watch(usersRepositoryProvider));
  ref.onDispose(notifier.dispose);
  return notifier;
});
