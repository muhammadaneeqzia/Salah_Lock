/// Supabase project credentials.
/// Override at build time with `--dart-define=SUPABASE_URL=...` and
/// `--dart-define=SUPABASE_ANON_KEY=...` (see README).
abstract final class SupabaseConfig {
  static const String url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://hzwveeokgyabvtmnsxsp.supabase.co',
  );
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue: 'sb_publishable_8yRRldYlge6LsAKuq42vXw_jfrITYzF',
  );
}
