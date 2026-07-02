import 'package:supabase_flutter/supabase_flutter.dart';

String authErrorMessage(Object error) {
  if (error is AuthException) {
    final msg = error.message.toLowerCase();
    if (msg.contains('invalid login credentials')) {
      return 'Wrong email or password.';
    }
    if (msg.contains('user already registered')) {
      return 'This email is already registered. Try logging in.';
    }
    if (msg.contains('email not confirmed')) {
      return 'Please confirm your email before signing in.';
    }
    if (msg.contains('rate limit') || msg.contains('over_email_send')) {
      return 'Too many emails sent. Wait ~1 hour, or in Supabase turn off '
          '"Confirm email" (Auth → Providers → Email) for testing.';
    }
    if (msg.contains('password')) {
      return error.message;
    }
    return error.message;
  }
  if (error is PostgrestException) {
    return error.message;
  }
  return 'Something went wrong. Please try again.';
}
