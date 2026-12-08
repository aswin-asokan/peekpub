import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/themes/dark_theme.dart';
import 'package:trelza_peekpub/core/themes/light_theme.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_background_checks.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_notifications.dart';
import 'package:trelza_peekpub/features/favorites/data/favorite_update_checker.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/favorites/presentation/favorites_cubit.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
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
  late final _favorites = FavoritesCubit(
    _database,
    FavoriteUpdateChecker(
      database: _database,
      readRelease: _packageDetails.fetchStableRelease,
      sendSummary: _notifications == null
          ? null
          : (count) {
              final loc = lookupAppLocalizations(
                Locale(widget.locales.read().code),
              );
              return _notifications.showSummary(loc, count);
            },
      logger: widget.logger,
    ),
    widget.logger,
  );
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
      await notifications.initialize(onOpen: openFavorites);
      if (await notifications.launchedFromSummary()) openFavorites();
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
        RepositoryProvider<AppDataTransfer>(
          create: (_) => AppDataTransfer(_database, widget.logger),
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
        child: Builder(
          builder: (context) {
            final language = context.select((LocaleCubit cubit) {
              return cubit.state.language;
            });
            final themeMode = context.select((ThemeCubit cubit) {
              return cubit.state.mode;
            });
            return MaterialApp.router(
              title: 'Trelza PeekPub',
              locale: Locale(language.code),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              debugShowCheckedModeBanner: false,
              theme: lightmode,
              darkTheme: darkmode,
              themeMode: themeMode,
              routerConfig: _router,
            );
          },
        ),
      ),
    );
  }
}
