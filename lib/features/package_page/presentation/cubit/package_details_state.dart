import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_score.dart';

sealed class PackageDetailsState {
  const PackageDetailsState();
}

final class PackageDetailsLoading extends PackageDetailsState {
  const PackageDetailsLoading();
}

final class PackageDetailsLoaded extends PackageDetailsState {
  const PackageDetailsLoaded(
    this.details, {
    this.score,
    this.refreshing = false,
    this.refreshFailed = false,
  });

  final Future<PackageScore?>? score;
  final bool refreshing;
  final bool refreshFailed;

  final PackageDetails details;
}

final class PackageDetailsFailed extends PackageDetailsState {
  const PackageDetailsFailed();
}
