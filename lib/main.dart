import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/app.dart';
import 'package:nimazapp/db/core/supabase_service.dart';
import 'package:nimazapp/db/notifications/prayer_notification_service.dart';
import 'package:nimazapp/db/prayer/core/prayer_hive_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    // .env is optional unless you use Gemini prayer verification.
  }
  await SupabaseService.initialize();
  await PrayerHiveService.initialize();
  await PrayerNotificationService.instance.initialize();
  runApp(
    const ProviderScope(
      child: SalahLockApp(),
    ),
  );
}
