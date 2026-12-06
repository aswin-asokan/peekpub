import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/core/themes/dark_theme.dart';
import 'package:trelza_peekpub/core/themes/light_theme.dart';
import 'package:trelza_peekpub/features/home/data/package_service.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/app/app_router.dart';
import 'package:trelza_peekpub/features/package_page/data/info_service.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/settings/domain/locale_repository.dart';
import 'package:trelza_peekpub/features/settings/presentation/cubit/locale_cubit.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

class PeekPubApp extends StatefulWidget {
  const PeekPubApp({super.key, required this.locales});

  final LocaleRepository locales;

  @override
  State<PeekPubApp> createState() => _PeekPubAppState();
}

class _PeekPubAppState extends State<PeekPubApp> {
  final _router = createAppRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<http.Client>(
          create: (_) => http.Client(),
          dispose: (client) => client.close(),
        ),
        RepositoryProvider<PackageRepository>(
          create: (context) => PackageService(context.read<http.Client>()),
        ),
        RepositoryProvider<PackageDetailsRepository>(
          create: (context) => PubDevService(context.read<http.Client>()),
        ),
      ],
      child: BlocProvider(
        create: (_) => LocaleCubit(widget.locales),
        child: BlocBuilder<LocaleCubit, LocaleState>(
          buildWhen: (previous, current) =>
              previous.language != current.language,
          builder: (context, state) => MaterialApp.router(
            title: 'Trelza PeekPub',
            locale: Locale(state.language.code),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            debugShowCheckedModeBanner: false,
            theme: lightmode,
            darkTheme: darkmode,
            routerConfig: _router,
          ),
        ),
      ),
    );
  }
}
