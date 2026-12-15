import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/data/pubspec_import.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_controls.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_editor.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_icon.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_member_section.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_overview_card.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';
import 'package:trelza_peekpub/shared/widgets/app_pull_to_refresh.dart';
import 'package:trelza_peekpub/shared/widgets/app_bottom_sheet.dart';
import 'package:trelza_peekpub/shared/widgets/detail_app_bar.dart';
import 'package:trelza_peekpub/shared/widgets/empty_state_message.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/outlined_card.dart';
import 'package:trelza_peekpub/shared/widgets/search_app_bar.dart';
import 'package:trelza_peekpub/shared/widgets/search_results_header.dart';
import 'package:trelza_peekpub/shared/widgets/toolbar_search_field.dart';

typedef RefreshProjectMetadata = Future<FavoriteCheckOutcome> Function({
  required bool force,
});

Future<void> _refreshProjects(
  BuildContext context, {
  required bool force,
}) async {
  FavoriteCheckOutcome outcome;
  try {
    outcome = await context.read<RefreshProjectMetadata>()(force: force);
  } catch (_) {
    outcome = FavoriteCheckOutcome.failed;
  }
  if (!context.mounted || !force) return;
  final loc = context.loc;
  context.showMessage(switch (outcome) {
    FavoriteCheckOutcome.complete => null,
    FavoriteCheckOutcome.partial => loc.favoriteCheckPartial,
    FavoriteCheckOutcome.busy => loc.favoriteCheckBusy,
    FavoriteCheckOutcome.failed => loc.favoriteCheckFailed,
  });
}

enum _Creation { pubspec, manual }

typedef _CreationChoice = ({_Creation source, bool isMonorepo});

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({
    super.key,
    required this.onSelectWhileEditing,
    this.searching = false,
  });

  final bool searching;

  final ValueChanged<int> onSelectWhileEditing;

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

  bool get _editing =>
      _opening ||
      const {
        'editProject',
        'editProjectSearch',
        'editSearchProject',
        'editSearchProjectSearch',
      }.contains(GoRouterState.of(context).topRoute?.name);

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() => _opening = true);
    try {
      final mode = await showAppBottomSheet<_CreationChoice>(
        context: context,
        builder: (_) => const _ProjectCreationSheet(),
      );
      if (!mounted || mode == null) return;
      final draft = mode.source == _Creation.manual
          ? ProjectDraft(isMonorepo: mode.isMonorepo)
          : await _readPubspecs(context, isMonorepo: mode.isMonorepo);
      if (!mounted || draft == null) return;
      final input = (
        draft: draft,
        previous: null as SavedProject?,
        replaced: <String>[],
      );
      final id = await context.pushNamed<int>('newProject', extra: input);
      if (mounted && id != null) {
        context.goNamed('project', pathParameters: {'id': '$id'});
      }
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    return Scaffold(
      appBar: SearchAppBar(
        context: context,
        search: IgnorePointer(
          ignoring: _editing,
          child: ExcludeFocus(
            excluding: _editing,
            child: !widget.searching
                ? ToolbarSearchField.launcher(
                    hint: loc.projectSearch,
                    onPressed: () => context.goNamed('projectSearch'),
                  )
                : ToolbarSearchField.route(
                    hint: loc.projectSearch,
                    controller: _search,
                    onChanged: (_) {
                      if (!_editing) ListSelection.clear(context);
                      if (_scroll.hasClients) _scroll.jumpTo(0);
                      setState(() {});
                    },
                  ),
          ),
        ),
      ),
      floatingActionButton: widget.searching || _projects == null
          ? null
          : FloatingActionButton.extended(
              onPressed: _editing ? null : _create,
              icon: const Icon(Symbols.add_rounded),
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
                    builder: (context, packages) {
                      if (packages.connectionState == ConnectionState.waiting) {
                        return const Loading();
                      }
                      return _buildProjects(projects, {
                        for (final release
                            in packages.data ?? <ProjectPackage>[])
                          release.name: release,
                      });
                    },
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
    if (widget.searching && query.characters.length < 2) {
      return const SizedBox.shrink();
    }
    final visible = projects.where((project) {
      final draft = project.draft;
      return draft.name.toLowerCase().contains(query) ||
          draft.description.toLowerCase().contains(query) ||
          draft.members.any(
            (member) => member.name.toLowerCase().contains(query),
          );
    }).toList();
    return AppPullToRefresh(
      onRefresh: () => _refreshProjects(context, force: true),
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: _scroll,
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          if (widget.searching && visible.isNotEmpty)
            const SliverToBoxAdapter(child: SearchResultsHeader()),
          if (visible.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyStateMessage(
                message: projects.isEmpty
                    ? loc.projectEmpty
                    : loc.projectNoMatches,
                style: context.textTheme.bodySmall,
                padding: const EdgeInsets.fromLTRB(
                  16,
                  16,
                  16,
                  AppStyles.fabClearance,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.only(
                top: AppStyles.itemGap,
                bottom: AppStyles.fabClearance,
              ),
              sliver: SliverList.builder(
                itemCount: visible.length,
                itemBuilder: (context, index) {
                  final project = visible[index];
                  return SelectableRow(
                    key: ValueKey(project.row.id),
                    value: '${project.row.id}',
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: AppStyles.itemGap),
                      child: ProjectOverviewCard(
                        draft: project.draft,
                        releases: releases,
                        onOpen: _editing
                            ? () => widget.onSelectWhileEditing(project.row.id)
                            : () {
                                FocusScope.of(context).unfocus();
                                context.goNamed(
                                  widget.searching
                                      ? 'searchProject'
                                      : 'project',
                                  pathParameters: {'id': '${project.row.id}'},
                                );
                              },
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _ProjectCreationSheet extends StatefulWidget {
  const _ProjectCreationSheet();

  @override
  State<_ProjectCreationSheet> createState() => _ProjectCreationSheetState();
}

class _ProjectCreationSheetState extends State<_ProjectCreationSheet> {
  bool _monorepo = false;

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final colors = context.colorScheme;
    final accent = context.accentColor;
    final muted = context.mutedTextColor;
    return SafeArea(
      child: SingleChildScrollView(
        padding: AppStyles.sheetPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppStyles.rowGap,
          children: [
            Text(loc.projectCreationTitle, style: context.projectSheetTitle),
            Wrap(
              spacing: AppStyles.smallGap,
              children: [
                for (final value in [false, true])
                  ChoiceChip(
                    label: Text(
                      value ? loc.projectMonorepo : loc.projectNormal,
                    ),
                    selected: _monorepo == value,
                    onSelected: (_) => setState(() => _monorepo = value),
                  ),
              ],
            ),
            Text(
              _monorepo ? loc.projectMonoHint : loc.projectNormalHint,
              style: context.textTheme.bodyMedium,
            ),
            Material(
              color: context.projectOptionColor,
              borderRadius: BorderRadius.circular(AppStyles.cardRadius),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final (mode, icon, title, description) in [
                    (
                      _Creation.pubspec,
                      Symbols.upload_file_rounded,
                      loc.projectPubspec,
                      _monorepo
                          ? loc.projectMonoImport
                          : loc.projectPubspecDescription,
                    ),
                    (
                      _Creation.manual,
                      Symbols.edit_rounded,
                      loc.projectManual,
                      loc.projectManualDescription,
                    ),
                  ]) ...[
                    if (mode == _Creation.manual) const Divider(height: 1),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: AppStyles.feedbackInset,
                        vertical: AppStyles.smallGap,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: colors.primaryContainer,
                        foregroundColor: colors.onPrimaryContainer,
                        child: Icon(icon),
                      ),
                      title: Text(title, style: context.textTheme.titleMedium),
                      subtitle: Text(
                        description,
                        style: context.textTheme.bodySmall?.copyWith(
                          color: muted,
                        ),
                      ),
                      trailing: Icon(
                        Symbols.chevron_right_rounded,
                        color: accent,
                      ),
                      onTap: () => Navigator.pop(context, (
                        source: mode,
                        isMonorepo: _monorepo,
                      )),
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
  const ProjectPage({super.key, required this.id, this.searching = false});

  final bool searching;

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
  bool _pullRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        unawaited(_run(() => _refreshProjects(context, force: false)));
      }
    });
  }

  Future<void> _pullToRefresh() async {
    if (_busy || _pullRefreshing) return;
    setState(() => _pullRefreshing = true);
    try {
      await _refreshProjects(context, force: true);
    } finally {
      if (mounted) setState(() => _pullRefreshing = false);
    }
  }

  Future<void> _edit(SavedProject project, {bool reimport = false}) =>
      _run(() async {
        final imported = reimport
            ? await _readPubspecs(
                context,
                isMonorepo: project.draft.isMonorepo,
                previous: project.draft,
              )
            : null;
        if (!mounted || (reimport && imported == null)) return;
        final (draft: draft, replaced: replaced) = imported == null
            ? (draft: project.draft, replaced: <String>[])
            : project.draft.mergeReimport(imported);
        final selectedId = await context.pushNamed<int>(
          widget.searching ? 'editSearchProject' : 'editProject',
          pathParameters: {'id': '${project.row.id}'},
          extra: (draft: draft, previous: project, replaced: replaced),
        );
        if (mounted && selectedId != null && selectedId != widget.id) {
          context.goNamed(
            widget.searching ? 'searchProject' : 'project',
            pathParameters: {'id': '$selectedId'},
          );
        }
      });

  Future<void> _remove() => _run(() async {
    final confirmed = await confirmProjectAction(
      context,
      context.loc.projectRemove,
      message: context.loc.projectRemoveMessage,
    );
    if (!mounted || !confirmed || widget.id == null) return;
    await _repository.remove(widget.id!);
    if (mounted) {
      context.goNamed(widget.searching ? 'projectSearch' : 'projects');
    }
  });

  Future<void> _run(Future<void> Function() action) async {
    if (_busy || _pullRefreshing) return;
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) context.showMessage(context.loc.projectStorageFailed);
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

      final foreground = context.textTheme.bodySmall?.color;
      final memberVersion = project == null || project.draft.isMonorepo
          ? null
          : project.draft.members.single.version;
      return Scaffold(
        appBar: DetailAppBar(
          toolbarHeight: AppStyles.searchToolbarHeight,
          title: Text(loc.projectPageTitle),
          actions: [
            if (project != null)
              PopupMenuButton<_ProjectAction>(
                enabled: !_busy && !_pullRefreshing,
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
                : StreamBuilder(
                    stream: _packages,
                    builder: (context, packages) => StreamBuilder(
                      stream: _feeds,
                      builder: (context, feeds) {
                        if (_busy ||
                            packages.connectionState ==
                                ConnectionState.waiting ||
                            feeds.connectionState == ConnectionState.waiting) {
                          return const Loading();
                        }
                        return AppPullToRefresh(
                          onRefresh: _pullToRefresh,
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            children: [
                              if (packages.hasError || feeds.hasError)
                                Text(
                                  loc.projectStorageFailed,
                                  style: context.textTheme.bodySmall,
                                ),
                              for (
                                var i = 0;
                                i < project.draft.members.length;
                                i++
                              )
                                ProjectMemberSection(
                                  member: project.draft.members[i],
                                  headerCard: i == 0
                                      ? _ProjectInfoCard(
                                          project: project.draft,
                                          version: memberVersion,
                                        )
                                      : null,
                                  onPackageSelected: (name) => context.goNamed(
                                    widget.searching
                                        ? 'searchProjectPackage'
                                        : 'projectPackage',
                                    pathParameters: {
                                      'id': '${project.row.id}',
                                      'packageName': name,
                                    },
                                  ),
                                  showMemberName:
                                      project
                                          .draft
                                          .members[i]
                                          .name
                                          .isNotEmpty &&
                                      (project.draft.isMonorepo ||
                                          project.draft.members[i].name !=
                                              project.draft.name),
                                  showMemberVersion: project.draft.isMonorepo,
                                  onMarkUpdated: (dependency, latest) => _run(
                                    () => _repository.markPackageUpdated(
                                      project.row,
                                      memberName: project.draft.members[i].name,
                                      packageName: dependency.name,
                                      dev: dependency.dev,
                                      latest: latest,
                                    ),
                                  ),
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
                        );
                      },
                    ),
                  ),
          ),
        ),
      );
    },
  );
}

enum _ProjectAction { edit, reimport, remove }

class _ProjectInfoCard extends StatelessWidget {
  const _ProjectInfoCard({required this.project, required this.version});

  final ProjectDraft project;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final memberVersion = version ?? '';
    final hasVersion = memberVersion.isNotEmpty;
    return OutlinedCard(
      padding: AppStyles.cardPadding,
      spacing: AppStyles.rowGap,
      children: [
        Row(
          crossAxisAlignment: hasVersion
              ? CrossAxisAlignment.end
              : CrossAxisAlignment.center,
          spacing: AppStyles.languageGap,
          children: [
            ProjectIcon(project.iconPng, size: hasVersion ? 64 : 48),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppStyles.smallGap,
                children: [
                  Text(project.name, style: context.textTheme.titleLarge),
                  if (hasVersion) MetadataBadge(memberVersion),
                ],
              ),
            ),
          ],
        ),
        if (project.description.isNotEmpty) ...[
          const Divider(height: 1),
          Text(
            project.description,
            style: context.textTheme.bodySmall?.copyWith(
              color: context.mutedTextColor,
            ),
          ),
        ],
      ],
    );
  }
}

Future<ProjectDraft?> _readPubspecs(
  BuildContext context, {
  required bool isMonorepo,
  ProjectDraft? previous,
}) async {
  final result = await importPubspecs(
    context.loc.projectPubspec,
    logger: context.read<AppLogger?>(),
    isMonorepo: isMonorepo,
    previous: previous,
  );
  if (!context.mounted) return null;
  switch (result.status) {
    case PubspecImportStatus.succeeded:
      return result.draft;
    case PubspecImportStatus.cancelled:
      return null;
    case PubspecImportStatus.multipleFiles:
      context.showMessage(context.loc.projectSingleFile);
    case PubspecImportStatus.invalid:
      context.showMessage(
        '${context.loc.projectImportFailed}\n${result.fileName}',
      );
    case PubspecImportStatus.unavailable:
      context.showMessage(context.loc.projectImportFailed);
  }
  return null;
}
