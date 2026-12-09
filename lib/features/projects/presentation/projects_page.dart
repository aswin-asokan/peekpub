import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pub_semver/pub_semver.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/projects/data/project_sdk_service.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/data/pubspec_import.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_editor.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/package_release.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';

typedef RefreshProjectMetadata = Future<FavoriteCheckOutcome> Function({
  required bool force,
});

enum _Creation { pubspec, manual }

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  late final _projects = context.read<ProjectsRepository?>()?.watchProjects();
  bool _opening = false;

  Future<void> _create() async {
    setState(() => _opening = true);
    try {
      final mode = await showModalBottomSheet<_Creation>(
        context: context,
        builder: (sheet) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.upload_file),
                title: Text(sheet.loc.projectPubspec),
                onTap: () => Navigator.pop(sheet, _Creation.pubspec),
              ),
              ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(sheet.loc.projectManual),
                onTap: () => Navigator.pop(sheet, _Creation.manual),
              ),
            ],
          ),
        ),
      );
      if (!mounted || mode == null) return;
      final draft = mode == _Creation.manual
          ? ProjectDraft()
          : await _readPubspecs(context);
      if (!mounted || draft == null) return;
      final input = (
        draft: draft,
        previous: null as SavedProject?,
        replaced: <String>[],
      );
      final id = await context.pushNamed<int>('projectEditor', extra: input);
      if (mounted && id != null) {
        await context.pushNamed<void>('project', pathParameters: {'id': '$id'});
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    return Scaffold(
      appBar: AppBar(title: Text(loc.projects)),
      floatingActionButton: _projects == null
          ? null
          : FloatingActionButton(
              tooltip: loc.projectNew,
              onPressed: _opening ? null : _create,
              child: const Icon(Icons.add),
            ),
      body: AppLayout(
        child: _projects == null
            ? Center(child: Text(loc.projectEmpty))
            : StreamBuilder(
                stream: _projects,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(child: Text(loc.projectStorageFailed));
                  }
                  final projects = snapshot.data;
                  if (projects == null) return const Loading();
                  if (projects.isEmpty) {
                    return Center(child: Text(loc.projectEmpty));
                  }
                  return ListView(
                    padding: const EdgeInsets.only(bottom: 88),
                    children: [
                      for (final project in projects)
                        ListTile(
                          leading: const Icon(Icons.folder_outlined),
                          title: Text(project.draft.name),
                          subtitle: project.draft.members.length < 2
                              ? null
                              : Text(
                                  project.draft.members
                                      .map((member) => member.name)
                                      .join(', '),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                          onTap: () => context.pushNamed(
                            'project',
                            pathParameters: {'id': '${project.row.id}'},
                          ),
                        ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class ProjectPage extends StatefulWidget {
  const ProjectPage({super.key, required this.id});

  final int? id;

  @override
  State<ProjectPage> createState() => _ProjectPageState();
}

class _ProjectPageState extends State<ProjectPage> {
  late final _repository = context.read<ProjectsRepository>();
  late final _projects = _repository.watchProjects();
  late final _packages = _repository.watchPackages();
  late final _feeds = _repository.watchSdkFeeds();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) unawaited(_refresh(force: false));
    });
  }

  Future<void> _refresh({bool force = true}) => _run(() async {
    final outcome = await context.read<RefreshProjectMetadata>()(force: force);
    if (!mounted || !force) return;
    final loc = context.loc;
    final message = switch (outcome) {
      FavoriteCheckOutcome.complete => null,
      FavoriteCheckOutcome.partial => loc.favoriteCheckPartial,
      FavoriteCheckOutcome.busy => loc.favoriteCheckBusy,
      FavoriteCheckOutcome.failed => loc.favoriteCheckFailed,
    };
    if (message != null) _message(context, message);
  });

  Future<void> _edit(SavedProject project, {bool reimport = false}) =>
      _run(() async {
        final draft = reimport ? await _readPubspecs(context) : project.draft;
        if (!mounted || draft == null) return;
        final replaced = <String>[];
        if (reimport) {
          draft.name = project.draft.name;
          for (final previous in project.draft.members) {
            final next = draft.members
                .where((member) => member.name == previous.name)
                .firstOrNull;
            if (next == null) {
              if (previous.name.isNotEmpty) replaced.add(previous.name);
              continue;
            }
            next.dartVersion = previous.dartVersion;
            next.flutterVersion = previous.flutterVersion;
            if (next.dartRequirement != previous.dartRequirement ||
                next.flutterRequirement != previous.flutterRequirement ||
                next.version != previous.version) {
              replaced.add(previous.name);
            }
            for (final dependency in previous.dependencies) {
              final imported = next.dependencies
                  .where(
                    (entry) =>
                        entry.name == dependency.name &&
                        entry.dev == dependency.dev,
                  )
                  .firstOrNull;
              if (dependency.manual && imported == null) {
                next.dependencies.add(dependency);
              } else if (imported == null ||
                  imported.constraint != dependency.constraint ||
                  imported.source != dependency.source) {
                replaced.add('${previous.name} · ${dependency.name}');
              }
              if (imported != null) imported.current = dependency.current;
            }
          }
          if (replaced.isEmpty) replaced.add(draft.name);
        }
        await context.pushNamed<int>(
          'projectEditor',
          extra: (draft: draft, previous: project, replaced: replaced),
        );
      });

  Future<void> _remove() => _run(() async {
    final confirmed = await confirmProjectAction(
      context,
      context.loc.projectRemove,
    );
    if (!mounted || !confirmed || widget.id == null) return;
    await _repository.remove(widget.id!);
    if (mounted) context.goNamed('projects');
  });

  Future<void> _run(Future<void> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) _message(context, context.loc.projectStorageFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => StreamBuilder(
    stream: _projects,
    builder: (context, snapshot) {
      final project = snapshot.data
          ?.where((entry) => entry.row.id == widget.id)
          .firstOrNull;
      final loc = context.loc;
      return Scaffold(
        appBar: AppBar(
          title: Text(project?.draft.name ?? loc.projects),
          actions: [
            if (project != null) ...[
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: loc.projectRefresh,
                onPressed: _busy ? null : _refresh,
              ),
              PopupMenuButton<_ProjectAction>(
                enabled: !_busy,
                onSelected: (action) => switch (action) {
                  _ProjectAction.edit => _edit(project),
                  _ProjectAction.reimport => _edit(project, reimport: true),
                  _ProjectAction.remove => _remove(),
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _ProjectAction.edit,
                    child: Text(loc.projectEdit),
                  ),
                  PopupMenuItem(
                    value: _ProjectAction.reimport,
                    child: Text(loc.projectReimport),
                  ),
                  PopupMenuItem(
                    value: _ProjectAction.remove,
                    child: Text(loc.projectRemove),
                  ),
                ],
              ),
            ],
          ],
        ),
        body: AppLayout(
          child: project == null
              ? (snapshot.connectionState == ConnectionState.waiting
                    ? const Loading()
                    : Center(
                        child: Text(
                          snapshot.hasError
                              ? loc.projectStorageFailed
                              : loc.routeNotFound,
                        ),
                      ))
              : Column(
                  children: [
                    if (_busy) const LinearProgressIndicator(),
                    Expanded(
                      child: StreamBuilder(
                        stream: _packages,
                        builder: (context, packages) => StreamBuilder(
                          stream: _feeds,
                          builder: (context, feeds) => ListView(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            children: [
                              if (packages.hasError || feeds.hasError)
                                Text(loc.projectStorageFailed),
                              for (final member in project.draft.members)
                                _MemberSection(
                                  member: member,
                                  packages: {
                                    for (final entry
                                        in packages.data ?? <ProjectPackage>[])
                                      entry.name: entry,
                                  },
                                  feeds: {
                                    for (final feed
                                        in feeds.data ?? <ProjectSdkFeed>[])
                                      feed.name: feed,
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      );
    },
  );
}

enum _ProjectAction { edit, reimport, remove }

class _MemberSection extends StatelessWidget {
  const _MemberSection({
    required this.member,
    required this.packages,
    required this.feeds,
  });

  final ProjectMember member;
  final Map<String, ProjectPackage> packages;
  final Map<String, ProjectSdkFeed> feeds;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final flutter = feeds[ProjectSdkService.flutter];
    final dart = member.isFlutter ? flutter : feeds[ProjectSdkService.dart];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (member.name.isNotEmpty)
          Text(
            [
              member.name,
              if (member.version.isNotEmpty) member.version,
            ].join(' · '),
            style: context.textTheme.titleLarge,
          ),
        if (member.isFlutter)
          _sdkRow(
            context,
            'Flutter',
            member.flutterVersion,
            member.flutterRequirement,
            flutter?.version,
            stale: flutter?.stale ?? false,
            lowerBoundOnly: true,
          ),
        _sdkRow(
          context,
          'Dart',
          member.dartVersion,
          member.dartRequirement,
          member.isFlutter ? dart?.bundledDart : dart?.version,
          stale: dart?.stale ?? false,
        ),
        for (final dev in [false, true])
          if (member.dependencies.any((entry) => entry.dev == dev)) ...[
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                dev ? loc.projectDevDependencies : loc.projectDependencies,
                style: context.textTheme.titleMedium,
              ),
            ),
            for (final entry in member.dependencies.where(
              (entry) => entry.dev == dev,
            ))
              _dependencyRow(context, entry, packages[entry.name]),
          ],
        const Divider(),
      ],
    );
  }

  Widget _sdkRow(
    BuildContext context,
    String sdk,
    String current,
    String requirement,
    String? latest, {
    required bool stale,
    bool lowerBoundOnly = false,
  }) {
    final loc = context.loc;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(sdk),
      subtitle: Text(
        [
          if (requirement.isNotEmpty) '${loc.projectConstraint} · $requirement',
          if (current.isEmpty)
            loc.projectUnknown
          else
            '${loc.projectCurrent} · $current',
          if (latest == null)
            loc.projectUnavailable
          else
            '${loc.projectLatest} · $latest',
          if (latest != null && requirement.isNotEmpty)
            _requirementMatches(
                  requirement,
                  latest,
                  lowerBoundOnly: lowerBoundOnly,
                )
                ? loc.projectFits
                : loc.projectOutside,
          if (latest != null &&
              current.isNotEmpty &&
              isNewerPubVersion(latest, current))
            loc.projectNewer,
          if (stale) loc.projectStale,
        ].join('\n'),
      ),
    );
  }

  Widget _dependencyRow(
    BuildContext context,
    ProjectDependency entry,
    ProjectPackage? release,
  ) {
    final loc = context.loc;
    final pub = entry.source == DependencySource.pub;
    final latest = release?.latest;
    final date = release?.publishedAt;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final lines = [
      if (entry.constraint.isNotEmpty)
        '${loc.projectConstraint} · ${entry.constraint}',
      if (entry.current.isNotEmpty) '${loc.projectCurrent} · ${entry.current}',
      if (!pub)
        switch (entry.source) {
          DependencySource.git => 'Git',
          DependencySource.sdk => 'SDK',
          DependencySource.path => loc.projectSourcePath,
          DependencySource.hosted => loc.projectSourceHosted,
          DependencySource.workspace => loc.projectSourceWorkspace,
          DependencySource.overridden => loc.projectSourceOverride,
          DependencySource.pub => '',
        }
      else ...[
        if (release == null || !release.checked)
          release?.unavailable == true
              ? loc.projectUnavailable
              : loc.projectWaiting,
        if (latest != null) '${loc.projectLatest} · $latest',
        if (latest != null && entry.constraint.isNotEmpty)
          _requirementMatches(entry.constraint, latest)
              ? loc.projectFits
              : loc.projectOutside,
        if (latest != null &&
            entry.current.isNotEmpty &&
            isNewerPubVersion(latest, entry.current))
          loc.projectNewer,
        if (release?.discontinued == true) loc.projectDiscontinued,
        if (date != null)
          '${loc.projectReleaseDate} · ${DateFormat.yMMMd(locale).format(date.toLocal())}',
        if (release?.checked == true && release?.unavailable == true)
          loc.projectStale,
      ],
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(entry.name),
      subtitle: lines.isEmpty ? null : Text(lines.join('\n')),
      trailing: pub ? const Icon(Icons.chevron_right) : null,
      onTap: pub
          ? () => context.pushNamed(
              'package',
              pathParameters: {'packageName': entry.name},
            )
          : null,
    );
  }
}

bool _requirementMatches(
  String requirement,
  String value, {
  bool lowerBoundOnly = false,
}) {
  final constraint = VersionConstraint.parse(requirement);
  final version = Version.parse(value);
  if (lowerBoundOnly && constraint is VersionRange) {
    return VersionRange(
      min: constraint.min,
      includeMin: constraint.includeMin,
    ).allows(version);
  }
  return constraint.allows(version);
}

Future<ProjectDraft?> _readPubspecs(BuildContext context) async {
  final logger = context.read<AppLogger?>();
  logger?.record(LogEvent.projectImport, LogOutcome.started);
  try {
    final draft = await pickPubspecs(context.loc.projectPubspec);
    logger?.record(
      LogEvent.projectImport,
      draft == null ? LogOutcome.cancelled : LogOutcome.succeeded,
    );
    return draft;
  } on PubspecImportException catch (error) {
    logger?.record(
      LogEvent.projectImport,
      LogOutcome.failed,
      failure: LogFailure.invalidInput,
    );
    if (context.mounted) {
      _message(
        context,
        '${context.loc.projectImportFailed}\n${error.fileName}',
      );
    }
  } catch (_) {
    logger?.record(
      LogEvent.projectImport,
      LogOutcome.failed,
      failure: LogFailure.unavailable,
    );
    if (context.mounted) _message(context, context.loc.projectImportFailed);
  }
  return null;
}

void _message(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
