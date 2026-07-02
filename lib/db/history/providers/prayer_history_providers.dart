import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nimazapp/db/history/models/prayer_history_model.dart';
import 'package:nimazapp/db/history/repositories/prayer_history_repository.dart';

final prayerHistoryRepositoryProvider = Provider<PrayerHistoryRepository>((ref) {
  return const PrayerHistoryRepository();
});

final prayerHistoryDaysProvider = StateProvider<int>((ref) => 30);

final prayerHistoryProvider =
    FutureProvider.autoDispose<PrayerHistoryModel>((ref) async {
  final days = ref.watch(prayerHistoryDaysProvider);
  return ref.read(prayerHistoryRepositoryProvider).fetchHistory(days: days);
});
