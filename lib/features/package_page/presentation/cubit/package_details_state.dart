import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';

sealed class PackageDetailsState {
  const PackageDetailsState();
}

final class PackageDetailsLoading extends PackageDetailsState {
  const PackageDetailsLoading();
}

final class PackageDetailsLoaded extends PackageDetailsState {
  const PackageDetailsLoaded(this.details);

  final PackageDetails details;
}

final class PackageDetailsFailed extends PackageDetailsState {
  const PackageDetailsFailed();
}
