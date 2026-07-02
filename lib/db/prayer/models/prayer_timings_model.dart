import 'package:nimazapp/db/prayer/models/prayer_date_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_meta_model.dart';
import 'package:nimazapp/db/prayer/models/prayer_name.dart';

class PrayerTimingsModel {
  const PrayerTimingsModel({
    required this.timings,
    required this.date,
    required this.meta,
  });

  final Map<PrayerName, String> timings;
  final PrayerDateModel date;
  final PrayerMetaModel meta;

  String? timeFor(PrayerName name) => timings[name];

  factory PrayerTimingsModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final rawTimings = data['timings'] as Map<String, dynamic>? ?? {};
    final parsed = <PrayerName, String>{};

    for (final entry in rawTimings.entries) {
      final name = PrayerName.fromApiKey(entry.key);
      if (name != null) {
        parsed[name] = entry.value.toString();
      }
    }

    return PrayerTimingsModel(
      timings: parsed,
      date: PrayerDateModel.fromJson(
        data['date'] as Map<String, dynamic>? ?? {},
      ),
      meta: PrayerMetaModel.fromJson(
        data['meta'] as Map<String, dynamic>? ?? {},
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'data': {
          'timings': {
            for (final e in timings.entries) e.key.apiKey: e.value,
          },
          'date': date.toJson(),
          'meta': meta.toJson(),
        },
      };
}
