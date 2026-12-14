import 'dart:async';
import 'dart:ui';

/// Keeps the desktop timer alive when the window loses focus or is minimized.
class UpdateCheckTimer {
  UpdateCheckTimer({
    required this.desktop,
    required this.refresh,
    required this.check,
  });

  final bool desktop;
  final VoidCallback refresh;
  final VoidCallback check;
  Timer? _timer;
  bool get active => _timer != null;

  void update(AppLifecycleState? state) {
    final resumed = state == null || state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.detached || (!desktop && !resumed)) {
      stop();
      return;
    }
    final starting = !active;
    _timer ??= Timer.periodic(const Duration(minutes: 5), (_) => check());
    if (starting || resumed) refresh();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }
}
