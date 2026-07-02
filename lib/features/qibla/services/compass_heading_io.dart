import 'dart:async';

import 'package:flutter_compass/flutter_compass.dart';

/// Mobile compass (Android / iOS) — uses device magnetometer via [FlutterCompass].
class CompassHeadingServiceImpl {
  CompassHeadingServiceImpl({this.smoothingFactor = 0.12});

  final double smoothingFactor;

  final _controller = StreamController<double>.broadcast();
  Stream<double> get stream => _controller.stream;

  StreamSubscription<CompassEvent>? _compassSub;
  double? _smoothedHeading;

  void start() {
    _compassSub = FlutterCompass.events?.listen(_onCompass);
  }

  void _onCompass(CompassEvent event) {
    final raw = event.heading;
    if (raw == null) return;

    var heading = raw % 360;
    if (heading < 0) heading += 360;

    if (_smoothedHeading == null) {
      _smoothedHeading = heading;
    } else {
      _smoothedHeading = _lerp(_smoothedHeading!, heading, smoothingFactor);
    }
    _controller.add(_smoothedHeading!);
  }

  static double _lerp(double from, double to, double t) {
    var delta = (to - from) % 360;
    if (delta > 180) delta -= 360;
    if (delta < -180) delta += 360;
    return (from + delta * t) % 360;
  }

  void dispose() {
    _compassSub?.cancel();
    _controller.close();
  }
}
