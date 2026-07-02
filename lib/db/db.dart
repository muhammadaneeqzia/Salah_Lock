/// Database layer — Supabase and domain-specific data modules.
///
/// ```
/// lib/db/
///   core/     — shared client & config
///   auth/     — authentication & users table
///   <feature>/ — add new modules here (e.g. prayers/, mosques/)
/// ```
library;

export 'auth/auth.dart';
export 'core/supabase_config.dart';
export 'core/supabase_service.dart';
export 'prayer/prayer.dart';
export 'home/home.dart';
export 'lock/lock.dart';
export 'tasbeeh/tasbeeh.dart';
export 'streaks/streaks.dart';
