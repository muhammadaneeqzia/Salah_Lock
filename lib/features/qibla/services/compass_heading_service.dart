import 'package:nimazapp/features/qibla/services/compass_heading_io.dart'
    if (dart.library.html) 'package:nimazapp/features/qibla/services/compass_heading_web.dart'
    as platform_impl;

/// Compass heading stream (mobile sensors or web device orientation).
class CompassHeadingService {
  CompassHeadingService({double smoothingFactor = 0.12})
      : _inner = platform_impl.CompassHeadingServiceImpl(
          smoothingFactor: smoothingFactor,
        );

  final platform_impl.CompassHeadingServiceImpl _inner;

  Stream<double> get stream => _inner.stream;

  void start() => _inner.start();

  void dispose() => _inner.dispose();
}
