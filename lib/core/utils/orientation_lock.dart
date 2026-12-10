import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Keeps Android phones in portrait and leaves tablets free to turn.
///
/// The board does not fit a phone held sideways (it is about 170 dp high
/// there), and Info.plist already limits iPhones to portrait. A window whose
/// shortest side is [tabletShortestSide] or more counts as a tablet; Android
/// 16 ignores the lock on such screens anyway. A foldable is checked again
/// when it opens or closes, because its window size changes.
class OrientationLock with WidgetsBindingObserver {
  OrientationLock();

  /// The lock the app uses from `main`.
  static final OrientationLock instance = OrientationLock();

  /// Android's own line between phones and tablets, in logical pixels.
  static const double tabletShortestSide = 600;

  /// The orientations to ask for in a window of [logicalSize], or null to
  /// leave things as they are. An empty list lets the system decide.
  static List<DeviceOrientation>? preferredFor({
    required TargetPlatform platform,
    required Size logicalSize,
  }) {
    if (platform != TargetPlatform.android) return null;
    // Before the first frame the window can still report no size.
    if (logicalSize.isEmpty) return null;
    return logicalSize.shortestSide < tabletShortestSide
        ? const [DeviceOrientation.portraitUp]
        : const <DeviceOrientation>[];
  }

  List<DeviceOrientation>? _applied;
  bool _started = false;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    _apply();
  }

  void stop() {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    _applied = null;
  }

  @override
  void didChangeMetrics() => _apply();

  void _apply() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return;
    final view = views.first;
    final wanted = preferredFor(
      platform: defaultTargetPlatform,
      logicalSize: view.physicalSize / view.devicePixelRatio,
    );
    if (wanted == null || listEquals(wanted, _applied)) return;
    _applied = wanted;
    SystemChrome.setPreferredOrientations(wanted);
  }
}
