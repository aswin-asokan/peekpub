import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/package_page/presentation/cubit/package_details_cubit.dart';
import 'package:trelza_peekpub/features/package_page/presentation/cubit/package_details_state.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/package_details_content.dart';
import 'package:trelza_peekpub/shared/extensions/app_theme_extensions.dart';
import 'package:trelza_peekpub/shared/widgets/error_card.dart';
import 'package:trelza_peekpub/shared/widgets/loading.dart';
import 'package:trelza_peekpub/shared/ui/app_layout.dart';
import 'package:trelza_peekpub/shared/ui/app_styles.dart';

class PackagePage extends StatelessWidget {
  const PackagePage({
    super.key,
    required this.packageName,
    this.packageVersion,
    this.packageDescription,
  });

  final String packageName;
  final String? packageVersion;
  final String? packageDescription;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PackageDetailsCubit(
        context.read<PackageDetailsRepository>(),
        packageName,
      ),
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: context.colorScheme.surface,
          title: Text(context.loc.packagePageTitle),
        ),
        body: BlocBuilder<PackageDetailsCubit, PackageDetailsState>(
          builder: (context, state) => AppLayout(
            compactGutter: state is PackageDetailsLoaded
                ? AppStyles.pageInset
                : 0,
            child: switch (state) {
              PackageDetailsLoading() => const Loading(),
              PackageDetailsFailed() => Center(
                child: SingleChildScrollView(
                  child: ErrorCard(
                    error: context.loc.error,
                    onPress: () => context.pop(),
                    label: context.loc.goBack,
                  ),
                ),
              ),
              PackageDetailsLoaded(:final details) => PackageDetailsContent(
                packageName: packageName,
                packageVersion:
                    packageVersion ??
                    details.version ??
                    context.loc.notavailable,
                packageDescription:
                    packageDescription ?? details.description ?? '',
                details: details,
              ),
            },
          ),
        ),
      ),
    );
  }
}
