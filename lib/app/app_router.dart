import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/platform.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_page.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/home.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/package_search.dart';
import 'package:trelza_peekpub/features/package_page/presentation/screens/package_page.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_editor.dart';
import 'package:trelza_peekpub/features/projects/presentation/projects_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/appearance_settings_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/data_settings_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/help_settings_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/notification_settings_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/settings.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/list_detail_layout.dart';
import 'package:trelza_peekpub/shared/ui/responsive_layout.dart';
import 'package:trelza_peekpub/shared/widgets/empty_state_message.dart';

GoRouter createAppRouter({String? initialLocation, AppLogger? logger}) {
  final rootNavigator = GlobalKey<NavigatorState>();
  final homeNavigator = GlobalKey<NavigatorState>();
  final favoritesNavigator = GlobalKey<NavigatorState>();
  final projectsNavigator = GlobalKey<NavigatorState>();
  // Android's exit prompt originates above the branch navigators.
  final listMessengers = List.generate(
    4,
    (_) => GlobalKey<ScaffoldMessengerState>(),
  );
  final projectEditor = GlobalKey<ProjectEditorState>();
  final router = GoRouter(
    navigatorKey: rootNavigator,
    initialLocation: initialLocation,
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: Text(context.loc.routeNotFound)),
      body: AppLayout(
        child: Center(
          child: TextButton(
            onPressed: () => context.goNamed('home'),
            child: Text(context.loc.home),
          ),
        ),
      ),
    ),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => _AppShell(
          listMessenger: listMessengers[navigationShell.currentIndex],
          location: state.uri,
          navigationShell: navigationShell,
          path: state.fullPath,
        ),
        branches: [
          StatefulShellBranch(
            navigatorKey: homeNavigator,
            routes: [
              _listRoute(
                path: '/',
                name: 'home',
                listMessenger: listMessengers[0],
                list: (context) => Home(
                  onSearch: () => context.goNamed('search'),
                  onPackageSelected: (package) =>
                      _selectPackage(context, 'package', package),
                ),
                routes: [
                  _packageRoute('package'),
                  _listRoute(
                    parentNavigatorKey: homeNavigator,
                    path: 'search',
                    name: 'search',
                    list: (context) => PackageSearch(
                      onPackageSelected: (package) =>
                          _selectPackage(context, 'searchPackage', package),
                    ),
                    routes: [_packageRoute('searchPackage')],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: favoritesNavigator,
            routes: [
              _listRoute(
                path: '/favorites',
                name: 'favorites',
                listMessenger: listMessengers[1],
                list: (context) => FavoritesPage(
                  onSearch: (filter) =>
                      context.goNamed('favoriteSearch', extra: filter.name),
                  onPackageSelected: (name) => context.goNamed(
                    'favoritePackage',
                    pathParameters: {'packageName': name},
                  ),
                ),
                routes: [
                  _packageRoute('favoritePackage'),
                  _listRoute(
                    parentNavigatorKey: favoritesNavigator,
                    path: 'search',
                    name: 'favoriteSearch',
                    list: (context) => FavoritesPage(
                      initialFilter:
                          FavoriteFilter.values
                              .where(
                                (filter) =>
                                    filter.name ==
                                    GoRouterState.of(context).extra,
                              )
                              .firstOrNull ??
                          FavoriteFilter.all,
                      onPackageSelected: (name) => context.goNamed(
                        'favoriteSearchPackage',
                        pathParameters: {'packageName': name},
                      ),
                    ),
                    routes: [_packageRoute('favoriteSearchPackage')],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: projectsNavigator,
            routes: [
              _listRoute(
                path: '/projects',
                name: 'projects',
                listMessenger: listMessengers[2],
                list: (context) => ProjectsPage(
                  onSelectWhileEditing: (id) => projectEditor.currentState
                      ?.requestClose(openProjectId: id),
                ),
                routes: [
                  _listRoute(
                    parentNavigatorKey: projectsNavigator,
                    path: 'search',
                    name: 'projectSearch',
                    list: (context) => ProjectsPage(
                      searching: true,
                      onSelectWhileEditing: (id) => projectEditor.currentState
                          ?.requestClose(openProjectId: id),
                    ),
                    routes: [_projectRoute(projectEditor, searching: true)],
                  ),
                  _dependencySearchRoute('new/search', 'newProjectSearch'),
                  _creationRoute('new', 'newProject', editorKey: projectEditor),
                  _projectRoute(projectEditor, searching: false),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              _listRoute(
                path: '/settings',
                name: 'settings',
                listMessenger: listMessengers[3],
                list: (context) => Settings(
                  onAppearance: () => context.goNamed('appearance'),
                  onNotifications: () =>
                      context.goNamed('settingsNotifications'),
                  onData: () => context.goNamed('settingsData'),
                  onHelp: () => context.goNamed('settingsHelp'),
                ),
                routes: [
                  GoRoute(
                    path: 'appearance',
                    name: 'appearance',
                    builder: (_, _) => const AppearanceSettingsPage(),
                  ),
                  GoRoute(
                    path: 'notifications',
                    name: 'settingsNotifications',
                    redirect: (context, _) =>
                        context.read<FavoriteNotifications?>() == null
                        ? '/settings'
                        : null,
                    builder: (_, _) => const NotificationSettingsPage(),
                  ),
                  GoRoute(
                    path: 'data',
                    name: 'settingsData',
                    builder: (_, _) => const DataSettingsPage(),
                  ),
                  GoRoute(
                    path: 'help',
                    name: 'settingsHelp',
                    builder: (_, _) => const HelpSettingsPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );

  if (logger != null) {
    LogRoute? previous;
    router.routerDelegate.addListener(() {
      final match = router.routerDelegate.currentConfiguration;
      if (match.isEmpty && !match.isError) return;
      final name = match.isError ? null : match.last.route.name;
      final current = switch (name) {
        'projectSearch' || 'favoriteSearch' => LogRoute.search,
        'searchProject' => LogRoute.project,
        'editSearchProjectSearch' ||
        'newProjectSearch' ||
        'editProjectSearch' => LogRoute.projectDependencySearch,
        String route when route.endsWith('EditorSearch') =>
          LogRoute.projectDependencySearch,
        String route when route.endsWith('Editor') => LogRoute.projectEditor,
        'editSearchProject' ||
        'editProject' ||
        'newProject' => LogRoute.projectEditor,
        'favoriteSearchPackage' ||
        'searchProjectPackage' ||
        'searchPackage' ||
        'favoritePackage' ||
        'projectPackage' => LogRoute.package,
        _ => LogRoute.values.firstWhere(
          (route) => route.name == name,
          orElse: () => LogRoute.unknown,
        ),
      };
      if (current == previous) return;
      logger.navigation(previous, current);
      previous = current;
    });
  }
  return router;
}

GoRoute _projectRoute(Key projectEditor, {required bool searching}) {
  final editRoute = searching ? 'editSearchProject' : 'editProject';
  return GoRoute(
    path: ':id',
    name: searching ? 'searchProject' : 'project',
    builder: (context, state) => ProjectPage(
      searching: searching,
      key: ValueKey(state.pathParameters['id']),
      id: int.tryParse(state.pathParameters['id'] ?? ''),
    ),
    routes: [
      _packageRoute(searching ? 'searchProjectPackage' : 'projectPackage'),
      _dependencySearchRoute('edit/search', '${editRoute}Search'),
      GoRoute(
        path: 'edit',
        name: editRoute,
        redirect: (_, state) {
          final id = state.pathParameters['id']!;
          final input = state.extra;
          if (input is ProjectEditorInput &&
              input.previous?.row.id.toString() == id) {
            return null;
          }
          return state.namedLocation(
            searching ? 'searchProject' : 'project',
            pathParameters: {'id': id},
          );
        },
        builder: (context, state) => ProjectEditor(
          key: projectEditor,
          input: state.extra as ProjectEditorInput,
        ),
      ),
    ],
  );
}

GoRoute _packageRoute(String name) => GoRoute(
  path: 'packages/:packageName',
  name: name,
  builder: (context, state) => _buildPackagePage(state),
  routes: [
    _creationRoute('new-project', '${name}Editor'),
    _dependencySearchRoute('new-project/search', '${name}EditorSearch'),
  ],
);

void _selectPackage(BuildContext context, String route, PackageInfo package) =>
    context.goNamed(
      route,
      pathParameters: {'packageName': package.name},
      extra: _packageExtra(package),
    );

GoRoute _dependencySearchRoute(String path, String name) => GoRoute(
  path: path,
  name: name,
  builder: (context, state) =>
      PackageSearch(onPackageSelected: (package) => context.pop(package)),
);

GoRoute _creationRoute(String path, String name, {Key? editorKey}) => GoRoute(
  path: path,
  name: name,
  redirect: (_, state) =>
      state.extra is ProjectEditorInput ? null : '/projects',
  builder: (context, state) =>
      ProjectEditor(key: editorKey, input: state.extra as ProjectEditorInput),
);

/// Each list owns a navigator whose first page is the empty detail pane.
/// The navigator stays in the tree even when a narrow window hides it.
ShellRoute _listRoute({
  required String path,
  required String name,
  required WidgetBuilder list,
  GlobalKey<ScaffoldMessengerState>? listMessenger,
  required List<RouteBase> routes,
  GlobalKey<NavigatorState>? parentNavigatorKey,
}) {
  Widget layout(BuildContext context, GoRouterState state, Widget navigator) {
    final route = state.topRoute?.name;
    final creatingFromPackage =
        route != null &&
        (route.endsWith('Editor') || route.endsWith('EditorSearch'));
    final selection = switch (name) {
      'projects'
          when const {'newProject', 'newProjectSearch'}.contains(route) =>
        'new',
      'projects' || 'projectSearch' => state.pathParameters['id'],
      'settings' => route == name ? null : route,
      'home' when route != 'package' && !creatingFromPackage => null,
      _ => state.pathParameters['packageName'],
    };
    return ListDetailLayout(
      listMessenger: listMessenger,
      selection: selection,
      onClear: () {
        if (!creatingFromPackage) context.goNamed(name);
      },
      // A package draft belongs to the current selection. Keep the list
      // mounted without letting a new selection replace the draft.
      list: ExcludeFocus(
        excluding: creatingFromPackage,
        child: AbsorbPointer(
          absorbing: creatingFromPackage,
          child: Builder(builder: list),
        ),
      ),
      detail: navigator,
    );
  }

  return ShellRoute(
    parentNavigatorKey: parentNavigatorKey,
    builder: parentNavigatorKey != null ? null : layout,
    pageBuilder: parentNavigatorKey == null
        ? null
        : (context, state, child) => CustomTransitionPage<void>(
            key: state.pageKey,
            transitionDuration: const Duration(milliseconds: 260),
            reverseTransitionDuration: const Duration(milliseconds: 260),
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) =>
                    MediaQuery.disableAnimationsOf(context)
                    ? child
                    : FadeTransition(
                        opacity: animation.drive(
                          CurveTween(curve: Curves.easeOut),
                        ),
                        child: child,
                      ),
            child: layout(context, state, child),
          ),
    routes: [
      GoRoute(
        path: path,
        name: name,
        routes: routes,
        builder: (context, state) => EmptyStateMessage(
          message: switch (name) {
            'projects' || 'projectSearch' => context.loc.selectProject,
            'settings' => context.loc.selectSetting,
            _ => context.loc.selectPackage,
          },
        ),
      ),
    ],
  );
}

Map<String, String?> _packageExtra(PackageInfo package) => {
  'version': package.latestVersion,
  'description': package.description,
};

Widget _buildPackagePage(GoRouterState state) {
  final extra = state.extra;
  final version = extra is Map ? extra['version'] : null;
  final description = extra is Map ? extra['description'] : null;
  return PackagePage(
    key: ValueKey(state.pathParameters['packageName']),
    packageName: state.pathParameters['packageName']!,
    packageVersion: version is String ? version : null,
    packageDescription: description is String ? description : null,
  );
}

class _AppShell extends StatefulWidget {
  const _AppShell({
    required this.listMessenger,
    required this.location,
    required this.navigationShell,
    required this.path,
  });

  final GlobalKey<ScaffoldMessengerState> listMessenger;
  final Uri location;
  final StatefulNavigationShell navigationShell;
  final String? path;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  static const _exitWindow = Duration(seconds: 2);

  Timer? _exitTimer;

  @override
  void didUpdateWidget(covariant _AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.location != oldWidget.location) _exitTimer?.cancel();
  }

  @override
  void dispose() {
    _exitTimer?.cancel();
    super.dispose();
  }

  void _confirmExit(bool didPop, Object? result) {
    if (didPop) return;

    final messenger =
        widget.listMessenger.currentState ?? ScaffoldMessenger.of(context);
    if (_exitTimer?.isActive ?? false) {
      _exitTimer?.cancel();
      messenger.removeCurrentSnackBar();
      unawaited(SystemNavigator.pop());
      return;
    }

    _exitTimer = Timer(_exitWindow, () => _exitTimer = null);
    messenger
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.loc.pressBackAgainToClose),
          duration: _exitWindow,
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final navigationShell = widget.navigationShell;
    final guardExit =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth - MediaQuery.paddingOf(context).horizontal;
        final split = ListDetailLayout.canSplit(context, width);
        final showNavigation =
            split ||
            const {
              '/',
              '/favorites',
              '/projects',
              '/projects/:id',
              '/settings',
            }.contains(widget.path);
        final rail = showNavigation && ResponsiveLayout.isWide(width);
        final navigation = _AppNavigationBar(
          rail: rail,
          selectedIndex: navigationShell.currentIndex,
          onDestinationSelected: navigationShell.goBranch,
        );
        final shell = PopScope<Object?>(
          canPop: !guardExit,
          onPopInvokedWithResult: guardExit ? _confirmExit : null,
          child: Scaffold(
            body: SafeArea(
              top: false,
              bottom: false,
              left: rail,
              right: rail,
              child: Row(
                children: [
                  if (rail)
                    SizedBox(
                      width: ResponsiveLayout.railWidth,
                      child: navigation,
                    ),
                  Expanded(
                    key: const ValueKey('branches'),
                    child: PaneMode(split: split, child: navigationShell),
                  ),
                ],
              ),
            ),
            bottomNavigationBar: showNavigation && !rail ? navigation : null,
          ),
        );
        if (!isDesktop) return shell;
        return CallbackShortcuts(
          bindings: {
            const SingleActivator(LogicalKeyboardKey.escape): () {
              unawaited(GoRouter.of(context).routerDelegate.popRoute());
            },
          },
          child: shell,
        );
      },
    );
  }
}

class _AppNavigationBar extends StatelessWidget {
  const _AppNavigationBar({
    required this.rail,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final bool rail;
  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    void select(int index) {
      if (index != selectedIndex) onDestinationSelected(index);
    }

    final destinations = <NavigationDestination>[
      NavigationDestination(
        icon: const Icon(Symbols.home_rounded),
        selectedIcon: const Icon(Symbols.home_rounded, fill: 1),
        label: context.loc.home,
      ),
      NavigationDestination(
        icon: const Icon(Symbols.favorite_rounded),
        selectedIcon: const Icon(Symbols.favorite_rounded, fill: 1),
        label: context.loc.favorites,
      ),
      NavigationDestination(
        icon: const Icon(Symbols.folder_rounded),
        selectedIcon: const Icon(Symbols.folder_rounded, fill: 1),
        label: context.loc.projects,
      ),
      NavigationDestination(
        icon: const Icon(Symbols.settings_rounded),
        selectedIcon: const Icon(Symbols.settings_rounded, fill: 1),
        label: context.loc.settings,
      ),
    ];
    if (!rail) {
      return NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: select,
        destinations: destinations,
      );
    }
    return NavigationRail(
      minWidth: ResponsiveLayout.railWidth,
      groupAlignment: 0.0,
      labelType: NavigationRailLabelType.all,
      scrollable: true,
      selectedIndex: selectedIndex,
      onDestinationSelected: select,
      destinations: [
        for (final destination in destinations)
          NavigationRailDestination(
            icon: destination.icon,
            selectedIcon: destination.selectedIcon,
            label: Text(destination.label),
          ),
      ],
    );
  }
}
