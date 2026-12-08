import 'package:trelza_peekpub/core/logging/log_store.dart';

final class FakeLogStore implements LogStore {
  final _logs = <String, String>{};

  @override
  Future<void> append(String day, String line) async {
    _logs.update(day, (previous) => previous + line, ifAbsent: () => line);
  }

  @override
  Future<List<String>> days() async => _logs.keys.toList();

  @override
  Future<String> read(String day) async => _logs[day] ?? '';

  @override
  Future<void> delete(String day) async {
    _logs.remove(day);
  }
}
