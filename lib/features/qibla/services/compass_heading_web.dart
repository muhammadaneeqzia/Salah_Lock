import 'dart:async';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

/// Web compass via browser Device Orientation API.
class CompassHeadingServiceImpl {
  CompassHeadingServiceImpl({this.smoothingFactor = 0.15});

  final double smoothingFactor;
  final _controller = StreamController<double>.broadcast();
  Stream<double> get stream => _controller.stream;

  double? _smoothed;
  bool _listening = false;

  void start() {
    if (_listening) return;
    _listening = true;
    html.window.addEventListener('deviceorientationabsolute', _onOrientation);
    html.window.addEventListener('deviceorientation', _onOrientation);
  }

  void _onOrientation(html.Event event) {
    final e = event as html.DeviceOrientationEvent;
    final raw = e.alpha;
    if (raw == null) return;

    var heading = raw.toDouble() % 360;
    if (heading < 0) heading += 360;

    if (_smoothed == null) {
      _smoothed = heading;
    } else {
      _smoothed = _lerp(_smoothed!, heading, smoothingFactor);
    }
    _controller.add(_smoothed!);
  }

  static double _lerp(double from, double to, double t) {
    var delta = (to - from) % 360;
    if (delta > 180) delta -= 360;
    if (delta < -180) delta += 360;
    return (from + delta * t) % 360;
  }

  void dispose() {
    _controller.close();
  }
}
