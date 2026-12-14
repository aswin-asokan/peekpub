import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/features/projects/domain/project_summary.dart';

void main() {
  test('re-import preserves manual entries, matches dev separately and isolates edits', () {
    final old = ProjectDraft(
      name: 'Original',
      members: [
        ProjectMember(name: 'removed'),
        ProjectMember(
          name: 'app',
          dartVersion: '^3.0.0',
          dependencies: [
            ProjectDependency(name: 'same', manual: true, version: '1.0.0'),
            ProjectDependency(name: 'same', manual: true, dev: true),
            ProjectDependency(name: 'gone'),
            ProjectDependency(name: 'changed'),
          ],
        ),
      ],
    );
    final imported = ProjectDraft(
      name: 'Other',
      importedFromPubspec: true,
      members: [
        ProjectMember(name: 'new'),
        ProjectMember(
          name: 'app',
          dependencies: [
            ProjectDependency(name: 'same', version: '2.0.0'),
            ProjectDependency(name: 'changed', source: DependencySource.git),
          ],
        ),
      ],
    );
    final result = old.mergeReimport(imported);
    expect(result.replaced, [
      'removed',
      'app',
      'app · same',
      'app · gone',
      'app · changed',
    ]);
    expect(result.draft.name, 'Original');
    expect(result.draft.members.map((m) => m.name), ['new', 'app']);
    final entries = result.draft.members.last.dependencies;
    expect(entries.map((e) => (e.name, e.dev, e.manual)), [
      ('same', false, false),
      ('changed', false, false),
      ('same', true, true),
    ]);
    entries.first.version = '3.0.0';
    entries.last.version = '4.0.0';
    expect(imported.members.last.dependencies.first.version, '2.0.0');
    expect(old.members.last.dependencies[1].version, isEmpty);
    expect(imported.members.last.dependencies, hasLength(2));
    expect(old.mergeReimport(old).replaced, ['Original']);
  });
  test('member version or Flutter SDK change flags a replacement', () {
    for (final member in [
      ProjectMember(name: 'app', version: '1.0.0'),
      ProjectMember(name: 'app', flutterVersion: '^3.0.0'),
    ]) {
      final previous = ProjectDraft(members: [ProjectMember(name: 'app')]);
      expect(previous.mergeReimport(ProjectDraft(members: [member])).replaced, [
        'app',
      ]);
    }
  });
  final now = DateTime.utc(2026, 1, 1);
  ProjectRelease release({
    bool checked = true,
    bool unavailable = false,
    String latest = '2.0.0',
    int age = 365,
    bool discontinued = false,
  }) => (
    checked: checked,
    unavailable: unavailable,
    latest: latest,
    publishedAt: now.subtract(Duration(days: age)),
    discontinued: discontinued,
  );
  ProjectMember member(String version) => ProjectMember(
    dependencies: [ProjectDependency(name: 'pkg', version: version)],
  );
  test('checks each constraint and counts distinct package warnings', () {
    final draft = ProjectDraft(members: [member('2.0.0'), member('1.0.0')]);
    final mixed = summarizeProject(draft, (_) => release(age: 366), now: now);
    expect(mixed, (
      packageCount: 1,
      hasUpdates: true,
      allCurrent: false,
      warningCount: 1,
      hasDiscontinued: false,
    ));
    draft.members.removeLast();
    final current = summarizeProject(draft, (_) => release(), now: now);
    expect(current.allCurrent, isTrue);
    expect(current.warningCount, 0);
    expect(
      summarizeProject(
        draft,
        (_) => release(discontinued: true),
        now: now,
      ).hasDiscontinued,
      isTrue,
    );
  });
  test('empty, private and unknown packages do not imply all current', () {
    for (final draft in [
      ProjectDraft(),
      ProjectDraft(
        members: [
          ProjectMember(
            dependencies: [
              ProjectDependency(name: 'local', source: DependencySource.path),
            ],
          ),
        ],
      ),
    ]) {
      expect(
        summarizeProject(
          draft,
          (_) => fail('unexpected lookup'),
          now: now,
        ).allCurrent,
        isFalse,
      );
    }
    for (final row in [
      null,
      release(checked: false),
      release(unavailable: true),
      release(latest: 'bad'),
    ]) {
      final summary = summarizeProject(
        ProjectDraft(members: [member('1.0.0')]),
        (_) => row,
        now: now,
      );
      expect(summary.hasUpdates || summary.allCurrent, isFalse);
    }
  });
}
