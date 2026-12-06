import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/features/settings/data/shared_preferences_locale_repository.dart';
import 'package:trelza_peekpub/features/settings/domain/app_language.dart';
import 'package:trelza_peekpub/features/settings/domain/locale_repository.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/locale_cubit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('reads and writes the existing language_code preference', () async {
    SharedPreferences.setMockInitialValues({'language_code': 'hi'});
    final preferences = await SharedPreferences.getInstance();
    final repository = SharedPreferencesLocaleRepository(preferences);
    final cubit = LocaleCubit(repository);
    addTearDown(cubit.close);

    expect(cubit.state.language, AppLanguage.hindi);
    await cubit.select(AppLanguage.malayalam);
    expect(preferences.getString('language_code'), 'ml');
    final reloaded = LocaleCubit(repository);
    addTearDown(reloaded.close);
    expect(reloaded.state.language, AppLanguage.malayalam);
  });

  test('unsupported stored languages use English', () async {
    SharedPreferences.setMockInitialValues({'language_code': 'unsupported'});
    final repository = SharedPreferencesLocaleRepository(
      await SharedPreferences.getInstance(),
    );
    expect(repository.read(), AppLanguage.english);
  });

  testWidgets('updates immediately and persists rapid selections in order', (
    tester,
  ) async {
    final repository = _QueuedLocales();
    final cubit = LocaleCubit(repository);
    addTearDown(cubit.close);

    final first = cubit.select(AppLanguage.spanish);
    final latest = cubit.select(AppLanguage.hindi);
    expect(cubit.state.language, AppLanguage.hindi);

    await tester.pump();
    expect(repository.writes, [AppLanguage.spanish]);
    repository.completions.single.complete();
    await tester.pump();
    expect(repository.writes, [AppLanguage.spanish, AppLanguage.hindi]);

    repository.completions.last.complete();
    await Future.wait([first, latest]);
    expect(repository.read(), AppLanguage.hindi);
  });

  testWidgets(
    'ignores failure from an earlier selection of the same language',
    (tester) async {
      final repository = _QueuedLocales();
      final cubit = LocaleCubit(repository);
      addTearDown(cubit.close);

      cubit.select(AppLanguage.spanish);
      cubit.select(AppLanguage.hindi);
      final latest = cubit.select(AppLanguage.spanish);
      await tester.pump();
      repository.completions.first.completeError(StateError('Write failed'));
      await tester.pump();

      expect(cubit.state.saveFailed, isFalse);
      repository.completions.last.complete();
      await tester.pump();
      repository.completions.last.complete();
      await latest;
      expect(repository.read(), AppLanguage.spanish);
    },
  );
}

class _QueuedLocales implements LocaleRepository {
  var stored = AppLanguage.english;
  final writes = <AppLanguage>[];
  final completions = <Completer<void>>[];

  @override
  AppLanguage read() => stored;

  @override
  Future<void> save(AppLanguage language) async {
    writes.add(language);
    final completion = Completer<void>();
    completions.add(completion);
    await completion.future;
    stored = language;
  }
}
