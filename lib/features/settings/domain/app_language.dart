enum AppLanguage {
  english('en', 'English'),
  spanish('es', 'Español'),
  hindi('hi', 'Hindi'),
  malayalam('ml', 'Malayalam');

  const AppLanguage(this.code, this.label);

  final String code;
  final String label;

  static AppLanguage fromCode(String? code) => values.firstWhere(
    (language) => language.code == code,
    orElse: () => english,
  );
}
