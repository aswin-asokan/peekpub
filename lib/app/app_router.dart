import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/home/presentation/screens/home.dart';
import 'package:trelza_peekpub/features/package_page/presentation/screens/package_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/about.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/lang_page.dart';
import 'package:trelza_peekpub/features/settings/presentation/screens/settings.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

GoRouter createAppRouter({String? initialLocation, AppLogger? logger}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: Text(context.loc.routeNotFound)),
      body: AppLayout(
        compactGutter: AppStyles.pageInset,
        child: Center(
          child: TextButton(
            onPressed: () => context.goNamed('home'),
            child: Text(context.loc.home),
          ),
        ),
      ),
    ),
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => Home(
          onPackageSelected: (package) => context.goNamed(
            'package',
            pathParameters: {'packageName': package.name},
            extra: {
              'version': package.latestVersion,
              'description': package.description,
            },
          ),
          onSettings: () => context.goNamed('settings'),
        ),
        routes: [
          GoRoute(
            path: 'packages/:packageName',
            name: 'package',
            builder: (context, state) {
              final extra = state.extra;
              final version = extra is Map ? extra['version'] : null;
              final description = extra is Map ? extra['description'] : null;
              return PackagePage(
                key: ValueKey(state.pathParameters['packageName']),
                packageName: state.pathParameters['packageName']!,
                packageVersion: version is String ? version : null,
                packageDescription: description is String ? description : null,
              );
            },
          ),
          GoRoute(
            path: 'settings',
            name: 'settings',
            builder: (context, state) => Settings(
              onLanguage: () => context.goNamed('language'),
              onAbout: () => context.goNamed('about'),
            ),
            routes: [
              GoRoute(
                path: 'language',
                name: 'language',
                builder: (context, state) => const LangPage(),
              ),
              GoRoute(
                path: 'about',
                name: 'about',
                builder: (context, state) => const About(),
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
      final current = LogRoute.values.firstWhere(
        (route) => route.name == name,
        orElse: () => LogRoute.unknown,
      );
      if (current == previous) return;
      logger.navigation(previous, current);
      previous = current;
    });
  }
  return router;
}
