import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nimazapp/db/auth/repositories/users_repository.dart';
import 'package:nimazapp/db/core/supabase_service.dart';

class AuthRepository {
  const AuthRepository({UsersRepository? usersRepository})
      : _users = usersRepository ?? const UsersRepository();

  final UsersRepository _users;

  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    final response = await SupabaseService.client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': fullName.trim()},
    );

    final user = response.user;
    if (user != null) {
      await _users.upsertProfile(
        id: user.id,
        email: email.trim(),
        fullName: fullName.trim(),
      );
    }

    return response;
  }

  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return SupabaseService.client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  Future<void> signOut() async {
    await SupabaseService.client.auth.signOut();
  }

  Future<void> resetPassword(String email) async {
    await SupabaseService.client.auth.resetPasswordForEmail(email.trim());
  }

  User? get currentUser => SupabaseService.currentUser;

  bool get hasSession => SupabaseService.hasSession;
}
