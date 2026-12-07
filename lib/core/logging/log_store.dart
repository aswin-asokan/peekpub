abstract interface class LogStore {
  Future<List<String>> days();
  Future<void> append(String day, String line);
  Future<String> read(String day);
  Future<void> delete(String day);
}

final logDayPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');
