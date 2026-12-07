import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/core/themes/dark_theme.dart';
import 'package:trelza_peekpub/core/themes/light_theme.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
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
  late final AppLifecycleListener _lifecycle;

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
      },
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AppLogger>.value(value: widget.logger),
        RepositoryProvider<http.Client>(
          create: (_) => http.Client(),
          dispose: (client) => client.close(),
        ),
        RepositoryProvider<PackageRepository>(
          create: (context) => PackageService(
            context.read<http.Client>(),
            logger: widget.logger,
          ),
        ),
        RepositoryProvider<PackageDetailsRepository>(
          create: (context) =>
              PubDevService(context.read<http.Client>(), logger: widget.logger),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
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
