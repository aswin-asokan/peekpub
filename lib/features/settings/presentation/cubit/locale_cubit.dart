import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trelza_peekpub/features/settings/domain/app_language.dart';
import 'package:trelza_peekpub/features/settings/domain/locale_repository.dart';

class LocaleCubit extends Cubit<AppLanguage> {
  LocaleCubit(this._repository) : super(_repository.read());

  final LocaleRepository _repository;
  Future<void> _pendingWrite = Future.value();

  Future<void> select(AppLanguage language) {
    if (language == state) return _pendingWrite;

    emit(language);
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        await _repository.save(language);
      } catch (error, stackTrace) {
        if (!isClosed) addError(error, stackTrace);
      }
    });
    return _pendingWrite;
  }
}
