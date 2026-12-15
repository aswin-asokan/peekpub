import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:m3e_loading_indicator/m3e_loading_indicator.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/themes/dark_theme.dart';
import 'package:trelza_peekpub/core/themes/light_theme.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/package_search.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/package_page/presentation/screens/package_page.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/data/pubspec_import.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_editor.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_icon.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_overview_card.dart';
import 'package:trelza_peekpub/features/projects/presentation/projects_page.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/update_status_colors.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';

import '../favorites/fake_log_store.dart';
import '../platform_variants.dart';

void main() {
  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets('project detail cards are readable in ${themeMode.name}', (
      tester,
    ) async {
      final compact = themeMode == ThemeMode.light;
      await tester.binding.setSurfaceSize(Size(compact ? 320 : 400, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final releaseDate = DateTime(2024, 12, 8, 12);
      final repository = await _launch(
        tester,
        openProject: true,
        themeMode: themeMode,
        textScaler: TextScaler.linear(compact ? 1.6 : 1),
        project: ProjectDraft(
          name: 'PeekPub',
          members: [
            ProjectMember(
              name: 'PeekPub',
              version: '1.0.0+1',
              flutterVersion: '>=3.50.2',
              dartVersion: '^3.14.2',
              usesFlutter: true,
              dependencies: [
                ProjectDependency(
                  name: 'flutter',
                  source: DependencySource.sdk,
                ),
                ProjectDependency(
                  name: 'flutter_localizations',
                  source: DependencySource.sdk,
                ),
                ProjectDependency(
                  name: 'flutter_test',
                  source: DependencySource.sdk,
                  dev: true,
                ),
                ProjectDependency(name: 'sample_package', version: '^2.0.0'),
              ],
            ),
          ],
        ),
        latestPackageVersion: '2.1.0',
        packageReleaseDate: releaseDate,
        packageDiscontinued: !compact,
        sdkFeeds: [
          ProjectSdkFeedsCompanion.insert(
            name: 'flutter',
            version: '3.50.2',
            bundledDart: const Value('3.14.2'),
            checkedAt: releaseDate,
          ),
        ],
      );
      final loc = lookupAppLocalizations(const Locale('en'));
      final flutter = find.text('Flutter');
      final dart = find.text('Dart');
      final flutterPosition = tester.getTopLeft(flutter);
      final dartPosition = tester.getTopLeft(dart);
      if (compact) {
        expect(dartPosition.dy, greaterThan(flutterPosition.dy));
      } else {
        expect(dartPosition.dy, closeTo(flutterPosition.dy, 2));
        expect(dartPosition.dx, greaterThan(flutterPosition.dx));
      }
      expect(find.text('1.0.0+1'), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(ProjectIcon)).dy,
        tester.getBottomLeft(find.widgetWithText(MetadataBadge, '1.0.0+1')).dy,
      );
      expect(find.text('${loc.projectLatest}: 3.14.2'), findsOneWidget);
      final current = find.text(loc.packageUpToDate);
      expect(current, findsNWidgets(2));
      final scheme = tester.element(flutter).colorScheme;
      final statusColors = tester.element(flutter).statusColors;
      expect(
        tester.widgetList<Text>(current).map((text) => text.style?.color),
        List.filled(
          2,
          UpdateStatus.upToDate.colorsFor(statusColors).foreground,
        ),
      );
      expect(tester.widget<Text>(flutter).style?.color, scheme.onSurface);

      final package = find.text('sample_package');
      await tester.ensureVisible(package);
      await tester.pumpAndSettle();
      expect(find.text('(1)'), findsOneWidget);
      expect(find.text('flutter'), findsNothing);
      expect(find.text('flutter_localizations'), findsNothing);
      expect(find.text('flutter_test'), findsNothing);
      expect(find.text(loc.projectDevDependencies), findsNothing);
      expect(find.text('^2.0.0 \u2192 2.1.0'), findsOneWidget);
      expect(
        tester.widget<Text>(find.text(loc.packageUpdateAvailable)).style?.color,
        UpdateStatus.updateAvailable.colorsFor(statusColors).foreground,
      );
      expect(find.text('${loc.projectReleaseDate} · 8/12/24'), findsOneWidget);
      expect(
        find.text(compact ? loc.lowMaintenance : loc.discontinued),
        findsOneWidget,
      );
      expect(tester.widget<Text>(package).style?.color, scheme.onSurface);
      expect(tester.takeException(), isNull);
      await _finish(tester, repository);
    });
  }

  for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
    testWidgets(
      'project overview and creation sheet fit in ${themeMode.name}',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(320, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final repository = await _launch(
          tester,
          themeMode: themeMode,
          textScaler: const TextScaler.linear(1.6),
          project: ProjectDraft(
            name: 'PeekPub',
            importedFromPubspec: true,
            members: [
              ProjectMember(
                name: 'trelza_peekpub',
                dartVersion: '>=3.0.0',
                usesFlutter: true,
                dependencies: [
                  ProjectDependency(name: 'sample_package', version: '2.0.0'),
                ],
              ),
            ],
          ),
          latestPackageVersion: '2.0.0',
          packageReleaseDate: DateTime.utc(2024),
          packageDiscontinued: themeMode == ThemeMode.dark,
        );
        final loc = lookupAppLocalizations(const Locale('en'));
        expect(find.text(loc.projectWarnings(1)), findsOneWidget);
        expect(find.text('pubspec.yaml · Flutter'), findsOneWidget);
        expect(
          tester.getBottomLeft(find.byType(ProjectIcon)).dy,
          tester.getBottomLeft(find.text('pubspec.yaml · Flutter')).dy,
        );
        expect(find.text('SDK >=3.0.0'), findsOneWidget);
        expect(find.text(loc.projectPackageCount(1)), findsOneWidget);
        final currentStatus = find.text(loc.projectAllUpToDate);
        final scheme = tester.element(currentStatus).colorScheme;
        final statusColors = tester.element(currentStatus).statusColors;
        expect(
          tester.widget<Text>(currentStatus).style?.color,
          UpdateStatus.upToDate.colorsFor(statusColors).foreground,
        );
        expect(find.byIcon(Symbols.folder_rounded), findsWidgets);
        expect(find.text(loc.lastChecked(loc.projectToday)), findsNothing);
        expect(find.byType(ChoiceChip), findsNothing);

        final search = find.byType(TextField);
        final launcher = find.text(loc.projectSearch);
        expect(tester.widget<Text>(launcher).textAlign, TextAlign.center);
        expect(search, findsNothing);
        expect(
          tester.getTopLeft(find.byType(ProjectOverviewCard)).dy -
              tester.getBottomLeft(find.byType(AppBar)).dy,
          AppStyles.itemGap,
        );
        await tester.tap(launcher);
        await tester.pumpAndSettle();
        expect(tester.widget<TextField>(search).autofocus, isTrue);
        expect(find.text(loc.projectAdd), findsNothing);
        await tester.enterText(search, 't');
        await tester.pumpAndSettle();
        expect(find.byType(ProjectOverviewCard), findsNothing);
        await tester.enterText(search, 'unknown');
        await tester.pumpAndSettle();
        final noMatches = find.text(loc.projectNoMatches);
        expect(noMatches, findsOneWidget);
        expect(
          tester.widget<Text>(noMatches).style?.color,
          scheme.onSurfaceVariant,
        );
        await tester.enterText(search, ' TRELZA ');
        await tester.pumpAndSettle();
        expect(find.text('PeekPub'), findsOneWidget);
        expect(find.text(loc.searchResults), findsOneWidget);
        await tester.tap(find.text('PeekPub'));
        await tester.pumpAndSettle();
        expect(find.byType(ProjectPage), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(tester.widget<TextField>(search).controller!.text, ' TRELZA ');
        await tester.tap(find.byTooltip(loc.clearSearch));
        await tester.pumpAndSettle();
        expect(find.byType(ProjectOverviewCard), findsNothing);
        await tester.tap(find.byTooltip('Back'));
        await tester.pumpAndSettle();

        await tester.tap(find.text(loc.projectAdd));
        await tester.pumpAndSettle();
        expect(
          find.text(loc.projectCreationTitle).hitTestable(),
          findsOneWidget,
        );
        expect(find.text(loc.projectPubspecDescription), findsOneWidget);
        expect(find.text(loc.projectManualDescription), findsOneWidget);
        expect(tester.takeException(), isNull);
        await _finish(tester, repository);
      },
    );
  }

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
      expect(find.byIcon(Symbols.refresh_rounded), findsNothing);
      final refresh = find.descendant(
        of: find.byType(ProjectPage),
        matching: find.byType(ListView),
      );
      await tester.drag(refresh, const Offset(0, 350));
      await tester.pumpAndSettle();
      expect(find.text(message), findsOneWidget);
      expect(requests, [false, true]);
      await tester.drag(refresh, const Offset(0, 350));
      await tester.pumpAndSettle();
      expect(requests, [false, true, true]);
      await _finish(tester, repository);
    });
  }

  for (final details in [false, true]) {
    testWidgets(
      'pull to refresh keeps project ${details ? "details" : "list"} visible',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(400, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final pending = Completer<FavoriteCheckOutcome>();
        final repository = await _launch(
          tester,
          project: ProjectDraft(name: 'Refresh project'),
          openProject: details,
          refresh: ({required force}) async =>
              force ? pending.future : FavoriteCheckOutcome.complete,
        );
        await tester.drag(
          find.byType(M3EPullToRefreshIndicator),
          const Offset(0, 350),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        final indicator = find.byType(M3EContainedLoadingIndicator);
        expect(tester.getSize(indicator), const Size.square(48));
        expect(find.text('Refresh project'), findsOneWidget);
        pending.complete(FavoriteCheckOutcome.failed);
        await tester.pumpAndSettle();
        expect(indicator, findsNothing);
        expect(find.text('Could not check for updates.'), findsOneWidget);
        expect(find.text('Refresh project'), findsOneWidget);
        await _finish(tester, repository);
      },
    );
  }

  testWidgets('marks the selected project dependency as updated', (
    tester,
  ) async {
    final repository = await _launch(
      tester,
      openProject: true,
      project: ProjectDraft(
        name: 'Workspace',
        members: [
          ProjectMember(
            name: 'app',
            dependencies: [
              ProjectDependency(name: 'sample_package', version: '^1.0.0'),
            ],
          ),
          ProjectMember(
            name: 'tool',
            dependencies: [
              ProjectDependency(
                name: 'sample_package',
                version: '1.1.0',
                dev: true,
              ),
            ],
          ),
        ],
      ),
      latestPackageVersion: '2.0.0',
    );
    final loc = lookupAppLocalizations(const Locale('en'));
    final markUpdated = find.widgetWithText(
      OutlinedButton,
      loc.markPackageUpdated,
    );
    expect(markUpdated, findsWidgets);
    expect(
      tester.widget<OutlinedButton>(markUpdated.first).onPressed,
      isNotNull,
    );
    await tester.ensureVisible(markUpdated.first);
    await tester.tap(markUpdated.first);
    await tester.pumpAndSettle();

    final members = (await _read(tester, repository)).single.draft.members;
    expect(members.first.dependencies.single.version, '2.0.0');
    expect(members.last.dependencies.single.version, '1.1.0');
    await tester.pumpAndSettle();
    final normalRow = find.ancestor(
      of: find.text('sample_package').first,
      matching: find.byType(InkWell),
    );
    expect(find.descendant(of: normalRow, matching: markUpdated), findsNothing);
    expect(
      find.descendant(of: normalRow, matching: find.text(loc.packageUpToDate)),
      findsOneWidget,
    );
    await _finish(tester, repository);
  });

  test(
    'file picker validates all filenames, sizes and package identities',
    () async {
      final original = FilePickerPlatform.instance;
      addTearDown(() => FilePickerPlatform.instance = original);
      Future<ProjectDraft?> pick(List<PlatformFile> files, {bool mono = true}) {
        FilePickerPlatform.instance = _Picker(
          Completer<List<PlatformFile>>()..complete(files),
        );
        return pickPubspecs('Choose', isMonorepo: mono);
      }

      final files = [
        _Manifest(),
        _Manifest('pubspec.yaml', 'name: core'),
        _Manifest('pubspec (12).yaml', 'name: web_app'),
      ];
      expect((await pick(files))!.members, hasLength(3));
      expect(await pick([]), isNull);
      await expectLater(
        pick(files, mono: false),
        throwsA(isA<MultiplePubspecsException>()),
      );
      for (final bad in [
        _Manifest('pubspec (a).yaml', 'name: other'),
        _Manifest('pubspec (1).yalm', 'name: other'),
        _Manifest('unrelated.yaml', 'name: other'),
        _Manifest('pubspec (1).yaml'),
        _Manifest('pubspec.yaml', 'name: ['),
        _Manifest('pubspec.yaml', 'x' * 1048577),
      ]) {
        await expectLater(
          pick([_Manifest(), bad]),
          throwsA(isA<PubspecImportException>()),
        );
      }
    },
  );

  testWidgets(
    'manual monorepo retains the second section when removing the first',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(800, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = await _launch(tester);
      await tester.tap(find.text('Add Project'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Monorepo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manual'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('Project name'), 'Repo');
      await tester.enterText(_field('Member package'), 'app');
      await tester.tap(find.text('Add member'));
      await tester.pumpAndSettle();
      await tester.enterText(_field('Member package').last, 'core');
      await tester.tap(find.byTooltip('Remove member').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove member').last);
      await tester.pumpAndSettle();
      expect(find.text('core'), findsOneWidget);
      expect(find.byTooltip('Remove member'), findsNothing);
      await tester.tap(_editorSave());
      await tester.pumpAndSettle();
      final draft = (await _read(tester, repository)).single.draft;
      expect(draft.isMonorepo, isTrue);
      expect(draft.members.single.name, 'core');
      await _finish(tester, repository);
    },
  );

  testWidgets(
    'monorepo sheet and editor fit scaled Malayalam on a narrow screen',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(320, 700));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = await _launch(
        tester,
        locale: const Locale('ml'),
        themeMode: ThemeMode.dark,
        textScaler: const TextScaler.linear(1.6),
      );
      final loc = AppLocalizations.of(
        tester.element(find.byType(ProjectsPage)),
      )!;
      for (final label in [
        loc.projectAdd,
        loc.projectMonorepo,
        loc.projectManual,
      ]) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }
      await tester.scrollUntilVisible(
        find.text(loc.projectAddMember),
        180,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      expect(find.text(loc.projectAddMember), findsOneWidget);
      await _finish(tester, repository);
    },
  );

  testWidgets('numbered manifests form one project and SDK rows stay hidden', (
    tester,
  ) async {
    final original = FilePickerPlatform.instance;
    addTearDown(() => FilePickerPlatform.instance = original);
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    FilePickerPlatform.instance = _Picker(
      Completer<List<PlatformFile>>()..complete([
        _Manifest(
          'pubspec.yaml',
          'name: app\ndescription: First monorepo package\ndependencies:\n  flutter: {sdk: flutter}\n  flutter_bloc: any\ndev_dependencies:\n  flutter_test: {sdk: flutter}',
        ),
        _Manifest(
          'pubspec (1).yaml',
          'name: core\ndescription: Second monorepo package\ndependencies:\n  flutter_localizations: {sdk: flutter}',
        ),
      ]),
    );
    final repository = await _launch(tester);
    await tester.tap(find.text('Add Project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Monorepo'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pubspec'));
    await tester.pumpAndSettle();
    expect(find.text('First monorepo package'), findsOneWidget);
    expect(find.text('Second monorepo package'), findsNothing);
    await tester.enterText(_field('Project name'), 'Repo');
    expect(find.text('flutter_bloc'), findsOneWidget);
    expect(find.text('flutter'), findsNothing);
    expect(find.text('flutter_test'), findsNothing);
    expect(find.text('flutter_localizations'), findsNothing);
    expect(find.text('(1)'), findsOneWidget);
    expect(find.text('(0)'), findsOneWidget);
    await tester.tap(find.byTooltip('Remove dependency'));
    await tester.pumpAndSettle();
    await tester.tap(_editorSave());
    await tester.pumpAndSettle();
    final draft = (await _read(tester, repository)).single.draft;
    expect(draft.members.map((m) => m.name), ['app', 'core']);
    expect(draft.members.first.isFlutter, isTrue);
    expect(draft.members.first.dependencies.map((d) => d.name), [
      'flutter',
      'flutter_test',
    ]);
    expect(draft.publicPackages, isEmpty);
    FilePickerPlatform.instance = _Picker(
      Completer<List<PlatformFile>>()..complete([
        _Manifest('pubspec (2).yaml', 'name: core\nversion: 2.0.0'),
      ]),
    );
    await tester.tap(
      find.byWidgetPredicate((widget) => widget is PopupMenuButton),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Re-import pubspecs'));
    await tester.pumpAndSettle();
    expect(find.text('flutter'), findsNothing);
    await tester.tap(_editorSave());
    await tester.pumpAndSettle();
    final updated = (await _read(tester, repository)).single.draft;
    expect(updated.members.first.isFlutter, isTrue);
    expect(updated.members.last.version, '2.0.0');
    expect(updated.name, 'Repo');
    expect(updated.description, 'First monorepo package');
    expect(find.text('First monorepo package'), findsOneWidget);
    await _finish(tester, repository);
  });

  testWidgets('project icon can be picked, saved, reopened and removed', (
    tester,
  ) async {
    final original = FilePickerPlatform.instance;
    final picker = _Picker();
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = original);
    final repository = await _launch(tester);
    await tester.tap(find.text('Add Project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manual'));
    await tester.pumpAndSettle();
    await tester.enterText(_field('Project name'), 'Example');
    expect(find.byIcon(Symbols.folder_rounded), findsOneWidget);
    await tester.tap(find.text('Choose icon'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Symbols.folder_rounded), findsOneWidget);

    Future<void> choose(String label, PlatformFile file) async {
      picker.icon = file;
      final button = tester.widget<TextButton>(
        find.widgetWithText(TextButton, label),
      );
      // The engine image codec completes outside the fake test clock.
      await tester.runAsync(button.onPressed! as Future<void> Function());
      await tester.pumpAndSettle();
    }

    final logo = await tester.runAsync(
      () => rootBundle.load('assets/logo/logo.png'),
    );
    await choose(
      'Choose icon',
      _Manifest.bytes('logo.png', Uint8List.sublistView(logo!)),
    );
    expect(find.text('Change icon'), findsOneWidget);
    await choose('Change icon', _Manifest('bad.png', 'not an image'));
    expect(find.textContaining('Couldn’t load the icon'), findsOneWidget);
    expect(await _read(tester, repository), isEmpty);
    await tester.tap(_editorSave());
    await tester.pumpAndSettle();
    final saved = (await _read(tester, repository)).single.draft;
    final png = saved.iconPng!;
    expect(ByteData.sublistView(png).getUint32(20), projectIconSize);
    expect(saved.mergeReimport(ProjectDraft()).draft.iconPng, png);
    expect(find.byType(Image), findsWidgets);
    await tester.tap(
      find.byWidgetPredicate((widget) => widget is PopupMenuButton),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit project'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove icon'));
    await tester.pumpAndSettle();
    expect(find.byIcon(Symbols.folder_rounded), findsOneWidget);
    await tester.tap(_editorSave());
    await tester.pumpAndSettle();
    expect((await _read(tester, repository)).single.draft.iconPng, isNull);
    await _finish(tester, repository);
  });

  testWidgets('manual project persists only after Save', (tester) async {
    await tester.binding.setSurfaceSize(const Size(640, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await _launch(tester, themeMode: ThemeMode.dark);
    await tester.tap(find.text('Add Project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Manual'));
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(_field('Flutter version')).dy,
      tester.getTopLeft(_field('Dart version')).dy,
    );
    await tester.enterText(_field('Project name'), 'My application');
    await tester.enterText(_field('Project info'), 'Internal app description');
    await tester.enterText(_field('Member package'), 'my_application');
    await tester.enterText(_field('Package version'), '1.2.3');
    await tester.enterText(_field('Dart version'), '3.14.2');
    await tester.tap(find.text('Add dependency'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'sample');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('sample_package'));
    await tester.pumpAndSettle();
    expect(find.text('sample_package'), findsOneWidget);
    expect(find.text('(1)'), findsOneWidget);
    final useLatest = find.text('Use latest version (v2.0.0)');
    await tester.ensureVisible(useLatest);
    await tester.pumpAndSettle();
    await tester.tap(useLatest);
    await tester.pumpAndSettle();
    final dev = find.text('Dev dependency');
    await tester.ensureVisible(dev);
    await tester.pumpAndSettle();
    await tester.tap(dev);
    await tester.pumpAndSettle();
    expect(await _read(tester, repository), isEmpty);
    final save = _editorSave();
    expect(save.hitTestable(), findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final draft = (await _read(tester, repository)).single.draft;
    expect(draft.name, 'My application');
    expect(draft.description, 'Internal app description');
    expect(draft.importedFromPubspec, isFalse);
    expect(draft.members.single.name, 'my_application');
    expect(draft.members.single.version, '1.2.3');
    expect(draft.members.single.dartVersion, '3.14.2');
    expect(draft.members.single.dependencies.single.name, 'sample_package');
    expect(draft.members.single.dependencies.single.version, '2.0.0');
    expect(draft.members.single.dependencies.single.dev, isTrue);
    await tester.pumpAndSettle();
    expect(find.text('My application'), findsWidgets);
    expect(find.text('Internal app description'), findsOneWidget);
    await _finish(tester, repository);
  });

  testWidgets('Edit project waits for package data before showing the form', (
    tester,
  ) async {
    final repository = _DelayedPackages(
      FavoritesDatabase(NativeDatabase.memory()),
      AppLogger(FakeLogStore()),
    );
    await _launch(tester, repositoryOverride: repository, openProject: true);
    repository.hold = true;
    await tester.tap(
      find.byWidgetPredicate((widget) => widget is PopupMenuButton),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit project'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    final loader = find.descendant(
      of: find.byType(ProjectEditor),
      matching: find.byType(M3ELoadingIndicator),
    );
    expect(loader, findsOneWidget);
    expect(_field('Project name'), findsNothing);
    repository.ready.complete();
    await tester.pumpAndSettle();
    expect(loader, findsNothing);
    expect(_field('Project name'), findsOneWidget);
    await _finish(tester, repository);
  });

  testWidgets('back from Edit project returns to the same project', (
    tester,
  ) async {
    final repository = await _launch(
      tester,
      project: ProjectDraft(name: 'Back target'),
    );
    await tester.tap(find.text('Back target'));
    await tester.pumpAndSettle();
    final projectPage = find.byType(ProjectPage);
    final projectElement = tester.element(projectPage);
    final projectNavigator = Navigator.of(projectElement);
    final projectId = tester.widget<ProjectPage>(projectPage).id;
    final router = GoRouter.of(projectElement);

    for (final action in ['toolbar', 'system', 'discard']) {
      await tester.tap(
        find.byWidgetPredicate((widget) => widget is PopupMenuButton),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit project'));
      await tester.pumpAndSettle();
      expect(_editorSave(), findsOneWidget);
      expect(router.state.uri.path, '/projects/$projectId/edit');
      expect(
        Navigator.of(tester.element(_editorSave())),
        same(projectNavigator),
      );
      expect(find.byType(NavigationRail), findsNothing);
      if (action == 'discard') {
        await tester.enterText(_field('Project name'), 'Unsaved name');
      }
      if (action == 'toolbar') {
        await tester.tap(find.byType(BackButton));
      } else {
        await tester.binding.handlePopRoute();
      }
      await tester.pumpAndSettle();
      if (action == 'discard') {
        await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
        await tester.pumpAndSettle();
        expect(_editorSave(), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(find.widgetWithText(TextButton, 'Discard draft'));
        await tester.pumpAndSettle();
      }
      expect(projectPage, findsOneWidget, reason: action);
      expect(tester.element(projectPage), same(projectElement), reason: action);
      expect(router.state.uri.path, '/projects/$projectId');
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.text('Back target'), findsOneWidget);
      expect(_editorSave(), findsNothing);
    }
    await _finish(tester, repository);
  });

  testWidgets('editing in the right pane returns to updated project details', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await _launch(
      tester,
      project: ProjectDraft(name: 'Original'),
    );
    final list = find.byType(ProjectsPage);
    final details = find.byType(ProjectPage);
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Original'));
    final original = tester.element(details);
    Future<void> edit() async {
      await tap(find.byWidgetPredicate((widget) => widget is PopupMenuButton));
      await tap(find.text('Edit project'));
      expect(
        tester.getTopRight(list).dx,
        lessThan(tester.getTopLeft(find.byType(ProjectEditor)).dx),
      );
      expect(find.byType(CloseButton), findsNothing);
      expect(find.byType(BackButton), findsOneWidget);
    }

    await edit();
    await tap(find.byType(BackButton));
    expect(tester.element(details), same(original));
    await edit();
    await tester.enterText(_field('Project name'), 'Updated');
    final search = find.byType(PackageSearch);
    await tap(find.text('Add dependency'));
    expect(tester.getTopRight(list).dx, lessThan(tester.getTopLeft(search).dx));
    await tap(find.text('Original'));
    await tap(find.widgetWithText(TextButton, 'Cancel'));
    expect(search, findsOneWidget);
    await tap(find.byIcon(Symbols.arrow_back_rounded));
    expect(find.text('Updated'), findsOneWidget);
    await tap(find.text('Add dependency'));
    await tester.enterText(
      find.descendant(of: search, matching: find.byType(EditableText)),
      'sample',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tap(find.text('sample_package'));
    expect(search, findsNothing);
    await tap(_editorSave());
    expect(tester.element(details), same(original));
    expect(
      find.descendant(of: details, matching: find.text('sample_package')),
      findsOneWidget,
    );
    for (final pane in [list, details]) {
      expect(
        find.descendant(of: pane, matching: find.text('Updated')),
        findsOneWidget,
      );
    }
    await _finish(tester, repository);
  });

  testWidgets('new project uses the detail pane and survives resizing', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await _launch(
      tester,
      project: ProjectDraft(name: 'Existing'),
    );
    await tester.tap(find.text('Existing'));
    await tester.pumpAndSettle();
    final list = find.byType(ProjectsPage);
    final original = tester.element(find.byType(ProjectPage));

    Future<void> create() async {
      await tester.tap(find.text('Add Project'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Manual').last);
      await tester.pumpAndSettle();
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(
        tester.getTopRight(list).dx,
        lessThan(tester.getTopLeft(_editorSave()).dx),
      );
    }

    await create();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(tester.element(find.byType(ProjectPage)), same(original));

    await create();
    await tester.enterText(_field('Project name'), 'Created');
    await tester.binding.setSurfaceSize(const Size(400, 800));
    await tester.pumpAndSettle();
    expect(list, findsNothing);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.text('Created'), findsOneWidget);
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    await tester.pumpAndSettle();
    await tester.tap(_editorSave());
    await tester.pumpAndSettle();
    expect(list, findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ProjectPage),
        matching: find.text('Created'),
      ),
      findsOneWidget,
    );
    await _finish(tester, repository);
  });

  testWidgets('dependency search stays in the new project pane', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await _launch(
      tester,
      project: ProjectDraft(name: 'Existing'),
    );
    final list = find.byType(ProjectsPage);
    final search = find.byType(PackageSearch);
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Add Project'));
    await tap(find.text('Manual').last);
    await tester.enterText(_field('Project name'), 'Draft');
    await tap(find.text('Add dependency'));
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(tester.getTopRight(list).dx, lessThan(tester.getTopLeft(search).dx));
    await tap(find.byIcon(Symbols.arrow_back_rounded));
    expect(find.text('Draft'), findsOneWidget);

    await tap(find.text('Add dependency'));
    await tester.enterText(
      find.descendant(of: search, matching: find.byType(EditableText)),
      'sample',
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    await tester.binding.setSurfaceSize(const Size(400, 800));
    await tester.pumpAndSettle();
    expect(list, findsNothing);
    expect(find.text('sample_package'), findsOneWidget);
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    await tester.pumpAndSettle();
    await tap(find.text('sample_package'));
    expect(search, findsNothing);
    expect(find.text('Draft'), findsOneWidget);
    expect(find.text('sample_package'), findsOneWidget);

    await tap(find.text('Add dependency'));
    await tap(find.text('Existing'));
    await tap(find.widgetWithText(TextButton, 'Cancel'));
    expect(search, findsOneWidget);
    await tap(find.text('Existing'));
    await tap(find.widgetWithText(TextButton, 'Discard draft'));
    expect(find.byType(ProjectPage), findsOneWidget);
    expect(search, findsNothing);
    await _finish(tester, repository);
  });

  testWidgets('project selection respects unsaved changes in the detail pane', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1920, 900));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await _launch(
      tester,
      themeMode: ThemeMode.light,
      project: ProjectDraft(name: 'Existing'),
    );
    final existing = find.descendant(
      of: find.byType(ProjectsPage),
      matching: find.text('Existing'),
    );
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    Future<void> create() async {
      await tap(find.text('Add Project'));
      await tap(find.text('Manual').last);
    }

    await create();
    final close = find.byType(CloseButton);
    final closePosition = tester.getCenter(close);
    expect(
      tester.getCenter(find.text('New project')).dx,
      tester.getCenter(_field('Project name')).dx,
    );
    await tap(existing);
    expect(_editorSave(), findsNothing);
    expect(find.byType(ProjectPage), findsOneWidget);
    expect(tester.getCenter(close), closePosition);

    await create();
    await tester.enterText(_field('Project name'), 'Unsaved');
    await tap(existing);
    await tap(find.widgetWithText(TextButton, 'Cancel'));
    expect(find.text('Unsaved'), findsOneWidget);
    await tap(close);
    await tap(find.widgetWithText(TextButton, 'Cancel'));
    await tap(existing);
    await tap(find.widgetWithText(TextButton, 'Discard draft'));
    expect(_editorSave(), findsNothing);
    expect(find.byType(ProjectPage), findsOneWidget);
    expect((await _read(tester, repository)).single.draft.name, 'Existing');
    await _finish(tester, repository);
  });

  testWidgets('Add Project clears the Android exit snackbar', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await _launch(
      tester,
      textScaler: TextScaler.linear(1.6),
    );
    final fab = find.byType(FloatingActionButton);
    final resting = tester.getRect(fab);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Press back again to close the app'), findsOneWidget);
    expect(
      tester.getRect(fab).bottom,
      lessThanOrEqualTo(tester.getRect(find.byType(SnackBar)).top),
    );

    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.getRect(fab), resting);
    await _finish(tester, repository);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('project import blocks navigation rail taps', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1200, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await _launch(tester);
    final settings = tester.getCenter(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.byIcon(Symbols.settings_rounded),
      ),
    );
    await tester.tap(find.text('Add Project'));
    await tester.pumpAndSettle();
    expect(find.text('Pubspec'), findsOneWidget);

    await tester.tapAt(settings);
    await tester.pumpAndSettle();
    expect(find.text('Pubspec'), findsNothing);
    expect(find.byType(ProjectsPage), findsOneWidget);
    await _finish(tester, repository);
  });

  testWidgets('closing Projects ignores a late picker error', (tester) async {
    final original = FilePickerPlatform.instance;
    final pending = Completer<List<PlatformFile>>();
    final picker = _Picker(pending);
    FilePickerPlatform.instance = picker;
    addTearDown(() => FilePickerPlatform.instance = original);
    final repository = await _launch(tester);
    await tester.tap(find.text('Add Project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pubspec'));
    await tester.pumpAndSettle();
    expect(picker.opened, isTrue);
    await _finish(tester, repository);
    pending.completeError(StateError('picker unavailable'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
  testWidgets('imported pubspec opens a draft and saves edits explicitly', (
    tester,
  ) async {
    final original = FilePickerPlatform.instance;
    FilePickerPlatform.instance = _Picker();
    addTearDown(() => FilePickerPlatform.instance = original);
    await tester.binding.setSurfaceSize(const Size(320, 700));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = await _launch(
      tester,
      themeMode: ThemeMode.light,
      textScaler: const TextScaler.linear(1.6),
    );
    await tester.tap(find.text('Add Project'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pubspec'));
    await tester.pumpAndSettle();
    expect(find.text('imported_app'), findsWidgets);
    expect(await _read(tester, repository), isEmpty);
    await tester.enterText(_field('Project name'), 'Renamed project');
    expect(_field('Dart version'), findsOneWidget);
    expect(_field('Flutter version'), findsOneWidget);
    expect(
      tester.getTopLeft(_field('Dart version')).dy,
      greaterThan(tester.getTopLeft(_field('Flutter version')).dy),
    );
    final nameInput = tester.widget<TextField>(
      find.descendant(
        of: _field('Project name'),
        matching: find.byType(TextField),
      ),
    );
    expect(nameInput.decoration?.enabledBorder, isA<OutlineInputBorder>());
    expect(nameInput.decoration?.labelStyle?.fontSize, 14);
    await tester.enterText(_field('Dart version'), '^3.6.0');
    await tester.scrollUntilVisible(
      _field('Version'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(_field('Version'), findsOneWidget);
    expect(
      tester.widget<TextFormField>(_field('Version')).controller?.text,
      '^1.0.0',
    );
    await tester.enterText(_field('Version'), '1.3.0');
    final save = _editorSave();
    expect(save.hitTestable(), findsOneWidget);
    await tester.tap(save);
    await tester.pumpAndSettle();
    final draft = (await _read(tester, repository)).single.draft;
    expect(draft.name, 'Renamed project');
    expect(draft.members.single.dependencies.single.version, '1.3.0');
    expect(draft.members.single.dartVersion, '^3.6.0');
    await tester.tap(
      find.byWidgetPredicate((widget) => widget is PopupMenuButton),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Re-import pubspecs'));
    await tester.pumpAndSettle();
    expect(_editorSave(), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(
      (await _read(tester, repository)).single.draft.toJson(),
      draft.toJson(),
    );

    await tester.tap(
      find.byWidgetPredicate((widget) => widget is PopupMenuButton),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit project'));
    await tester.pumpAndSettle();
    expect(find.text('Edit project'), findsOneWidget);
    expect(save.hitTestable(), findsOneWidget);
    await tester.scrollUntilVisible(
      _field('Version'),
      160,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.widget<TextFormField>(_field('Version')).controller?.text,
      '1.3.0',
    );
    expect(tester.takeException(), isNull);
    await _finish(tester, repository);
  });
  for (final origin in ['', '/favorites', '/search']) {
    testWidgets(
      '$origin/packages keeps project creation and dependency search in the detail pane',
      (tester) async {
        await tester.binding.setSurfaceSize(const Size(1200, 800));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final repository = await _launch(
          tester,
          initialLocation: '$origin/packages/sample_package',
        );
        final pane = tester.getRect(find.byType(PackagePage));
        expect(pane.left, greaterThan(400));
        Future<void> tap(Finder target) async {
          await tester.tap(target);
          await tester.pumpAndSettle();
        }

        await tap(find.byTooltip('Add to projects'));
        await tap(find.text('New project'));
        expect(tester.getRect(find.byType(ProjectEditor)), pane);
        await tester.enterText(_field('Project name'), 'From package');
        await tap(find.text('Add dependency'));
        expect(tester.getRect(find.byType(PackageSearch).last), pane);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.text('From package'), findsOneWidget);
        await tap(_editorSave());
        expect(tester.getRect(find.byType(ProjectPage)), pane);
        await _finish(tester, repository);
      },
    );
  }
  testWidgets('package details adds to both selected projects', (tester) async {
    final repository = await _launch(tester, openPackage: true);
    await tester.tap(find.byTooltip('Add to projects'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('First'));
    await tester.tap(find.text('Second'));
    await tester.tap(find.text('Use latest version'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Add to projects'));
    await tester.pumpAndSettle();
    final projects = (await _read(tester, repository));
    for (final project in projects) {
      expect(
        project.draft.members.single.dependencies.single.name,
        'sample_package',
      );
      expect(project.draft.members.single.dependencies.single.version, '2.0.0');
    }
    await _finish(tester, repository);
  });

  testWidgets(
    'wide project selection survives resizing and nested package Back',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 800));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = await _launch(
        tester,
        project: ProjectDraft(
          name: 'Wide project',
          members: [
            ProjectMember(
              name: 'Wide project',
              dependencies: [
                ProjectDependency(name: 'sample_package', version: '1.0.0'),
              ],
            ),
          ],
        ),
      );
      final list = find.byType(ProjectsPage);
      final project = find.byType(ProjectPage);
      expect(
        find.text('Select a project to view its details.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Wide project'));
      await tester.pumpAndSettle();
      final element = tester.element(project);
      expect(
        tester.getTopRight(list).dx,
        lessThan(tester.getTopLeft(project).dx),
      );
      await tester.tap(
        find.descendant(of: project, matching: find.text('sample_package')),
      );
      await tester.pumpAndSettle();
      expect(list, findsOneWidget);
      expect(find.byType(PackagePage), findsOneWidget);
      expect(find.byType(NavigationRail), findsOneWidget);
      await tester.binding.setSurfaceSize(const Size(400, 800));
      await tester.pumpAndSettle();
      expect(list, findsNothing);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(tester.element(project), same(element));
      await tester.binding.setSurfaceSize(const Size(1200, 800));
      await tester.pumpAndSettle();
      expect(list, findsOneWidget);
      expect(tester.element(project), same(element));
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(project, findsNothing);
      expect(
        find.text('Select a project to view its details.'),
        findsOneWidget,
      );
      await _finish(tester, repository);
    },
    variant: mobileAndDesktop,
  );

  testWidgets('back from package details returns to the project page', (
    tester,
  ) async {
    final repository = await _launch(
      tester,
      initialLocation: '/',
      project: ProjectDraft(
        name: 'PeekPub',
        members: [
          ProjectMember(
            name: 'PeekPub',
            dependencies: [
              ProjectDependency(name: 'sample_package', version: '1.0.0'),
            ],
          ),
        ],
      ),
    );
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationRail),
        matching: find.byIcon(Symbols.folder_rounded),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('PeekPub'));
    await tester.pumpAndSettle();
    final projectPage = find.byType(ProjectPage);
    final projectElement = tester.element(projectPage);
    final projectNavigator = Navigator.of(projectElement);
    final projectId = tester.widget<ProjectPage>(projectPage).id;
    final router = GoRouter.of(projectElement);

    for (final backAction in ['toolbar', 'system', 'browser history']) {
      final projectLocation = router.routeInformationProvider.value;
      await tester.tap(find.text('sample_package'));
      await tester.pumpAndSettle();
      final packagePage = find.byType(PackagePage);
      expect(packagePage, findsOneWidget);
      expect(
        router.state.uri.path,
        '/projects/$projectId/packages/sample_package',
      );
      expect(Navigator.of(tester.element(packagePage)), same(projectNavigator));
      expect(find.byType(NavigationRail), findsNothing);

      switch (backAction) {
        case 'toolbar':
          await tester.tap(find.byType(BackButton));
        case 'system':
          await tester.binding.handlePopRoute();
        case 'browser history':
          await router.routeInformationProvider.didPushRouteInformation(
            projectLocation,
          );
      }
      await tester.pumpAndSettle();
      expect(packagePage, findsNothing);
      expect(
        tester.element(projectPage),
        same(projectElement),
        reason: backAction,
      );
      expect(router.state.uri.path, '/projects/$projectId');
      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(ProjectsPage), findsNothing);
    }

    // Only a second Back takes the user to the projects list.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(projectPage, findsNothing);
    expect(find.byType(ProjectsPage), findsOneWidget);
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

Finder _editorSave() => find.descendant(
  of: find.byType(AppBar),
  matching: find.widgetWithText(FilledButton, 'Save'),
);

class _DelayedPackages extends ProjectsRepository {
  _DelayedPackages(super.database, super.logger);

  bool hold = false;
  final ready = Completer<void>();

  @override
  Stream<List<ProjectPackage>> watchPackages() => hold
      ? ready.future.then<List<ProjectPackage>>((_) => []).asStream()
      : super.watchPackages();
}

Future<ProjectsRepository> _launch(
  WidgetTester tester, {
  ProjectsRepository? repositoryOverride,
  String? initialLocation,
  bool openPackage = false,
  bool openProject = false,
  RefreshProjectMetadata? refresh,
  ProjectDraft? project,
  String? latestPackageVersion,
  DateTime? packageReleaseDate,
  bool? packageDiscontinued,
  List<ProjectSdkFeedsCompanion> sdkFeeds = const [],
  Locale? locale,
  ThemeMode? themeMode,
  TextScaler? textScaler,
}) async {
  final database =
      repositoryOverride?.database ??
      FavoritesDatabase(NativeDatabase.memory());
  final logger = AppLogger(FakeLogStore());
  final repository = repositoryOverride ?? ProjectsRepository(database, logger);
  var location =
      initialLocation ??
      (openPackage ? '/packages/sample_package' : '/projects');
  if (openProject || project != null) {
    final id = await tester.runAsync(() async {
      final id = await repository.save(
        project ?? ProjectDraft(name: 'Refresh project'),
      );
      if (latestPackageVersion != null) {
        await database
            .update(database.projectPackages)
            .write(
              ProjectPackagesCompanion(
                latest: Value(latestPackageVersion),
                publishedAt: Value(packageReleaseDate),
                discontinued: Value(packageDiscontinued),
                checked: const Value(true),
                lastCheckedAt: Value(DateTime.now().toUtc()),
              ),
            );
      }
      if (sdkFeeds.isNotEmpty) {
        await database.batch(
          (batch) => batch.insertAll(database.projectSdkFeeds, sdkFeeds),
        );
      }
      return id;
    });
    if (openProject) location = '/projects/$id';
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
        locale: locale,
        theme: themeMode == null ? null : lightmode,
        darkTheme: themeMode == null ? null : darkmode,
        themeMode: themeMode,
        builder: textScaler == null
            ? null
            : (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(textScaler: textScaler),
                child: child!,
              ),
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
  _Picker([this.pending]);
  final Completer<List<PlatformFile>>? pending;
  bool opened = false;

  PlatformFile? icon;

  @override
  Future<PlatformFile?> pickFile({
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
  }) async {
    expect(allowedExtensions, contains('png'));
    return icon;
  }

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
  }) async {
    opened = true;
    if (pending != null) return pending!.future;
    return [_Manifest()];
  }
}

final class _Manifest extends PlatformFile {
  _Manifest.bytes(this.name, this._bytes);

  _Manifest([
    this.name = 'pubspec.yaml',
    String source = 'name: imported_app\ndependencies:\n  http: ^1.0.0\n',
  ]) : _bytes = utf8.encode(source);

  final Uint8List _bytes;
  @override
  final String name;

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
