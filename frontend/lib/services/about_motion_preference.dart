import 'package:flutter/widgets.dart';
import 'about_motion_preference_stub.dart'
    if (dart.library.js_interop) 'about_motion_preference_web.dart' as platform;

ValueNotifier<bool> createAboutMotionPreference() =>
    platform.createMotionPreference();

/// Synchronous reduced-motion check for one-shot decisions such as opening a
/// dialog or starting a scroll: combines the platform setting exposed through
/// [MediaQuery] with the web `prefers-reduced-motion` preference. Widgets that
/// must keep watching the preference should use [ReducedMotionState] or
/// [createAboutMotionPreference].
bool prefersReducedMotion(BuildContext context) {
  if (MediaQuery.disableAnimationsOf(context)) return true;
  final preference = createAboutMotionPreference();
  final value = preference.value;
  preference.dispose();
  return value;
}

/// Live reduced-motion state for a [State]: true when either the platform
/// flag in [MediaQuery] or the web `prefers-reduced-motion` query asks for
/// less motion.
///
/// The browser query is watched for the lifetime of the state; a change
/// rebuilds the widget and calls [didChangeReducedMotion]. A change of the
/// MediaQuery flag arrives through `didChangeDependencies` as usual, so
/// states that start or stop controllers should sync from both places.
mixin ReducedMotionState<T extends StatefulWidget> on State<T> {
  final ValueNotifier<bool> _webReducedMotion = createAboutMotionPreference();

  bool get reduceMotion =>
      _webReducedMotion.value || MediaQuery.disableAnimationsOf(context);

  /// Called after the web preference changes, once the state is rebuilt.
  @protected
  void didChangeReducedMotion() {}

  @override
  void initState() {
    super.initState();
    _webReducedMotion.addListener(_handleWebReducedMotion);
  }

  void _handleWebReducedMotion() {
    if (!mounted) return;
    setState(() {});
    didChangeReducedMotion();
  }

  @override
  void dispose() {
    _webReducedMotion
      ..removeListener(_handleWebReducedMotion)
      ..dispose();
    super.dispose();
  }
}
