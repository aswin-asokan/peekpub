import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/package_page/presentation/cubit/package_details_state.dart';

class PackageDetailsCubit extends Cubit<PackageDetailsState> {
  PackageDetailsCubit(PackageDetailsRepository repository, String packageName)
    : super(const PackageDetailsLoading()) {
    unawaited(_load(repository, packageName));
  }

  Future<void> _load(
    PackageDetailsRepository repository,
    String packageName,
  ) async {
    final details = await repository.fetchPackageInfo(packageName);
    if (isClosed) return;

    emit(
      details == null
          ? const PackageDetailsFailed()
          : PackageDetailsLoaded(details),
    );
  }
}
