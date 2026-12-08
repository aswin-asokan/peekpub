import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';

typedef ProjectEditorInput = ({
  ProjectDraft draft,
  SavedProject? previous,
  List<String> replaced,
});

class ProjectEditor extends StatefulWidget {
  const ProjectEditor({super.key, required this.input});

  final ProjectEditorInput input;

  @override
  State<ProjectEditor> createState() => _ProjectEditorState();
}

class _ProjectEditorState extends State<ProjectEditor> {
  late final _initial = jsonEncode(widget.input.draft.toJson());
  late final _draft = ProjectDraft.fromJson(
    jsonDecode(_initial) as Map<String, dynamic>,
  );
  bool _saving = false;
  bool _confirming = false;
  bool _closing = false;

  bool get _hasManifestMembers =>
      widget.input.draft.members.length > 1 ||
      widget.input.draft.members.any((member) => member.name.isNotEmpty);

  Future<void> _add(ProjectMember member) async {
    final package = await context.pushNamed<PackageInfo>(
      'projectDependencySearch',
    );
    if (!mounted || package == null) return;
    if (member.dependencies.any((entry) => entry.name == package.name)) {
      _message(context.loc.projectAlreadyAdded);
      return;
    }
    setState(() {
      member.dependencies.add(
        ProjectDependency(name: package.name, manual: true),
      );
    });
  }

  Future<void> _save() async {
    if (!_draft.isValid) {
      _message(context.loc.projectInvalid);
      return;
    }
    setState(() => _saving = true);
    try {
      final id = await context.read<ProjectsRepository>().save(
        _draft,
        previous: widget.input.previous?.row,
      );
      if (mounted) {
        _closing = true;
        context.pop(id);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      _message(context.loc.projectStorageFailed);
    }
  }

  void _message(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _back() async {
    if (_saving || _confirming || _closing) return;
    if (jsonEncode(_draft.toJson()) != _initial) {
      _confirming = true;
      final discard = await confirmProjectAction(
        context,
        context.loc.projectDiscard,
      );
      _confirming = false;
      if (!mounted || !discard) return;
    }
    _closing = true;
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    return PopScope<int>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: BackButton(onPressed: _back),
          title: Text(
            widget.input.previous == null ? loc.projectNew : loc.projectEdit,
          ),
        ),
        body: AppLayout(
          child: ListView(
            padding: const EdgeInsets.symmetric(vertical: 16),
            children: [
              _field(
                loc.projectName,
                _draft.name,
                (value) => _draft.name = value,
              ),
              if (widget.input.replaced.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    [
                      loc.projectReimportReview,
                      ...widget.input.replaced,
                    ].join('\n'),
                  ),
                ),
              for (final member in _draft.members) ...[
                if (_hasManifestMembers)
                  _field(
                    loc.projectMember,
                    member.name,
                    (value) => member.name = value,
                  ),
                if (_hasManifestMembers)
                  _field(
                    loc.projectMemberVersion,
                    member.version,
                    (value) => member.version = value,
                  ),
                _field(
                  loc.projectFlutterVersion,
                  member.flutterVersion,
                  (value) => member.flutterVersion = value,
                ),
                _field(
                  loc.projectDartVersion,
                  member.dartVersion,
                  (value) => member.dartVersion = value,
                ),
                if (_hasManifestMembers)
                  _field(
                    loc.projectFlutterRequirement,
                    member.flutterRequirement,
                    (value) => member.flutterRequirement = value,
                  ),
                if (_hasManifestMembers)
                  _field(
                    loc.projectDartRequirement,
                    member.dartRequirement,
                    (value) => member.dartRequirement = value,
                  ),
                for (final dependency in member.dependencies)
                  Card(
                    key: ObjectKey(dependency),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  dependency.name,
                                  style: context.textTheme.titleMedium,
                                ),
                              ),
                              IconButton(
                                tooltip: loc.projectRemoveDependency,
                                icon: const Icon(Icons.close),
                                onPressed: _saving
                                    ? null
                                    : () {
                                        setState(
                                          () => member.dependencies.remove(
                                            dependency,
                                          ),
                                        );
                                      },
                              ),
                            ],
                          ),
                          _field(
                            loc.projectConstraint,
                            dependency.constraint,
                            (value) => dependency.constraint = value,
                          ),
                          _field(
                            loc.projectCurrent,
                            dependency.current,
                            (value) => dependency.current = value,
                          ),
                          CheckboxListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(loc.projectDevDependencies),
                            value: dependency.dev,
                            onChanged: _saving
                                ? null
                                : (value) => setState(
                                    () => dependency.dev = value ?? false,
                                  ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.add),
                    label: Text(loc.projectAddDependency),
                    onPressed: _saving ? null : () => _add(member),
                  ),
                ),
                const Divider(),
              ],
              FilledButton(
                onPressed: _saving ? null : _save,
                child: Text(loc.projectSave),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _field(String label, String initial, ValueChanged<String> change) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          initialValue: initial,
          decoration: InputDecoration(labelText: label),
          enabled: !_saving,
          onChanged: (value) => change(value.trim()),
        ),
      );
}

Future<bool> confirmProjectAction(BuildContext context, String action) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(action),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(dialog.loc.projectCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(action),
          ),
        ],
      ),
    ) ??
    false;
