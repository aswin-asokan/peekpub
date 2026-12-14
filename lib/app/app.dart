import 'dart:async';

import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/core/app_metadata.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/themes/dynamic_palette.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_background_checks.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/projects/data/project_checker.dart';
import 'package:trelza_peekpub/features/projects/data/project_sdk_service.dart';
import 'package:trelza_peekpub/features/projects/data/projects_repository.dart';
import 'package:trelza_peekpub/features/projects/presentation/projects_page.dart';
import 'package:trelza_peekpub/features/settings/data/app_data_transfer.dart';
import 'package:trelza_peekpub/features/settings/domain/locale_repository.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/locale_cubit.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

class PeekPubApp extends StatefulWidget {
  const PeekPubApp({
    super.key,
    required this.locales,
    required this.preferences,
    required this.logger,
  });

  final LocaleRepository locales;
  final SharedPreferences preferences;
  final AppLogger logger;

  @override
  State<PeekPubApp> createState() => _PeekPubAppState();
}

class _PeekPubAppState extends State<PeekPubApp> {
  late final _router = createAppRouter(logger: widget.logger);
  final _client = http.Client();
  final _database = FavoritesDatabase.open();
  final _notifications = supportsFavoriteNotifications
      ? FavoriteNotifications()
      : null;
  late final _packageDetails = PubDevService(_client, logger: widget.logger);
  late final _projectRepository = ProjectsRepository(_database, widget.logger);
  late final _sdk = ProjectSdkService(_database, _client, widget.logger);
  late final _projects = ProjectChecker(
    _database,
    _packageDetails.fetchReleaseMetadata,
    widget.logger,
    sendSummary: _notifications == null
        ? null
        : (count) => _summary(count, projects: true),
  );
  late final _checker = FavoriteUpdateChecker(
    database: _database,
    readRelease: _packageDetails.fetchReleaseMetadata,
    sendSummary: _notifications == null ? null : _summary,
    checkProjects: _projects.checkWithinClaim,
    logger: widget.logger,
  );
  late final _favorites = FavoritesCubit(_database, _checker, widget.logger);

  Future<bool> _summary(int count, {bool projects = false}) =>
      _notifications!.showSummary(
        lookupAppLocalizations(Locale(widget.locales.read().code)),
        count,
        projects: projects,
      );

  Future<FavoriteCheckOutcome> _refreshProjects({required bool force}) async {
    final (_, outcome) = await (
      _sdk.refresh(force: force),
      _checker.check(force: force, projectsOnly: true),
    ).wait;
    return outcome;
  }

  late final AppLifecycleListener _lifecycle;
  Timer? _foregroundChecks;
  bool _scheduling = false;
  bool _scheduled = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        final event = switch (state) {
          AppLifecycleState.resumed => LogEvent.appResumed,
          AppLifecycleState.hidden => LogEvent.appHidden,
          AppLifecycleState.detached => LogEvent.appDetached,
          AppLifecycleState.inactive || AppLifecycleState.paused => null,
        };
        if (event != null) widget.logger.record(event, LogOutcome.succeeded);
        if (state == AppLifecycleState.resumed) {
          _resumeFavoriteChecks();
        } else {
          _foregroundChecks?.cancel();
          _foregroundChecks = null;
        }
      },
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_initializeNotifications());
      final lifecycleState = WidgetsBinding.instance.lifecycleState;
      if (lifecycleState == null ||
          lifecycleState == AppLifecycleState.resumed) {
        _resumeFavoriteChecks();
      }
    });
  }

  void _resumeFavoriteChecks() {
    if (_foregroundChecks != null) return;
    _foregroundChecks = Timer.periodic(const Duration(minutes: 5), (_) {
      unawaited(_favorites.check());
    });
    unawaited(_refreshFavorites());
  }

  Future<void> _refreshFavorites() async {
    await _favorites.reload();
    if (!mounted || _foregroundChecks == null) return;
    unawaited(_favorites.check());
    if (_notifications != null &&
        !_favorites.state.loadFailed &&
        !_scheduled &&
        !_scheduling) {
      _scheduling = true;
      _scheduled = await scheduleFavoriteBackgroundChecks(widget.logger);
      _scheduling = false;
    }
  }

  Future<void> _initializeNotifications() async {
    final notifications = _notifications;
    if (notifications == null) return;
    void openFavorites() {
      if (mounted) _router.goNamed('favorites');
    }

    try {
      void openProjects() {
        if (mounted) _router.goNamed('projects');
      }

      await notifications.initialize(
        onOpen: openFavorites,
        onOpenProjects: openProjects,
      );
      if (await notifications.launchedFromSummary()) openFavorites();
      if (await notifications.launchedFromSummary(projects: true)) {
        openProjects();
      }
    } catch (_) {
      widget.logger.record(
        LogEvent.favoriteNotifications,
        LogOutcome.failed,
        failure: LogFailure.unavailable,
      );
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _foregroundChecks?.cancel();
    _client.close();
    unawaited(_favorites.close().whenComplete(_database.close));
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppLogger>.value(value: widget.logger),
        RepositoryProvider<http.Client>.value(value: _client),
        RepositoryProvider<ProjectsRepository>.value(value: _projectRepository),
        RepositoryProvider<RefreshProjectMetadata>.value(
          value: _refreshProjects,
        ),
        RepositoryProvider<AppDataTransfer>(
          create: (_) => AppDataTransfer(
            _database,
            widget.logger,
            projects: _projectRepository,
          ),
        ),
        if (_notifications != null)
          RepositoryProvider<FavoriteNotifications>.value(
            value: _notifications,
          ),
        RepositoryProvider<PackageRepository>(
          create: (_) => PackageService(_client, logger: widget.logger),
        ),
        RepositoryProvider<PackageDetailsRepository>.value(
          value: _packageDetails,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<FavoritesCubit>.value(value: _favorites),
          BlocProvider(
            create: (_) => LocaleCubit(widget.locales, logger: widget.logger),
          ),
          BlocProvider(
            create: (_) => ThemeCubit(widget.preferences, widget.logger),
          ),
        ],
        child: DynamicColorBuilder(
          builder: (light, dark) => DynamicPalette(
            light: light,
            dark: dark,
            child: Builder(
              builder: (context) {
                final language = context.select((LocaleCubit cubit) {
                  return cubit.state.language;
                });
                final (themeMode, dynamicEnabled) = context.select(
                  (ThemeCubit cubit) =>
                      (cubit.state.mode, cubit.state.useDynamicColor),
                );
                final themes = DynamicPalette.maybeOf(context)!
                    .themes(dynamicEnabled);
                return MaterialApp.router(
                  title: AppMetadata.name,
                  locale: Locale(language.code),
                  supportedLocales: AppLocalizations.supportedLocales,
                  localizationsDelegates:
                      AppLocalizations.localizationsDelegates,
                  debugShowCheckedModeBanner: false,
                  theme: themes.light,
                  darkTheme: themes.dark,
                  themeMode: themeMode,
                  routerConfig: _router,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
