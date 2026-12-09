import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/features/projects/presentation/projects_page.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

import '../favorites/fake_log_store.dart';

void main() {
  for (final (outcome, message) in [
    (FavoriteCheckOutcome.busy, 'An update check is already running.'),
    (
      FavoriteCheckOutcome.partial,
      'Some packages could not be checked. Try again later.',
    ),
  ]) {
    testWidgets('manual project refresh reports ${outcome.name}', (
      tester,
    ) async {
      final requests = <bool>[];
      final repository = await _launch(
        tester,
        openProject: true,
        refresh: ({required force}) async {
          requests.add(force);
          return outcome;
        },
      );
      expect(find.text(message), findsNothing);
      final refresh = find.byTooltip('Check for updates');
      await tester.tap(refresh);
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(requests, [false, true]);
      await tester.tap(refresh);
      await tester.pumpAndSettle();
      expect(requests, [false, true, true]);
      await _finish(tester, repository);
    });
  }

  testWidgets('manual project persists only after Save', (tester) async {
    final repository = await _launch(tester);
    await tester.tap(find.byTooltip('New project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manual'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Project name'), 'My application');
    await tester.enterText(_field('Current Dart version'), '3.14.2');
    await tester.tap(find.text('Add dependency'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'sample');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('sample_package'));
    await tester.pumpAndSettle();
    expect(find.text('sample_package'), findsOneWidget);
    expect(await _read(tester, repository), isEmpty);
    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.scrollUntilVisible(
      save,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(save);
    await tester.pumpAndSettle();
    final draft = (await _read(tester, repository)).single.draft;
    expect(draft.name, 'My application');
    expect(draft.members.single.dartVersion, '3.14.2');
    expect(draft.members.single.dependencies.single.name, 'sample_package');
    await tester.pumpAndSettle();
    expect(find.text('My application'), findsWidgets);
    await _finish(tester, repository);
  });

  testWidgets('imported pubspec opens a draft and saves edits explicitly', (
    tester,
  ) async {
    final original = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _Picker();
    addTearDown(() => FilePickerPlatform.instance = original);
    final repository = await _launch(tester);
    await tester.tap(find.byTooltip('New project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pubspec'));
    await tester.pumpAndSettle();
    expect(find.text('imported_app'), findsWidgets);
    expect(await _read(tester, repository), isEmpty);
    await tester.enterText(_field('Project name'), 'Renamed project');
    final save = find.widgetWithText(FilledButton, 'Save');
    await tester.scrollUntilVisible(
      save,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(save);
    await tester.pumpAndSettle();
    final draft = (await _read(tester, repository)).single.draft;
    expect(draft.name, 'Renamed project');
    expect(draft.members.single.dependencies.single.constraint, '^1.0.0');
    await _finish(tester, repository);
  });
  testWidgets('package details adds to both selected projects', (tester) async {
    final repository = await _launch(tester, openPackage: true);
    await tester.tap(find.byTooltip('Add to projects'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('First'));
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add to projects'));
    await tester.pumpAndSettle();
    final projects = (await _read(tester, repository));
    for (final project in projects) {
      expect(
        project.draft.members.single.dependencies.single.name,
        'sample_package',
      );
    }
    await _finish(tester, repository);
  });
}

Future<void> _finish(WidgetTester tester, ProjectsRepository repository) async {
  await tester.pumpWidget(const SizedBox.shrink());
  var closed = false;
  final close = repository.database.close().then((_) => closed = true);
  for (var count = 0; !closed && count < 20; count++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(closed, isTrue);
  await close;
}

Future<List<SavedProject>> _read(
  WidgetTester tester,
  ProjectsRepository repository,
) async {
  List<SavedProject>? result;
  final read = repository.loadProjects().then((projects) => result = projects);
  for (var count = 0; result == null && count < 20; count++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  expect(result, isNotNull);
  return read;
}

Finder _field(String label) => find.widgetWithText(TextFormField, label);

Future<ProjectsRepository> _launch(
  WidgetTester tester, {
  bool openPackage = false,
  bool openProject = false,
  RefreshProjectMetadata? refresh,
}) async {
  final database = FavoritesDatabase(NativeDatabase.memory());
  final logger = AppLogger(FakeLogStore());
  final repository = ProjectsRepository(database, logger);
  var location = openPackage ? '/packages/sample_package' : '/projects';
  if (openProject) {
    final id = await tester.runAsync(
      () => repository.save(ProjectDraft(name: 'Refresh project')),
    );
    location = '/projects/$id';
  }
  final router = createAppRouter(initialLocation: location);
  if (openPackage) {
    await tester.runAsync(() async {
      await repository.save(ProjectDraft(name: 'First'));
      await repository.save(ProjectDraft(name: 'Second'));
    });
  }
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ProjectsRepository>.value(value: repository),
        RepositoryProvider<PackageRepository>.value(value: _Packages()),
        RepositoryProvider<PackageDetailsRepository>.value(value: _Details()),
        RepositoryProvider<RefreshProjectMetadata>.value(
          value:
              refresh ??
              ({required force}) async => FavoriteCheckOutcome.complete,
        ),
      ],
      child: MaterialApp.router(
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

class _Picker extends FilePickerPlatform {
  @override
  Future<List<PlatformFile>> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    FileType type = FileType.any,
    List<String>? allowedExtensions,
    Function(FilePickerStatus)? onFileLoading,
    int compressionQuality = 0,
    AndroidOptions androidOptions = const AndroidOptions(),
    DarwinOptions darwinOptions = const DarwinOptions(),
    WindowsOptions windowsOptions = const WindowsOptions(),
    LinuxOptions linuxOptions = const LinuxOptions(),
    WebOptions webOptions = const WebOptions(),
  }) async => [_Manifest()];
}

final class _Manifest extends PlatformFile {
  final _bytes = utf8.encode(
    'name: imported_app\ndependencies:\n  http: ^1.0.0\n',
  );

  @override
  String get name => 'pubspec.yaml';

  @override
  Uri get uri => Uri.parse('memory:pubspec.yaml');

  @override
  Never get xFile => throw UnsupportedError('Use the byte stream');

  @override
  int lengthSync() => _bytes.length;

  @override
  Future<int> length() async => _bytes.length;

  @override
  Future<Uint8List> readAsBytes() async => _bytes;

  @override
  Stream<Uint8List> readAsByteStream() => Stream.value(_bytes);
}

class _Packages implements PackageRepository {
  @override
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    PackageCategory? category,
    Uri? continuation,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata = false,
  }) async => PackageListPage(
    packages: [
      const PackageInfo(name: 'sample_package', latestVersion: '2.0.0'),
    ],
  );
}

class _Details implements PackageDetailsRepository {
  @override
  Future<PackageDetails?> fetchPackageInfo(String packageName) async =>
      PackageDetails(
        pubDevLink: 'https://pub.dev/packages/sample_package',
        documentationLink:
            'https://pub.dev/documentation/sample_package/latest/',
        version: '2.0.0',
        platforms: [],
      );
}
