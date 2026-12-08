import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/favorites/domain/saved_package.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';

class AddToProjectsButton extends StatelessWidget {
  const AddToProjectsButton({super.key, required this.package});

  final String package;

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
        final create = await showModalBottomSheet<bool>(
          isScrollControlled: true,
          context: context,
          builder: (context) =>
              _ProjectChecklist(package: package, repository: repository),
        );
        if (!context.mounted || create != true) return;
        final id = await context.pushNamed<int>(
          'projectEditor',
          extra: (
            draft: ProjectDraft(
              members: [
                ProjectMember(
                  dependencies: [
                    ProjectDependency(name: package, manual: true),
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
  const _ProjectChecklist({required this.package, required this.repository});

  final String package;
  final ProjectsRepository repository;

  @override
  State<_ProjectChecklist> createState() => _ProjectChecklistState();
}

class _ProjectChecklistState extends State<_ProjectChecklist> {
  late Future<List<SavedProject>> _projects = widget.repository.loadProjects();
  final _selected = <int>{};
  final _members = <int, String>{};
  bool _saving = false;

  Future<void> _add(List<SavedProject> projects) async {
    setState(() => _saving = true);
    try {
      await widget.repository.addToProjects(widget.package, [
        for (final project in projects)
          if (_selected.contains(project.row.id))
            (id: project.row.id, member: _member(project).name),
      ]);
      if (mounted) Navigator.pop(context, false);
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
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .75,
        ),
        child: FutureBuilder(
          future: _projects,
          builder: (context, snapshot) {
            final projects = snapshot.data;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    loc.projectAddTo,
                    style: context.textTheme.titleLarge,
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
                    child: CircularProgressIndicator(),
                  )
                else if (projects.isEmpty)
                  TextButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(loc.projectNew),
                  )
                else ...[
                  Flexible(
                    child: ListView(
                      shrinkWrap: true,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        for (final project in projects) _projectRow(project),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: FilledButton(
                      onPressed: _selected.isEmpty || _saving
                          ? null
                          : () => _add(projects),
                      child: Text(loc.projectAddTo),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _projectRow(SavedProject project) {
    final id = project.row.id;
    final member = _member(project);
    final alreadyAdded = _hasPackage(member);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CheckboxListTile(
          title: Text(project.draft.name),
          value: alreadyAdded || _selected.contains(id),
          subtitle: alreadyAdded ? Text(context.loc.projectAlreadyAdded) : null,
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
