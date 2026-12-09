import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';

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
  final _latestVersions = <String, String>{};
  final _versionControllers = <ProjectDependency, TextEditingController>{};
  StreamSubscription<Object>? _packagesSubscription;
  bool _saving = false;
  bool _confirming = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _packagesSubscription = context
        .read<ProjectsRepository?>()
        ?.watchPackages()
        .listen((packages) {
          if (!mounted) return;
          var changed = false;
          for (final entry in packages) {
            final latest = entry.latest;
            if (latest != null &&
                latest.isNotEmpty &&
                _latestVersions[entry.name] != latest) {
              _latestVersions[entry.name] = latest;
              changed = true;
            }
          }
          if (changed) setState(() {});
        });
  }

  @override
  void dispose() {
    unawaited(_packagesSubscription?.cancel() ?? Future<void>.value());
    for (final controller in _versionControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  TextEditingController _versionController(ProjectDependency dependency) =>
      _versionControllers.putIfAbsent(
        dependency,
        () => TextEditingController(text: dependency.version),
      );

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
      final latest = package.latestVersion;
      if (latest.isNotEmpty) {
        _latestVersions[package.name] = latest;
      }
      member.dependencies.add(
        ProjectDependency(name: package.name, manual: true),
      );
    });
  }

  Future<void> _save() async {
    if (_saving || _closing) return;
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
      if (mounted) _close(id);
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
        message: context.loc.projectDiscardMessage,
      );
      _confirming = false;
      if (!mounted || !discard) return;
    }
    _close();
  }

  void _close([int? result]) {
    if (_closing || ModalRoute.of(context)?.isCurrent != true) return;
    _closing = true;
    Navigator.of(context).pop<int>(result);
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    final colors = context.colorScheme;
    return PopScope<int>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _closing = true;
        } else {
          _back();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: colors.secondary,
          centerTitle: false,
          titleSpacing: AppStyles.smallGap,
          toolbarHeight: AppStyles.searchToolbarHeight,
          scrolledUnderElevation: 0,
          leading: BackButton(onPressed: _back),
          title: Text(
            widget.input.previous == null ? loc.projectNew : loc.projectEdit,
            style: context.textTheme.titleMedium,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(
                end: AppStyles.feedbackInset,
              ),
              child: FilledButton(
                onPressed: _saving ? null : _save,
                style: _projectActionStyle(context),
                child: Text(loc.projectSave),
              ),
            ),
          ],
        ),
        body: AppLayout(
          child: DeferredRouteBody(
            builder: (context) => CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.only(top: AppStyles.feedbackInset),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _EditorCard(
                          children: [
                            _field(
                              loc.projectName,
                              _draft.name,
                              (value) => _draft.name = value,
                            ),
                            if (_draft.members.length == 1)
                              ..._memberFields(_draft.members.single),
                          ],
                        ),
                        if (widget.input.replaced.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(
                              top: AppStyles.sectionGap,
                            ),
                            child: Text(
                              [
                                loc.projectReimportReview,
                                ...widget.input.replaced,
                              ].join('\n'),
                              style: context.textTheme.bodySmall,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                for (final member in _draft.members) ...[
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.only(top: AppStyles.sectionGap),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_draft.members.length > 1) ...[
                            _EditorCard(children: _memberFields(member)),
                            const SizedBox(height: AppStyles.sectionGap),
                          ],
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppStyles.smallGap,
                            runSpacing: AppStyles.smallGap,
                            children: [
                              Wrap(
                                crossAxisAlignment: WrapCrossAlignment.center,
                                spacing: AppStyles.smallGap,
                                children: [
                                  Text(
                                    loc.projectDependencies,
                                    style: context.textTheme.titleMedium,
                                  ),
                                  MetadataBadge(
                                    '(${member.dependencies.length})',
                                  ),
                                ],
                              ),
                              FilledButton.tonalIcon(
                                icon: const Icon(Icons.add),
                                label: Text(loc.projectAddDependency),
                                style: _projectActionStyle(
                                  context,
                                  tonal: true,
                                ),
                                onPressed: _saving ? null : () => _add(member),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverList.builder(
                    itemCount: member.dependencies.length,
                    itemBuilder: (context, index) {
                      final dependency = member.dependencies[index];
                      return Padding(
                        key: ObjectKey(dependency),
                        padding: const EdgeInsets.only(top: AppStyles.itemGap),
                        child: _EditorCard(
                          spacing: AppStyles.languageGap,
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
                                  color: _editorAccent(context),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  style: IconButton.styleFrom(
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  icon: const Icon(Icons.close),
                                  onPressed: _saving
                                      ? null
                                      : () => setState(() {
                                          member.dependencies.remove(
                                            dependency,
                                          );
                                          _versionControllers
                                              .remove(dependency)
                                              ?.dispose();
                                        }),
                                ),
                              ],
                            ),
                            _field(
                              loc.version,
                              dependency.version,
                              (value) =>
                                  setState(() => dependency.version = value),
                              controller: _versionController(dependency),
                            ),
                            if (_latestVersions[dependency.name]
                                case final latest?)
                              _checkboxRow(
                                label:
                                    '${loc.projectUseLatestVersion} (v$latest)',
                                value: dependency.version == latest,
                                onChanged: (useLatest) => setState(() {
                                  final next = useLatest ? latest : '';
                                  dependency.version = next;
                                  _versionController(dependency).text = next;
                                }),
                              ),
                            _checkboxRow(
                              label: loc.projectDevDependency,
                              value: dependency.dev,
                              onChanged: (value) =>
                                  setState(() => dependency.dev = value),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
                const SliverToBoxAdapter(
                  child: SizedBox(height: AppStyles.feedbackInset),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _memberFields(ProjectMember member) {
    final loc = context.loc;
    return [
      _EditorFieldPair(
        labels: [loc.projectMember, loc.projectMemberVersion],
        first: _field(
          loc.projectMember,
          member.name,
          (value) => member.name = value,
        ),
        second: _field(
          loc.projectMemberVersion,
          member.version,
          (value) => member.version = value,
        ),
      ),
      _EditorFieldPair(
        labels: [loc.projectFlutterVersion, loc.projectDartVersion],
        first: _field(
          loc.projectFlutterVersion,
          member.flutterVersion,
          (value) => member.flutterVersion = value,
        ),
        second: _field(
          loc.projectDartVersion,
          member.dartVersion,
          (value) => member.dartVersion = value,
        ),
      ),
    ];
  }

  Widget _checkboxRow({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => MergeSemantics(
    child: InkWell(
      borderRadius: BorderRadius.circular(AppStyles.smallRadius),
      onTap: _saving ? null : () => onChanged(!value),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: context.textTheme.bodyMedium?.copyWith(
                color: context.textTheme.bodySmall?.color,
              ),
            ),
          ),
          Checkbox(
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: const VisualDensity(
              horizontal: VisualDensity.minimumDensity,
              vertical: VisualDensity.minimumDensity,
            ),
            side: BorderSide(color: _editorAccent(context), width: 2),
            activeColor: _editorAccent(context),
            checkColor: context.colorScheme.secondary,
            value: value,
            onChanged: _saving
                ? null
                : (checked) => onChanged(checked ?? false),
          ),
        ],
      ),
    ),
  );

  Widget _field(
    String label,
    String initial,
    ValueChanged<String> change, {
    TextEditingController? controller,
  }) {
    final colors = context.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final muted = dark ? colors.onSecondary : colors.onTertiary;
    final accent = _editorAccent(context);
    final labelStyle = _fieldLabelStyle(context).copyWith(color: muted);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppStyles.smallRadius),
      borderSide: BorderSide(color: muted),
    );
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initial : null,
      enabled: !_saving,
      cursorColor: accent,
      style: context.textTheme.bodyMedium?.copyWith(
        color: context.textTheme.bodySmall?.color,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: labelStyle,
        floatingLabelStyle: labelStyle.copyWith(color: accent),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppStyles.inputInset,
          vertical: AppStyles.feedbackInset,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: accent, width: 2),
        ),
      ),
      onChanged: (value) => change(value.trim()),
    );
  }
}

class _EditorFieldPair extends StatelessWidget {
  const _EditorFieldPair({
    required this.labels,
    required this.first,
    required this.second,
  });

  final List<String> labels;
  final Widget first;
  final Widget second;

  bool _labelsFit(BuildContext context, double width) {
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.localeOf(context),
      maxLines: 1,
    );
    try {
      return labels.every((label) {
        painter.text = TextSpan(text: label, style: _fieldLabelStyle(context));
        painter.layout();
        return painter.width + 2 * AppStyles.inputInset <= width;
      });
    } finally {
      painter.dispose();
    }
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final pairWidth = (constraints.maxWidth - AppStyles.feedbackInset) / 2;
      final width = _labelsFit(context, pairWidth)
          ? pairWidth
          : constraints.maxWidth;
      return Wrap(
        spacing: AppStyles.feedbackInset,
        runSpacing: AppStyles.sectionGap,
        children: [
          SizedBox(width: width, child: first),
          SizedBox(width: width, child: second),
        ],
      );
    },
  );
}

TextStyle _fieldLabelStyle(BuildContext context) =>
    context.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500) ??
    const TextStyle(fontSize: 14);

class _EditorCard extends StatelessWidget {
  const _EditorCard({
    required this.children,
    this.spacing = AppStyles.sectionGap,
  });

  final List<Widget> children;
  final double spacing;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colorScheme.secondary,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppStyles.cardRadius),
      side: BorderSide(color: _editorAccent(context).withValues(alpha: .38)),
    ),
    child: Padding(
      padding: const EdgeInsets.all(AppStyles.feedbackInset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: spacing,
        children: children,
      ),
    ),
  );
}

Color _editorAccent(BuildContext context) {
  final colors = context.colorScheme;
  return colors.brightness == Brightness.dark
      ? colors.onPrimary
      : colors.tertiary;
}

ButtonStyle _projectActionStyle(BuildContext context, {bool tonal = false}) {
  final colors = context.colorScheme;
  final dark = colors.brightness == Brightness.dark;
  return FilledButton.styleFrom(
    backgroundColor: dark && !tonal
        ? colors.primary
        : Color.alphaBlend(
            (dark ? colors.onPrimary : colors.primary).withValues(
              alpha: tonal ? .22 : .35,
            ),
            colors.secondary,
          ),
    foregroundColor: dark ? colors.onSurface : colors.tertiary,
    shape: const StadiumBorder(),
  );
}

Future<bool> confirmProjectAction(
  BuildContext context,
  String action, {
  String? message,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) {
        final colors = dialog.colorScheme;
        final dark = colors.brightness == Brightness.dark;
        final muted = dark ? colors.onSecondary : colors.onTertiary;
        final foreground = dialog.textTheme.bodySmall?.color;
        return AlertDialog(
          backgroundColor: colors.secondary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          titlePadding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          contentPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          title: Text(
            action,
            style: dialog.textTheme.headlineSmall?.copyWith(
              color: foreground,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: message == null
              ? null
              : Text(
                  message,
                  style: dialog.textTheme.bodyMedium?.copyWith(color: muted),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
              style: TextButton.styleFrom(
                foregroundColor: _editorAccent(dialog),
              ),
              child: Text(dialog.loc.projectCancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialog, true),
              style: TextButton.styleFrom(foregroundColor: colors.error),
              child: Text(action),
            ),
          ],
        );
      },
    ) ??
    false;
