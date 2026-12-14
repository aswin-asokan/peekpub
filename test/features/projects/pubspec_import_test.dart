import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/projects/data/pubspec_import.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';

import '../favorites/fake_log_store.dart';

void main() {
  test('legacy workspace links survive repeated partial imports', () {
    var previous = ProjectDraft(
      name: 'repo',
      members: [
        ProjectMember(name: 'core'),
        ProjectMember(
          name: 'app',
          dependencies: [
            ProjectDependency(name: 'core', source: DependencySource.workspace),
            ProjectDependency(
              name: 'local',
              source: DependencySource.overridden,
            ),
          ],
        ),
      ],
    );
    for (var i = 0; i < 2; i++) {
      final imported = parsePubspecs(
        [
          (
            'app',
            'name: app\nresolution: workspace\ndependencies:\n  core: any\n  local: any',
          ),
        ],
        previous: previous,
        isMonorepo: true,
      );
      previous = previous.mergeReimport(imported).draft;
      expect(previous.publicPackages, isEmpty);
    }
  });

  test('single and monorepo imports read project description from the first pubspec', () {
    final single = parsePubspecs([
      (
        'pubspec.yaml',
        'name: single_app\ndescription: "  Single package info  "\n',
      ),
    ], isMonorepo: false);
    expect(single.description, 'Single package info');

    final monorepo = parsePubspecs([
      ('pubspec.yaml', 'name: root_pkg\ndescription: First pubspec info\n'),
      (
        'pubspec (1).yaml',
        'name: second_pkg\ndescription: Second pubspec info\n',
      ),
    ], isMonorepo: true);
    expect(monorepo.description, 'First pubspec info');

    final firstWithoutDescription = parsePubspecs([
      ('pubspec.yaml', 'name: root_pkg\n'),
      (
        'pubspec (1).yaml',
        'name: second_pkg\ndescription: Second pubspec info\n',
      ),
    ], isMonorepo: true);
    expect(firstWithoutDescription.description, isEmpty);

    final nonStringDescription = parsePubspecs([
      ('pubspec.yaml', 'name: single_app\ndescription:\n  nested: value\n'),
    ], isMonorepo: false);
    expect(nonStringDescription.description, isEmpty);
  });

  for (final status in PubspecImportStatus.values) {
    test(
      'picker reports and logs ${status.name} without file details',
      () async {
        final logger = AppLogger(FakeLogStore());
        final draft = ProjectDraft(name: 'private');
        String? title;
        final result = await importPubspecs(
          'Choose',
          logger: logger,
          pick: (label) async {
            title = label;
            return switch (status) {
              PubspecImportStatus.succeeded => draft,
              PubspecImportStatus.cancelled => null,
              PubspecImportStatus.invalid => throw const PubspecImportException(
                'private.yaml',
              ),
              PubspecImportStatus.multipleFiles =>
                throw const MultiplePubspecsException(),
              PubspecImportStatus.unavailable => throw StateError('private'),
            };
          },
        );
        expect(title, 'Choose');
        expect(result.status, status);
        expect(
          result.draft,
          status == PubspecImportStatus.succeeded ? draft : null,
        );
        expect(
          result.fileName,
          status == PubspecImportStatus.invalid ? 'private.yaml' : null,
        );
        final log = await logger.snapshot();
        expect(log, isNot(contains('private')));
        expect(LogEvent.projectImport.label.allMatches(log), hasLength(2));
        expect(log, contains('started'));
        expect(
          log,
          contains(switch (status) {
            PubspecImportStatus.succeeded => 'succeeded',
            PubspecImportStatus.cancelled => 'cancelled',
            _ => 'failed',
          }),
        );
      },
    );
  }
}
