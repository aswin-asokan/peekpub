import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_page.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/home.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/package_search.dart';
import 'package:trelza_peekpub/features/package_page/presentation/screens/package_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/about.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/lang_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/settings.dart';
import 'package:trelza_peekpub/features/projects/presentation/project_editor.dart';
import 'package:trelza_peekpub/features/projects/presentation/projects_page.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';

const _projectEditRoute = '/projects/:id/edit';
const _projectPackageRoute = '/projects/:id/packages/:packageName';

GoRouter createAppRouter({String? initialLocation, AppLogger? logger}) {
  final rootNavigator = GlobalKey<NavigatorState>();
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
          location: state.uri,
          navigationShell: navigationShell,
          showNavigation:
              state.fullPath != _projectEditRoute &&
              state.fullPath != _projectPackageRoute,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/',
                name: 'home',
                builder: (context, state) => Home(
                  onPackageSelected: (package) => context.goNamed(
                    'package',
                    pathParameters: {'packageName': package.name},
                    extra: _packageExtra(package),
                  ),
                  onSearch: () => context.goNamed('search'),
                ),
                routes: [
                  GoRoute(
                    parentNavigatorKey: rootNavigator,
                    path: 'search',
                    name: 'search',
                    pageBuilder: (context, state) => CustomTransitionPage<void>(
                      key: state.pageKey,
                      name: state.name,
                      transitionDuration: const Duration(milliseconds: 260),
                      reverseTransitionDuration: const Duration(
                        milliseconds: 260,
                      ),
                      transitionsBuilder:
                          (context, animation, secondaryAnimation, child) {
                            if (MediaQuery.disableAnimationsOf(context)) {
                              return child;
                            }
                            return FadeTransition(
                              opacity: animation.drive(
                                CurveTween(curve: Curves.easeOut),
                              ),
                              child: child,
                            );
                          },
                      child: PackageSearch(
                        onPackageSelected: (package) => context.pushNamed(
                          'package',
                          pathParameters: {'packageName': package.name},
                          extra: _packageExtra(package),
                        ),
                      ),
                    ),
                  ),
                  GoRoute(
                    parentNavigatorKey: rootNavigator,
                    path: 'packages/:packageName',
                    name: 'package',
                    builder: (context, state) => _buildPackagePage(state),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/favorites',
                name: 'favorites',
                builder: (context, state) => FavoritesPage(
                  onPackageSelected: (name) => context.pushNamed(
                    'package',
                    pathParameters: {'packageName': name},
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/projects',
                name: 'projects',
                builder: (context, state) => const ProjectsPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    name: 'project',
                    builder: (context, state) => ProjectPage(
                      id: int.tryParse(state.pathParameters['id'] ?? ''),
                    ),
                    routes: [
                      GoRoute(
                        path: 'packages/:packageName',
                        name: 'projectPackage',
                        builder: (context, state) => _buildPackagePage(state),
                      ),
                      GoRoute(
                        path: 'edit',
                        name: 'editProject',
                        redirect: (_, state) {
                          final id = state.pathParameters['id']!;
                          final input = state.extra;
                          if (input is ProjectEditorInput &&
                              input.previous?.row.id.toString() == id) {
                            return null;
                          }
                          return state.namedLocation(
                            'project',
                            pathParameters: {'id': id},
                          );
                        },
                        builder: (context, state) => ProjectEditor(
                          input: state.extra as ProjectEditorInput,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                name: 'settings',
                builder: (context, state) => Settings(
                  onLanguage: () => context.goNamed('language'),
                  onAbout: () => context.goNamed('about'),
                ),
                routes: [
                  GoRoute(
                    parentNavigatorKey: rootNavigator,
                    path: 'language',
                    name: 'language',
                    builder: (context, state) => const LangPage(),
                  ),
                  GoRoute(
                    parentNavigatorKey: rootNavigator,
                    path: 'about',
                    name: 'about',
                    builder: (context, state) => const About(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/project-editor',
        name: 'projectEditor',
        redirect: (_, state) =>
            state.extra is ProjectEditorInput ? null : '/projects',
        builder: (context, state) =>
            ProjectEditor(input: state.extra as ProjectEditorInput),
      ),
      GoRoute(
        path: '/project-dependency-search',
        name: 'projectDependencySearch',
        builder: (context, state) =>
            PackageSearch(onPackageSelected: (package) => context.pop(package)),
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
        'editProject' => LogRoute.projectEditor,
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
    required this.location,
    required this.navigationShell,
    required this.showNavigation,
  });

  final Uri location;
  final StatefulNavigationShell navigationShell;
  final bool showNavigation;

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

    final messenger = ScaffoldMessenger.of(context);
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
    return PopScope<Object?>(
      canPop: !guardExit,
      onPopInvokedWithResult: guardExit ? _confirmExit : null,
      child: Scaffold(
        body: navigationShell,
        bottomNavigationBar: widget.showNavigation
            ? _AppNavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: navigationShell.goBranch,
              )
            : null,
      ),
    );
  }
}

class _AppNavigationBar extends StatelessWidget {
  const _AppNavigationBar({
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  final int selectedIndex;
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.colorScheme;
    final dark = colors.brightness == Brightness.dark;
    final foreground = dark ? colors.onSurface : colors.tertiary;
    final background = Color.alphaBlend(
      colors.tertiary.withValues(alpha: dark ? 0.35 : 0.08),
      Theme.of(context).scaffoldBackgroundColor,
    );
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        if (index != selectedIndex) {
          onDestinationSelected(index);
        }
      },
      backgroundColor: background,
      indicatorColor: Color.alphaBlend(
        foreground.withValues(alpha: 0.14),
        background,
      ),
      labelTextStyle: WidgetStatePropertyAll(
        context.textTheme.bodyMedium?.copyWith(color: foreground),
      ),
      destinations: [
        NavigationDestination(
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedHome07,
            color: foreground,
          ),
          selectedIcon: HugeIcon(
            icon: HugeIcons.strokeRoundedHome07,
            color: foreground,
          ),
          label: context.loc.home,
        ),
        NavigationDestination(
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedFavourite,
            color: foreground,
          ),
          label: context.loc.favorites,
        ),
        NavigationDestination(
          icon: Icon(Icons.folder_outlined, color: foreground),
          selectedIcon: Icon(Icons.folder, color: foreground),
          label: context.loc.projects,
        ),
        NavigationDestination(
          icon: HugeIcon(
            icon: HugeIcons.strokeRoundedSettings01,
            color: foreground,
          ),
          selectedIcon: HugeIcon(
            icon: HugeIcons.strokeRoundedSettings01,
            color: foreground,
          ),
          label: context.loc.settings,
        ),
      ],
    );
  }
}
