import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/data/pubspec_import.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_editor.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_member_section.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_overview_card.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/search_app_bar.dart';
import 'package:trelza_peekpub/shared/widgets/toolbar_search_field.dart';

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
  late final _repository = context.read<ProjectsRepository?>();
  late final _projects = _repository?.watchProjects();
  late final _packages = _repository?.watchPackages();
  final _search = TextEditingController();
  final _scroll = ScrollController();
  bool _opening = false;

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() => _opening = true);
    try {
      final mode = await showModalBottomSheet<_Creation>(
        context: context,
        backgroundColor: context.colorScheme.secondary,
        showDragHandle: true,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => const _ProjectCreationSheet(),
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
    final colors = context.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    return Scaffold(
      appBar: SearchAppBar(
        context: context,
        search: ToolbarSearchField.local(
          hint: loc.projectSearch,
          controller: _search,
          onChanged: (_) {
            if (_scroll.hasClients) _scroll.jumpTo(0);
            setState(() {});
          },
        ),
      ),
      floatingActionButton: _projects == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: dark
                  ? colors.primary
                  : Color.alphaBlend(
                      colors.primary.withValues(alpha: .22),
                      colors.secondary,
                    ),
              foregroundColor: dark ? colors.onSurface : colors.tertiary,
              onPressed: _opening ? null : _create,
              icon: const Icon(Icons.add),
              label: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.sizeOf(context).width * .65,
                ),
                child: Text(loc.projectAdd),
              ),
            ),
      body: AppLayout(
        child: _projects == null
            ? Center(
                child: Text(
                  loc.projectEmpty,
                  style: context.textTheme.bodySmall,
                ),
              )
            : StreamBuilder(
                stream: _projects,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        loc.projectStorageFailed,
                        style: context.textTheme.bodySmall,
                      ),
                    );
                  }
                  final projects = snapshot.data;
                  if (projects == null) return const Loading();
                  return StreamBuilder(
                    stream: _packages,
                    builder: (context, packages) => _buildProjects(projects, {
                      for (final release in packages.data ?? <ProjectPackage>[])
                        release.name: release,
                    }),
                  );
                },
              ),
      ),
    );
  }

  Widget _buildProjects(
    List<SavedProject> projects,
    Map<String, ProjectPackage> releases,
  ) {
    final loc = context.loc;
    final query = _search.text.trim().toLowerCase();
    final visible = projects.where((project) {
      final draft = project.draft;
      return draft.name.toLowerCase().contains(query) ||
          draft.members.any(
            (member) => member.name.toLowerCase().contains(query),
          );
    }).toList();
    return CustomScrollView(
      controller: _scroll,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      slivers: [
        if (visible.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
                child: Text(
                  projects.isEmpty ? loc.projectEmpty : loc.projectNoMatches,
                  textAlign: TextAlign.center,
                  style: context.textTheme.bodySmall,
                ),
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.only(top: AppStyles.itemGap, bottom: 88),
            sliver: SliverList.builder(
              itemCount: visible.length,
              itemBuilder: (context, index) {
                final project = visible[index];
                return Padding(
                  key: ValueKey(project.row.id),
                  padding: const EdgeInsets.only(bottom: AppStyles.itemGap),
                  child: ProjectOverviewCard(
                    draft: project.draft,
                    releases: releases,
                    onOpen: () => context.pushNamed(
                      'project',
                      pathParameters: {'id': '${project.row.id}'},
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _ProjectCreationSheet extends StatelessWidget {
  const _ProjectCreationSheet();

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final colors = context.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final accent = dark ? colors.onPrimary : colors.tertiary;
    final muted = dark ? colors.onSecondary : colors.onTertiary;
    final foreground = context.textTheme.bodySmall?.color;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppStyles.rowGap,
          children: [
            Text(
              loc.projectCreationTitle,
              style: context.textTheme.headlineSmall?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
            Material(
              color: Color.alphaBlend(
                colors.primary.withValues(alpha: .08),
                colors.secondary,
              ),
              borderRadius: BorderRadius.circular(AppStyles.cardRadius),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (mode, icon, title, description) in [
                    (
                      _Creation.pubspec,
                      Icons.upload_file,
                      loc.projectPubspec,
                      loc.projectPubspecDescription,
                    ),
                    (
                      _Creation.manual,
                      Icons.edit_outlined,
                      loc.projectManual,
                      loc.projectManualDescription,
                    ),
                  ]) ...[
                    if (mode == _Creation.manual)
                      Divider(height: 1, color: accent.withValues(alpha: .24)),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppStyles.feedbackInset,
                        vertical: AppStyles.smallGap,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: colors.primary.withValues(alpha: .20),
                        foregroundColor: accent,
                        child: Icon(icon),
                      ),
                      title: Text(title, style: context.textTheme.titleMedium),
                      subtitle: Text(
                        description,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                      trailing: Icon(Icons.chevron_right, color: accent),
                      onTap: () => Navigator.pop(context, mode),
                    ),
                  ],
                ],
              ),
            ),
          ],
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
            if (next.dartVersion != previous.dartVersion ||
                next.flutterVersion != previous.flutterVersion ||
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
                  imported.version != dependency.version ||
                  imported.source != dependency.source) {
                replaced.add('${previous.name} · ${dependency.name}');
              }
            }
          }
          if (replaced.isEmpty) replaced.add(draft.name);
        }
        await context.pushNamed<int>(
          'editProject',
          pathParameters: {'id': '${project.row.id}'},
          extra: (draft: draft, previous: project, replaced: replaced),
        );
      });

  Future<void> _remove() => _run(() async {
    final confirmed = await confirmProjectAction(
      context,
      context.loc.projectRemove,
      message: context.loc.projectRemoveMessage,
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
      final colors = context.colorScheme;
      final foreground = context.textTheme.bodySmall?.color;
      final memberVersion = project?.draft.members.singleOrNull?.version;
      return Scaffold(
        appBar: AppBar(
          backgroundColor: colors.secondary,
          centerTitle: false,
          titleSpacing: AppStyles.smallGap,
          toolbarHeight: AppStyles.searchToolbarHeight,
          scrolledUnderElevation: 0,
          title: LayoutBuilder(
            builder: (context, constraints) => Row(
              spacing: AppStyles.smallGap,
              children: [
                Flexible(
                  child: Text(
                    project?.draft.name ?? loc.projects,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: context.textTheme.titleMedium,
                  ),
                ),
                if (memberVersion != null && memberVersion.isNotEmpty)
                  ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: constraints.maxWidth * .42,
                    ),
                    child: Tooltip(
                      message: memberVersion,
                      child: MetadataBadge(memberVersion, maxLines: 1),
                    ),
                  ),
              ],
            ),
          ),
          actions: [
            if (project != null) ...[
              IconButton(
                icon: const Icon(Icons.refresh),
                tooltip: loc.projectRefresh,
                onPressed: _busy ? null : _refresh,
              ),
              PopupMenuButton<_ProjectAction>(
                color: colors.secondary,
                enabled: !_busy,
                onSelected: (action) => switch (action) {
                  _ProjectAction.edit => _edit(project),
                  _ProjectAction.reimport => _edit(project, reimport: true),
                  _ProjectAction.remove => _remove(),
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: _ProjectAction.edit,
                    textStyle: context.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                    ),
                    child: Text(loc.projectEdit),
                  ),
                  PopupMenuItem(
                    value: _ProjectAction.reimport,
                    textStyle: context.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                    ),
                    child: Text(loc.projectReimport),
                  ),
                  PopupMenuItem(
                    value: _ProjectAction.remove,
                    textStyle: context.textTheme.bodyMedium?.copyWith(
                      color: foreground,
                    ),
                    child: Text(loc.projectRemove),
                  ),
                ],
              ),
            ],
          ],
        ),
        body: AppLayout(
          child: DeferredRouteBody(
            builder: (context) => project == null
                ? (snapshot.connectionState == ConnectionState.waiting
                      ? const Loading()
                      : Center(
                          child: Text(
                            snapshot.hasError
                                ? loc.projectStorageFailed
                                : loc.routeNotFound,
                            style: context.textTheme.bodySmall,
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
                                  Text(
                                    loc.projectStorageFailed,
                                    style: context.textTheme.bodySmall,
                                  ),
                                for (final member in project.draft.members)
                                  ProjectMemberSection(
                                    member: member,
                                    onPackageSelected: (name) =>
                                        context.pushNamed(
                                          'projectPackage',
                                          pathParameters: {
                                            'id': '${project.row.id}',
                                            'packageName': name,
                                          },
                                        ),
                                    showMemberName:
                                        member.name.isNotEmpty &&
                                        (project.draft.members.length > 1 ||
                                            member.name != project.draft.name),
                                    showMemberVersion:
                                        project.draft.members.length > 1,
                                    onMarkUpdated: _busy
                                        ? null
                                        : (dependency, latest) => _run(
                                            () =>
                                                _repository.markPackageUpdated(
                                                  project.row,
                                                  memberName: member.name,
                                                  packageName: dependency.name,
                                                  dev: dependency.dev,
                                                  latest: latest,
                                                ),
                                          ),
                                    packages: {
                                      for (final entry
                                          in packages.data ??
                                              <ProjectPackage>[])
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
        ),
      );
    },
  );
}

enum _ProjectAction { edit, reimport, remove }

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
