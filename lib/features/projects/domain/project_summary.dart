import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/shared/package_release.dart';

typedef ProjectRelease = ({
  bool checked,
  bool unavailable,
  String? latest,
  DateTime? publishedAt,
  bool? discontinued,
});

({
  int packageCount,
  bool hasUpdates,
  bool allCurrent,
  int warningCount,
  bool hasDiscontinued,
})
summarizeProject(
  ProjectDraft draft,
  ProjectRelease? Function(String) lookup, {
  required DateTime now,
}) {
  final packages = draft.publicPackages;
  final releases = {for (final name in packages) name: lookup(name)};
  var warningCount = 0;
  var hasDiscontinued = false;

  for (final name in packages) {
    final release = releases[name];
    final warning = packageMaintenanceWarning(
      publishedAt: release?.publishedAt,
      discontinued: release?.discontinued,
      now: now,
    );
    if (warning != null) {
      warningCount++;
      if (warning == PackageMaintenance.discontinued) {
        hasDiscontinued = true;
      }
    }
  }
  var hasUpdates = false;
  var allCurrent = packages.isNotEmpty;
  for (final member in draft.members) {
    for (final dependency in member.dependencies) {
      if (dependency.source != DependencySource.pub) continue;
      final release = releases[dependency.name];
      final hasUpdate =
          release?.checked == true && release?.unavailable == false
          ? projectVersionHasUpdate(dependency.version, release?.latest)
          : null;
      if (hasUpdate == null) {
        allCurrent = false;
      } else {
        hasUpdates |= hasUpdate;
      }
    }
  }
  return (
    packageCount: packages.length,
    hasUpdates: hasUpdates,
    allCurrent: allCurrent && !hasUpdates,
    warningCount: warningCount,
    hasDiscontinued: hasDiscontinued,
  );
}
