import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/auth/repositories/auth_repository.dart';
import 'package:nimazapp/db/auth/repositories/users_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return const AuthRepository();
});

final usersRepositoryProvider = Provider<UsersRepository>((ref) {
  return const UsersRepository();
});
