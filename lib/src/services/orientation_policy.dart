import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Phones (shortest side < 600 dp) stay in portrait: every screen is laid
/// out for it and the video editor has no room for a preview in landscape.
/// Tablets and open foldables rotate freely. Full-screen pages such as the
/// film player can lift the lock while they are open.
class OrientationPolicy {
  OrientationPolicy._();

  static const tabletShortestSide = 600.0;

  static bool? _phone;
  static int _freeHolds = 0;

  /// Call with the current logical screen size; cheap when nothing changed.
  static void update(Size size) {
    if (size.isEmpty) return;
    final phone = size.shortestSide < tabletShortestSide;
    if (phone == _phone) return;
    _phone = phone;
    _apply();
  }

  /// Uses the first view's size before any widget is built.
  static void applyInitial() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return;
    final view = views.first;
    update(view.physicalSize / view.devicePixelRatio);
  }

  /// Allows any orientation until the matching [releaseFree].
  static void holdFree() {
    _freeHolds++;
    _apply();
  }

  static void releaseFree() {
    if (_freeHolds > 0) _freeHolds--;
    _apply();
  }

  static void _apply() {
    final free = _phone == false || _freeHolds > 0;
    SystemChrome.setPreferredOrientations(
      free ? const <DeviceOrientation>[] : const [DeviceOrientation.portraitUp],
    );
  }
}
