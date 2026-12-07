import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/features/home/domain/package_category.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/bloc/package_list_bloc.dart';

void main() {
  testWidgets(
    'category changes cancel stale pages and retry the selected category',
    (tester) async {
      final repository = _PendingRepository();
      final bloc = PackageListBloc.browse(repository)
        ..add(const PackageListStarted());
      addTearDown(bloc.close);
      await tester.pump();
      final original = repository.requests.single;
      bloc.add(const PackageCategoryChanged(PackageCategory.trending));
      await tester.pump();
      expect(original.cancellation.isCancelled, isTrue);
      final trending = repository.requests.last;
      expect(trending.query, '');
      expect(trending.category, PackageCategory.trending);
      expect(bloc.state.category, PackageCategory.trending);
      await tester.pump(const Duration(milliseconds: 500));
      expect(repository.requests, hasLength(2));
      trending.succeed('trending', hasMore: true);
      original.completion.complete(const PackageListFailure('stale'));
      await tester.pump();
      bloc.add(const PackageListNextPageRequested());
      await tester.pump();
      final stalePage = repository.requests.last;
      bloc.add(const PackageCategoryChanged(PackageCategory.topDart));
      await tester.pump();
      final dart = repository.requests.last;
      expect(stalePage.cancellation.isCancelled, isTrue);
      expect(dart.page, 1);
      expect(dart.query, '');
      stalePage.succeed('old page');
      dart.completion.complete(const PackageListFailure('offline'));
      await tester.pump();
      expect(bloc.state.category, PackageCategory.topDart);
      expect(bloc.state.packages, isEmpty);
      expect(bloc.state.error, 'offline');
      bloc.add(const PackageListRefreshRequested());
      await tester.pump();
      expect(repository.requests.last.category, PackageCategory.topDart);
      repository.requests.last.succeed('retried');
      await tester.pump();
      final count = repository.requests.length;
      bloc.add(const PackageCategoryChanged(PackageCategory.topDart));
      await tester.pump();
      expect(repository.requests, hasLength(count));
    },
  );

  testWidgets('rapid category A B A ignores stale successes and failures', (
    tester,
  ) async {
    final repository = _PendingRepository();
    final bloc = PackageListBloc.browse(repository)
      ..add(const PackageListStarted());
    await tester.pump();
    bloc.add(const PackageCategoryChanged(PackageCategory.trending));
    await tester.pump();
    bloc.add(const PackageCategoryChanged(PackageCategory.latest));
    await tester.pump();
    repository.requests[2].succeed('current');
    repository.requests[0].succeed('stale');
    repository.requests[1].completion.complete(
      const PackageListFailure('stale'),
    );
    await tester.pump();
    expect(bloc.state.category, PackageCategory.latest);
    expect(bloc.state.packages.single.name, 'current');
    expect(bloc.state.error, isNull);
    addTearDown(bloc.close);
  });

  testWidgets('initial load, duplicate pagination and refresh after failure', (
    tester,
  ) async {
    final repository = _PendingRepository();
    final bloc = PackageListBloc.browse(repository)
      ..add(const PackageListStarted());
    addTearDown(bloc.close);
    await tester.pump();

    expect(bloc.state.isLoading, isTrue);
    expect(repository.requests.single.query, '');
    expect(repository.requests.single.page, 1);
    repository.requests.single.succeed('first', hasMore: true);
    await tester.pump();

    bloc
      ..add(const PackageListNextPageRequested())
      ..add(const PackageListNextPageRequested());
    await tester.pump();
    expect(repository.requests, hasLength(2));
    expect(repository.requests.last.page, 2);
    expect(bloc.state.packages.single.name, 'first');
    repository.requests.last.completion.complete(
      const PackageListFailure('offline'),
    );
    await tester.pump();
    expect(bloc.state.error, 'offline');
    expect(bloc.state.continuation, _nextPage);
    expect(bloc.state.packages.single.name, 'first');

    bloc.add(const PackageListNextPageRequested());
    await tester.pump();
    expect(repository.requests.last.page, 2);
    repository.requests.last.succeed('retry', hasMore: true);
    await tester.pump();
    expect(bloc.state.hasMore, isFalse);

    bloc.add(const PackageListRefreshRequested());
    await tester.pump();
    expect(repository.requests.last.page, 1);
    expect(bloc.state.error, isNull);
    repository.requests.last.succeed('refreshed');
    await tester.pump();
    expect(bloc.state.packages.single.name, 'refreshed');
    expect(bloc.state.hasMore, isFalse);
  });

  testWidgets('a stale response cannot win during A to B to A debounce', (
    tester,
  ) async {
    final repository = _PendingRepository();
    final bloc = PackageListBloc.search(repository);
    addTearDown(bloc.close);

    bloc.add(const PackageQueryChanged(' alpha '));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 499));
    expect(repository.requests, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    final stale = repository.requests.single;
    expect(stale.query, 'alpha');

    bloc.add(const PackageQueryChanged('beta'));
    await tester.pump();
    expect(stale.cancellation.isCancelled, isTrue);
    stale.succeed('stale A');
    await tester.pump();
    expect(bloc.state.packages, isEmpty);

    bloc.add(const PackageQueryChanged('alpha'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(repository.requests.map((request) => request.query), [
      'alpha',
      'alpha',
    ]);
    repository.requests.last.completion.complete(
      PackageListPage(packages: const []),
    );
    await tester.pump();
    expect(bloc.state.query, 'alpha');
    expect(bloc.state.packages, isEmpty);
    expect(bloc.state.isLoading, isFalse);
  });

  testWidgets('clearing or refreshing invalidates a pending page', (
    tester,
  ) async {
    final repository = _PendingRepository();
    final bloc = PackageListBloc.search(repository);
    addTearDown(bloc.close);

    bloc.add(const PackageQueryChanged('search'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    repository.requests.single.succeed('match', hasMore: true);
    await tester.pump();
    bloc.add(const PackageListNextPageRequested());
    await tester.pump();
    final stalePage = repository.requests.last;

    bloc
      ..add(const PackageQueryChanged(''))
      ..add(const PackageListNextPageRequested());
    await tester.pump();
    expect(repository.requests, hasLength(2));
    await tester.pump(const Duration(milliseconds: 500));
    expect(stalePage.cancellation.isCancelled, isTrue);
    expect(bloc.state.query, '');
    expect(bloc.state.isLoading, isFalse);
    expect(bloc.state.packages, isEmpty);

    bloc.add(const PackageListRefreshRequested());
    await tester.pump();
    expect(repository.requests, hasLength(2));

    bloc.add(const PackageQueryChanged('again'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final current = repository.requests.last;
    current.completion.complete(const PackageListFailure('offline'));
    await tester.pump();
    bloc.add(const PackageListRefreshRequested());
    await tester.pump();
    final retried = repository.requests.last;
    expect(retried.query, 'again');
    expect(retried.category, isNull);
    expect(retried.page, 1);
    retried.succeed('retried');
    stalePage.succeed('old results');
    await tester.pump();

    expect(bloc.state.query, 'again');
    expect(bloc.state.packages.single.name, 'retried');
    expect(bloc.state.error, isNull);
  });

  test('closing search cancels debounce and in-flight results', () async {
    final repository = _PendingRepository();
    final bloc = PackageListBloc.search(repository)
      ..add(const PackageQueryChanged('first'));
    final request = await repository.firstRequest.future;
    final closing = bloc.close();
    expect(request.cancellation.isCancelled, isTrue);
    request.succeed('late');
    await closing.timeout(const Duration(seconds: 2));
    expect(bloc.state.packages, isEmpty);

    final typing = PackageListBloc.search(repository)
      ..add(const PackageQueryChanged('pending'));
    await typing.stream.firstWhere((state) => state.isLoading);
    await typing.close().timeout(const Duration(seconds: 2));
    await Future<void>.delayed(const Duration(milliseconds: 500));
    expect(repository.requests, hasLength(1));
  });
}

class _PendingRepository implements PackageRepository {
  final requests = <_Request>[];
  final firstRequest = Completer<_Request>();

  @override
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    PackageCategory? category = PackageCategory.latest,
    Uri? continuation,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata = false,
  }) {
    final page = int.parse(continuation?.queryParameters['page'] ?? '1');
    final request = _Request(searchQuery, page, cancellation!, category);
    requests.add(request);
    if (!firstRequest.isCompleted) firstRequest.complete(request);
    return request.completion.future;
  }
}

class _Request {
  _Request(this.query, this.page, this.cancellation, this.category);

  final String query;
  final PackageCategory? category;
  final int page;
  final PackageRequestCancellation cancellation;
  final completion = Completer<PackageListResult>();

  void succeed(String name, {bool hasMore = false}) {
    completion.complete(
      PackageListPage(
        packages: [PackageInfo(name: name, latestVersion: '1.0.0')],
        continuation: hasMore ? _nextPage : null,
      ),
    );
  }
}

final _nextPage = Uri.https('pub.dev', '/api/packages', {'page': '2'});
