import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_score.dart';
import 'package:trelza_peekpub/features/package_page/presentation/cubit/package_details_state.dart';

class PackageDetailsCubit extends Cubit<PackageDetailsState> {
  PackageDetailsCubit(this._repository, this._packageName, {this._fetchScore})
    : super(const PackageDetailsLoading()) {
    unawaited(_load());
  }

  final PackageDetailsRepository _repository;
  final String _packageName;
  final FetchPackageScore? _fetchScore;

  Future<void> _load() async {
    final score = _fetchScore?.call(_packageName);
    final details = await _repository.fetchPackageInfo(_packageName);
    if (isClosed) return;

    emit(
      details == null
          ? const PackageDetailsFailed()
          : PackageDetailsLoaded(details, score: score),
    );
  }

  Future<void> refresh() async {
    final previous = state;
    if (isClosed || previous is! PackageDetailsLoaded || previous.refreshing) {
      return;
    }
    emit(
      PackageDetailsLoaded(
        previous.details,
        score: previous.score,
        refreshing: true,
      ),
    );
    final score = _fetchScore?.call(_packageName, refresh: true);
    final details = await _repository.fetchPackageInfo(
      _packageName,
      refresh: true,
    );
    final scoreFailed = score != null && await score == null;
    if (isClosed) return;
    emit(
      PackageDetailsLoaded(
        details ?? previous.details,
        score: scoreFailed ? previous.score : score,
        refreshFailed: details == null || scoreFailed,
      ),
    );
  }
}
