import 'dart:async';
import 'dart:convert';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/projects/data/project_icon_picker.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/domain/project.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_icon.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/extensions/feedback_extension.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';
import 'package:trelza_peekpub/shared/widgets/detail_app_bar.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';
import 'package:trelza_peekpub/shared/widgets/metadata_badge.dart';
import 'package:trelza_peekpub/shared/widgets/outlined_card.dart';

typedef ProjectEditorInput = ({
  ProjectDraft draft,
  SavedProject? previous,
  List<String> replaced,
});

class ProjectEditor extends StatefulWidget {
  const ProjectEditor({super.key, required this.input});

  final ProjectEditorInput input;

  @override
  State<ProjectEditor> createState() => ProjectEditorState();
}

class ProjectEditorState extends State<ProjectEditor> {
  late final _initial = jsonEncode(widget.input.draft.toJson());
  late final _draft = ProjectDraft.fromJson(
    jsonDecode(_initial) as Map<String, dynamic>,
  );
  final _latestVersions = <String, String>{};
  final _versionControllers = <ProjectDependency, TextEditingController>{};
  StreamSubscription<Object>? _packagesSubscription;
  bool _waitingForPackages = true;
  bool _saving = false;
  bool _pickingIcon = false;
  bool _confirming = false;
  bool _closing = false;

  @override
  void initState() {
    super.initState();
    _packagesSubscription = context
        .read<ProjectsRepository?>()
        ?.watchPackages()
        .listen(
          (packages) {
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
            if (changed || _waitingForPackages) {
              setState(() => _waitingForPackages = false);
            }
          },
          onError: (Object _) {
            if (!mounted) return;
            _finishLoading();
            context.showMessage(context.loc.projectStorageFailed);
          },
          onDone: _finishLoading,
        );
    if (_packagesSubscription == null) _waitingForPackages = false;
  }

  void _finishLoading() {
    if (mounted && _waitingForPackages) {
      setState(() => _waitingForPackages = false);
    }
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
    final route = GoRouterState.of(context);
    final package = await context.pushNamed<PackageInfo>(
      '${route.name}Search',
      pathParameters: route.pathParameters,
    );
    if (!mounted || package == null) return;
    if (member.dependencies.any((entry) => entry.name == package.name)) {
      context.showMessage(context.loc.projectAlreadyAdded);
      return;
    }
    setState(() {
      final latest = package.latestVersion;
      if (latest != null && latest.isNotEmpty) {
        _latestVersions[package.name] = latest;
      }
      member.dependencies.add(
        ProjectDependency(name: package.name, manual: true),
      );
    });
    if (package.latestVersion == null) {
      final details = await context
          .read<PackageDetailsRepository?>()
          ?.fetchPackageInfo(package.name);
      final version = details?.version;
      if (mounted && version != null && version.isNotEmpty) {
        setState(() => _latestVersions[package.name] = version);
      }
    }
  }

  Future<void> _chooseIcon() async {
    final logger = context.read<AppLogger?>();
    setState(() => _pickingIcon = true);
    logger?.record(LogEvent.projectIcon, LogOutcome.started);
    try {
      final bytes = await pickProjectIcon(context.loc.projectChooseIcon);
      logger?.record(
        LogEvent.projectIcon,
        bytes == null ? LogOutcome.cancelled : LogOutcome.succeeded,
      );
      if (mounted && !_closing && bytes != null) _draft.iconPng = bytes;
    } catch (error) {
      logger?.record(
        LogEvent.projectIcon,
        LogOutcome.failed,
        failure: error is FormatException
            ? LogFailure.invalidInput
            : LogFailure.unavailable,
      );
      if (mounted && !_closing) {
        context.showMessage(context.loc.projectIconFailed);
      }
    } finally {
      if (mounted) setState(() => _pickingIcon = false);
    }
  }

  Future<void> _removeMember(ProjectMember member) async {
    final confirmed = await confirmProjectAction(
      context,
      context.loc.projectRemoveMember,
      message: member.name.isEmpty ? null : member.name,
    );
    if (!mounted || !confirmed || _draft.members.length == 1) return;
    setState(() {
      _draft.members.remove(member);
      for (final dependency in member.dependencies) {
        _versionControllers.remove(dependency)?.dispose();
      }
    });
  }

  bool _showErrors = false;

  bool _invalidName(ProjectMember member) =>
      _draft.isMonorepo &&
      (member.name.isEmpty ||
          _draft.members.any(
            (other) => other != member && other.name == member.name,
          ));

  Future<void> _save() async {
    if (_saving || _closing) return;
    if (!_draft.isValid) {
      setState(() => _showErrors = true);
      context.showMessage(
        _draft.members.any(_invalidName)
            ? context.loc.projectUniqueMember
            : context.loc.projectInvalid,
      );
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
      context.showMessage(context.loc.projectStorageFailed);
    }
  }

  Future<void> requestClose({int? openProjectId}) async {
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
    if (openProjectId != null) {
      // A dependency search may still be above this draft in the detail pane.
      final editor = ModalRoute.of(context);
      if (editor == null || !editor.isActive) return;
      Navigator.of(context).popUntil((route) => route == editor);
    }
    _close(openProjectId);
  }

  void _close([int? result]) {
    if (_closing || ModalRoute.of(context)?.isCurrent != true) return;
    _closing = true;
    Navigator.of(context).pop<int>(result);
  }

  @override
  Widget build(BuildContext context) {
    final loc = context.loc;
    return PopScope<int>(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          _closing = true;
        } else {
          requestClose();
        }
      },
      child: Scaffold(
        appBar: DetailAppBar(
          toolbarHeight: AppStyles.searchToolbarHeight,
          onClose: requestClose,
          showBackButton: widget.input.previous != null,
          title: Text(
            widget.input.previous == null ? loc.projectNew : loc.projectEdit,
          ),
          actions: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                end: PaneMode.isSplit(context) ? 0 : AppStyles.feedbackInset,
              ),
              child: FilledButton(
                onPressed: _waitingForPackages || _saving || _pickingIcon
                    ? null
                    : _save,
                child: Text(loc.projectSave),
              ),
            ),
          ],
        ),
        body: AppLayout(
          child: DeferredRouteBody(
            builder: (context) {
              if (_waitingForPackages) return const Loading();
              return CustomScrollView(
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.only(
                      top: AppStyles.feedbackInset,
                    ),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _EditorCard(
                            children: [
                              Row(
                                spacing: AppStyles.smallGap,
                                children: [
                                  ProjectIcon(_draft.iconPng, size: 48),
                                  Flexible(
                                    child: TextButton(
                                      onPressed: _saving || _pickingIcon
                                          ? null
                                          : _chooseIcon,
                                      child: Text(
                                        _draft.iconPng == null
                                            ? loc.projectChooseIcon
                                            : loc.projectChangeIcon,
                                      ),
                                    ),
                                  ),
                                  if (_draft.iconPng != null)
                                    IconButton(
                                      tooltip: loc.projectRemoveIcon,
                                      onPressed: _saving || _pickingIcon
                                          ? null
                                          : () => setState(
                                              () => _draft.iconPng = null,
                                            ),
                                      icon: const Icon(Symbols.close_rounded),
                                    ),
                                ],
                              ),
                              _field(
                                loc.projectName,
                                _draft.name,
                                (value) => _draft.name = value,
                              ),
                              _field(
                                loc.projectInfo,
                                _draft.description,
                                (value) => _draft.description = value,
                                maxLines: 4,
                              ),
                              if (!_draft.isMonorepo)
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
                  for (final member in _draft.members)
                    ..._memberSlivers(member),
                  if (_draft.isMonorepo)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: AppStyles.sectionGap,
                        ),
                        child: OutlinedButton.icon(
                          icon: const Icon(Symbols.add_rounded),
                          label: Text(loc.projectAddMember),
                          onPressed: _saving
                              ? null
                              : () => setState(
                                  () => _draft.members.add(ProjectMember()),
                                ),
                        ),
                      ),
                    ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: AppStyles.feedbackInset),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _memberSlivers(ProjectMember member) {
    final loc = context.loc;
    final visible = member.visibleDependencies.toList();
    return [
      SliverToBoxAdapter(
        key: ObjectKey(member),
        child: Padding(
          padding: const EdgeInsets.only(top: AppStyles.sectionGap),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_draft.isMonorepo) ...[
                _EditorCard(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${loc.projectMember} ${_draft.members.indexOf(member) + 1}',
                            style: context.textTheme.titleMedium,
                          ),
                        ),
                        if (_draft.members.length > 1)
                          IconButton(
                            tooltip: loc.projectRemoveMember,
                            onPressed: _saving
                                ? null
                                : () => _removeMember(member),
                            icon: const Icon(Symbols.delete_rounded),
                          ),
                      ],
                    ),
                    ..._memberFields(member),
                  ],
                ),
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
                      MetadataBadge('(${visible.length})'),
                    ],
                  ),
                  FilledButton.tonalIcon(
                    icon: const Icon(Symbols.add_rounded),
                    label: Text(loc.projectAddDependency),
                    onPressed: _saving ? null : () => _add(member),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      SliverList.builder(
        key: ObjectKey(member.dependencies),
        itemCount: visible.length,
        itemBuilder: (context, index) {
          final dependency = visible[index];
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
                      color: context.accentColor,
                      icon: const Icon(Symbols.close_rounded),
                      onPressed: _saving
                          ? null
                          : () => setState(() {
                              member.dependencies.remove(dependency);
                              _versionControllers.remove(dependency)?.dispose();
                            }),
                    ),
                  ],
                ),
                _field(
                  loc.version,
                  dependency.version,
                  (value) => setState(() => dependency.version = value),
                  controller: _versionController(dependency),
                ),
                if (_latestVersions[dependency.name] case final latest?)
                  _checkboxRow(
                    label: '${loc.projectUseLatestVersion} (v$latest)',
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
                  onChanged: (value) => setState(() => dependency.dev = value),
                ),
              ],
            ),
          );
        },
      ),
    ];
  }

  List<Widget> _memberFields(ProjectMember member) {
    final loc = context.loc;
    return [
      _EditorFieldPair(
        labels: [loc.projectMember, loc.projectMemberVersion],
        first: _field(
          loc.projectMember,
          member.name,
          (value) {
            member.name = value;
            if (_showErrors) setState(() {});
          },
          error: _showErrors && _invalidName(member)
              ? loc.projectUniqueMember
              : null,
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
    String? error,
    int minLines = 1,
    int? maxLines = 1,
  }) {
    final muted = context.mutedTextColor;
    final accent = context.accentColor;
    final labelStyle = _fieldLabelStyle(context).copyWith(color: muted);
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppStyles.smallRadius),
      borderSide: BorderSide(color: muted),
    );
    return TextFormField(
      controller: controller,
      initialValue: controller == null ? initial : null,
      enabled: !_saving,
      minLines: minLines,
      maxLines: maxLines,
      cursorColor: accent,
      style: context.textTheme.bodyMedium?.copyWith(
        color: context.textTheme.bodySmall?.color,
      ),
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        errorMaxLines: 4,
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
  Widget build(BuildContext context) => OutlinedCard(
    alignment: CrossAxisAlignment.stretch,
    clipBehavior: Clip.none,
    spacing: spacing,
    children: children,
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
        return AlertDialog(
          title: Text(action),
          content: message == null ? null : Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialog, false),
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
