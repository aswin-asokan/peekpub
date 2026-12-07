import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/settings/domain/app_language.dart';
import 'package:trelza_peekpub/features/settings/domain/locale_repository.dart';

typedef LocaleState = ({AppLanguage language, bool saveFailed});

class LocaleCubit extends Cubit<LocaleState> {
  LocaleCubit(this._repository, {this._logger})
    : super((language: _repository.read(), saveFailed: false));

  final LocaleRepository _repository;
  final AppLogger? _logger;
  Future<void> _pendingWrite = Future.value();
  int _selection = 0;

  Future<void> select(AppLanguage language) {
    if (language == state.language && !state.saveFailed) return _pendingWrite;

    final selection = ++_selection;
    emit((language: language, saveFailed: false));
    _pendingWrite = _pendingWrite.then((_) async {
      _logger?.record(LogEvent.languageSave, LogOutcome.started);
      try {
        await _repository.save(language);
        _logger?.record(LogEvent.languageSave, LogOutcome.succeeded);
      } catch (error, stackTrace) {
        _logger?.record(
          LogEvent.languageSave,
          LogOutcome.failed,
          failure: LogFailure.storage,
        );
        if (isClosed) return;
        addError(error, stackTrace);
        if (selection == _selection) {
          emit((language: language, saveFailed: true));
        }
      }
    });
    return _pendingWrite;
  }
}
