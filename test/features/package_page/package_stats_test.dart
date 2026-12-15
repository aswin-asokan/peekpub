import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:trelza_peekpub/features/package_page/data/package_score_service.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_details_repository.dart';
import 'package:trelza_peekpub/features/package_page/domain/package_score.dart';
import 'package:trelza_peekpub/features/package_page/presentation/screens/package_page.dart';
import 'package:trelza_peekpub/features/package_page/presentation/widgets/package_stats.dart';
import 'package:trelza_peekpub/l10n/app_localizations.dart';

void main() {
  testWidgets(
    'one score request provides all stats and expires after two minutes',
    (tester) async {
      final calls = <Uri>[];
      final client = MockClient((request) async {
        calls.add(request.url);
        return http.Response(
          '{"likeCount":0,"downloadCount30Days":12345,"grantedPoints":130,"maxPoints":150}',
          200,
        );
      });
      addTearDown(client.close);
      final service = PackageScoreService(client);
      final first = service.fetch('a/b');
      final second = service.fetch('a/b');
      final result = await first;
      expect(result, (likes: 0, downloads: 12345, points: 130, maxPoints: 150));
      expect(await second, result);
      expect(await service.fetch('a/b'), result);
      expect(
        calls.single.toString(),
        'https://pub.dev/api/packages/a%2Fb/score',
      );
      await tester.pump(const Duration(minutes: 2));
      await service.fetch('a/b');
      expect(calls, hasLength(2));
    },
  );

  testWidgets('score cooldown, malformed responses and partial data', (
    tester,
  ) async {
    final replies = [
      http.Response('', 429, headers: {'retry-after': '30'}),
      http.Response('invalid', 200),
      http.Response(
        '{"likeCount":42,"downloadCount30Days":null,"grantedPoints":-1}',
        200,
      ),
    ];
    final client = MockClient((_) async => replies.removeAt(0));
    addTearDown(client.close);
    final service = PackageScoreService(client);
    expect(await service.fetch('one'), isNull);
    expect(await service.fetch('two'), isNull);
    expect(replies, hasLength(2));
    await tester.pump(const Duration(seconds: 30));
    expect(await service.fetch('two'), isNull);
    expect(await service.fetch('two'), (
      likes: 42,
      downloads: null,
      points: null,
      maxPoints: null,
    ));
  });

  testWidgets(
    'Package Info stays usable as stats load and adapts to narrow screens',
    (tester) async {
      final score = Completer<PackageScore?>();
      var calls = 0;
      await tester.pumpWidget(
        MultiRepositoryProvider(
          providers: [
            RepositoryProvider<PackageDetailsRepository>.value(
              value: _Details(),
            ),
            RepositoryProvider<FetchPackageScore>.value(
              value: (name, {bool refresh = false}) {
                calls++;
                return score.future;
              },
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const PackagePage(packageName: 'example'),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('example'), findsOneWidget);
      expect(find.text('Downloads (30 days)'), findsOneWidget);
      score.complete((
        downloads: 12345678,
        likes: 0,
        points: 120,
        maxPoints: 160,
      ));
      await tester.pumpAndSettle();
      expect(find.text('12,345,678'), findsOneWidget);
      expect(find.text('0'), findsOneWidget);
      expect(find.text('120/160'), findsOneWidget);
      final downloads = tester.getTopLeft(find.text('12,345,678'));
      final likes = tester.getTopLeft(find.text('0'));
      final points = tester.getTopLeft(find.text('120/160'));
      final center = tester.getCenter(find.byType(PackageStats)).dx;
      for (final text in ['0', 'Likes']) {
        expect(tester.getCenter(find.text(text)).dx, closeTo(center, 0.01));
        expect(
          tester.widget<Text>(find.text(text)).textAlign,
          TextAlign.center,
        );
      }
      for (final text in ['12,345,678', 'Downloads (30 days)']) {
        expect(tester.widget<Text>(find.text(text)).textAlign, TextAlign.start);
      }
      for (final text in ['120/160', 'Pub points']) {
        expect(tester.widget<Text>(find.text(text)).textAlign, TextAlign.end);
      }
      expect(likes.dy, downloads.dy);
      expect(points.dy, downloads.dy);
      await tester.binding.setSurfaceSize(const Size(320, 640));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(tester.takeException(), isNull);
    },
  );
}

class _Details implements PackageDetailsRepository {
  @override
  Future<PackageDetails?> fetchPackageInfo(
    String packageName, {
    bool refresh = false,
  }) async => PackageDetails(
    pubDevLink: 'https://pub.dev/packages/example',
    documentationLink: 'https://pub.dev/documentation/example',
    version: '1.0.0',
    platforms: const [],
  );
}
