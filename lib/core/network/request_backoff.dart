import 'package:clock/clock.dart';
import 'package:http_parser/http_parser.dart';

/// One cooldown per endpoint, shared by requests in this session.
class RequestBackoff {
  DateTime? _until;
  int _nextSeconds = 1;

  bool get active => _until?.isAfter(clock.now()) ?? false;

  void succeeded() {
    // A concurrent request may have started before the latest 429.
    if (!active) _nextSeconds = 1;
  }

  Duration limited(String? retryAfter) {
    final now = clock.now();
    final delay =
        _parse(retryAfter?.trim(), now) ?? Duration(seconds: _nextSeconds);
    if (_nextSeconds < 64) _nextSeconds *= 2;
    final until = now.add(delay);
    if (_until == null || until.isAfter(_until!)) _until = until;
    return _until!.difference(now);
  }

  Duration? _parse(String? value, DateTime now) {
    if (value == null) return null;
    final seconds = int.tryParse(value);
    if (seconds != null) {
      if (seconds < 0 || seconds > 31536000) return null;
      return Duration(seconds: seconds);
    }
    try {
      final delay = parseHttpDate(value).difference(now);
      return delay.isNegative ? null : delay;
    } on FormatException {
      return null;
    }
  }
}
