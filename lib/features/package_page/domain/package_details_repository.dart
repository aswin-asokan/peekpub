import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';

abstract interface class PackageDetailsRepository {
  Future<PackageDetails?> fetchPackageInfo(
    String packageName, {
    bool refresh = false,
  });
}
