import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class AddToProjectsButton extends StatelessWidget {
  const AddToProjectsButton({super.key, required this.package, this.version});

  final String package;
  final String? version;

  @override
  Widget build(BuildContext context) {
    final repository = context.read<ProjectsRepository?>();
    if (repository == null || !SavedPackage.isValidName(package)) {
      return const SizedBox.shrink();
    }
    return IconButton(
      icon: const Icon(Icons.create_new_folder_outlined),
      tooltip: context.loc.projectAddTo,
      onPressed: () async {
        final result =
            await showModalBottomSheet<({bool create, bool useLatest})>(
              context: context,
              backgroundColor: context.colorScheme.secondary,
              showDragHandle: true,
              isScrollControlled: true,
              useSafeArea: true,
              builder: (context) => _ProjectChecklist(
                package: package,
                version: version,
                repository: repository,
              ),
            );
        if (!context.mounted || result == null || !result.create) return;
        final initialVersion = result.useLatest ? (version ?? '') : '';
        final id = await context.pushNamed<int>(
          'projectEditor',
          extra: (
            draft: ProjectDraft(
              members: [
                ProjectMember(
                  dependencies: [
                    ProjectDependency(
                      name: package,
                      version: initialVersion,
                      manual: true,
                    ),
                  ],
                ),
              ],
            ),
            previous: null as SavedProject?,
            replaced: <String>[],
          ),
        );
        if (!context.mounted || id == null) return;
        context.pushNamed('project', pathParameters: {'id': '$id'});
      },
    );
  }
}

class _ProjectChecklist extends StatefulWidget {
  const _ProjectChecklist({
    required this.package,
    required this.version,
    required this.repository,
  });

  final String package;
  final String? version;
  final ProjectsRepository repository;

  @override
  State<_ProjectChecklist> createState() => _ProjectChecklistState();
}

class _ProjectChecklistState extends State<_ProjectChecklist> {
  late Future<List<SavedProject>> _projects = widget.repository.loadProjects();
  final _selected = <int>{};
  final _members = <int, String>{};
  bool _useLatest = false;
  bool _saving = false;

  Future<void> _add(List<SavedProject> projects) async {
    setState(() => _saving = true);
    try {
      await widget.repository.addToProjects(widget.package, [
        for (final project in projects)
          if (_selected.contains(project.row.id))
            (id: project.row.id, member: _member(project).name),
      ], version: _useLatest ? (widget.version ?? '') : '');
      if (mounted) {
        Navigator.pop(context, (create: false, useLatest: _useLatest));
      }
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _projects = widget.repository.loadProjects();
        _selected.clear();
        _members.clear();
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.loc.projectStorageFailed)));
    }
  }

  ProjectMember _member(SavedProject project) {
    final chosen = _members[project.row.id];
    return project.draft.members
            .where((member) => member.name == chosen)
            .firstOrNull ??
        project.draft.members.first;
  }

  bool _hasPackage(ProjectMember member) =>
      member.dependencies.any((entry) => entry.name == widget.package);

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final colors = context.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final accent = dark ? colors.onPrimary : colors.tertiary;
    final muted = dark ? colors.onSecondary : colors.onTertiary;
    final foreground = context.textTheme.bodySmall?.color;
    final latest = widget.version;
    final cardColor = Color.alphaBlend(
      colors.primary.withValues(alpha: .08),
      colors.secondary,
    );
    final actionStyle = FilledButton.styleFrom(
      backgroundColor: dark
          ? colors.primary
          : Color.alphaBlend(
              colors.primary.withValues(alpha: .35),
              colors.secondary,
            ),
      foregroundColor: dark ? colors.onSurface : colors.tertiary,
      shape: const StadiumBorder(),
      minimumSize: const Size.fromHeight(AppStyles.buttonMinHeight),
    );

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .75,
        ),
        child: FutureBuilder(
          future: _projects,
          builder: (context, snapshot) {
            final projects = snapshot.data;
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppStyles.rowGap,
                children: [
                  Text(
                    loc.projectAddTo,
                    style: context.textTheme.headlineSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (snapshot.hasError)
                    TextButton(
                      onPressed: () => setState(
                        () => _projects = widget.repository.loadProjects(),
                      ),
                      child: Text(loc.retry),
                    )
                  else if (projects == null)
                    const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (projects.isEmpty) ...[
                    if (latest != null && latest.isNotEmpty)
                      _latestVersionCard(
                        cardColor: cardColor,
                        accent: accent,
                        muted: muted,
                        latest: latest,
                      ),
                    FilledButton(
                      style: actionStyle,
                      onPressed: () => Navigator.pop(context, (
                        create: true,
                        useLatest: _useLatest,
                      )),
                      child: Text(loc.projectNew),
                    ),
                  ] else ...[
                    Flexible(
                      child: Material(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(
                          AppStyles.cardRadius,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: projects.length,
                          separatorBuilder: (_, _) => Divider(
                            height: 1,
                            color: accent.withValues(alpha: .24),
                          ),
                          itemBuilder: (context, index) => _projectRow(
                            projects[index],
                            accent: accent,
                            muted: muted,
                          ),
                        ),
                      ),
                    ),
                    if (latest != null && latest.isNotEmpty)
                      _latestVersionCard(
                        cardColor: cardColor,
                        accent: accent,
                        muted: muted,
                        latest: latest,
                      ),
                    FilledButton(
                      style: actionStyle,
                      onPressed: _selected.isEmpty || _saving
                          ? null
                          : () => _add(projects),
                      child: Text(loc.projectAddTo),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _latestVersionCard({
    required Color cardColor,
    required Color accent,
    required Color muted,
    required String latest,
  }) => Material(
    color: cardColor,
    borderRadius: BorderRadius.circular(AppStyles.cardRadius),
    clipBehavior: Clip.antiAlias,
    child: CheckboxListTile(
      value: _useLatest,
      onChanged: _saving
          ? null
          : (value) => setState(() => _useLatest = value ?? false),
      title: Text(
        context.loc.projectUseLatestVersion,
        style: context.textTheme.titleMedium,
      ),
      subtitle: Text(
        'v$latest',
        style: context.textTheme.bodySmall?.copyWith(color: muted),
      ),
      side: BorderSide(color: accent, width: 2),
      activeColor: accent,
      checkColor: context.colorScheme.secondary,
    ),
  );

  Widget _projectRow(
    SavedProject project, {
    required Color accent,
    required Color muted,
  }) {
    final id = project.row.id;
    final member = _member(project);
    final alreadyAdded = _hasPackage(member);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          title: Text(project.draft.name, style: context.textTheme.titleMedium),
          value: alreadyAdded || _selected.contains(id),
          subtitle: alreadyAdded
              ? Text(
                  context.loc.projectAlreadyAdded,
                  style: context.textTheme.bodySmall?.copyWith(color: muted),
                )
              : null,
          side: BorderSide(color: accent, width: 2),
          activeColor: accent,
          checkColor: context.colorScheme.secondary,
          onChanged: _saving || alreadyAdded
              ? null
              : (selected) => setState(() {
                  if (selected == true) {
                    _selected.add(id);
                  } else {
                    _selected.remove(id);
                  }
                }),
        ),
        if (project.draft.members.length > 1)
          Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 16,
              end: 16,
              bottom: 8,
            ),
            child: DropdownButton<String>(
              isExpanded: true,
              value: member.name,
              items: [
                for (final option in project.draft.members)
                  DropdownMenuItem(
                    value: option.name,
                    child: Text(
                      option.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: _saving
                  ? null
                  : (value) => setState(() {
                      if (value == null) return;
                      _members[id] = value;
                      if (_hasPackage(_member(project))) _selected.remove(id);
                    }),
            ),
          ),
      ],
    );
  }
}
