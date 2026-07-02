import 'package:flutter/foundation.dart';

bool get qiblaIsWeb => kIsWeb;

bool get qiblaCanOpenLocationSettings =>
    !kIsWeb && (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS);

bool get qiblaHasNativeCompass => !kIsWeb;
