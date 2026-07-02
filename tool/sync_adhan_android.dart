// Copies assets/audio/azan.mp3 into Android res/raw for notification sounds.
// Run: dart run tool/sync_adhan_android.dart

import 'dart:io';

void main() {
  const source = 'assets/audio/azan.mp3';
  final src = File(source);
  if (!src.existsSync()) {
    stderr.writeln('Missing $source — add your azan MP3 there first.');
    exit(1);
  }

  final rawDir = Directory('android/app/src/main/res/raw');
  rawDir.createSync(recursive: true);

  final dest = File('${rawDir.path}/azan.mp3');
  src.copySync(dest.path);

  stdout.writeln('Copied $source → ${dest.path}');
  stdout.writeln('Rebuild the app: flutter run');
}
