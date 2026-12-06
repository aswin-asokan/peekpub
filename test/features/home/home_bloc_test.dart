import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:trelza_peekpub/features/home/domain/package_info.dart';
import 'package:trelza_peekpub/features/home/domain/package_repository.dart';
import 'package:trelza_peekpub/features/home/presentation/bloc/home_bloc.dart';

void main() {
  testWidgets('initial load, duplicate pagination and refresh after failure', (
    tester,
  ) async {
    final repository = _PendingRepository();
    final bloc = HomeBloc(repository)..add(const HomeStarted());
    addTearDown(bloc.close);
    await tester.pump();

    expect(bloc.state.isLoading, isTrue);
    expect(repository.requests.single.query, '');
    expect(repository.requests.single.page, 1);
    repository.requests.single.succeed('first', hasMore: true);
    await tester.pump();

    bloc
      ..add(const HomeNextPageRequested())
      ..add(const HomeNextPageRequested());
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

    bloc.add(const HomeNextPageRequested());
    await tester.pump();
    expect(repository.requests.last.page, 2);
    repository.requests.last.succeed('retry', hasMore: true);
    await tester.pump();
    expect(bloc.state.hasMore, isFalse);

    bloc.add(const HomeRefreshRequested());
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
    final bloc = HomeBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const HomeQueryChanged(' A '));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 499));
    expect(repository.requests, isEmpty);
    await tester.pump(const Duration(milliseconds: 1));
    final stale = repository.requests.single;
    expect(stale.query, 'A');

    bloc.add(const HomeQueryChanged('B'));
    await tester.pump();
    expect(stale.cancellation.isCancelled, isTrue);
    stale.succeed('stale A');
    await tester.pump();
    expect(bloc.state.packages, isEmpty);

    bloc.add(const HomeQueryChanged('A'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(repository.requests.map((request) => request.query), ['A', 'A']);
    repository.requests.last.completion.complete(
      PackageListPage(packages: const []),
    );
    await tester.pump();
    expect(bloc.state.query, 'A');
    expect(bloc.state.packages, isEmpty);
    expect(bloc.state.isLoading, isFalse);
  });

  testWidgets('clearing or refreshing invalidates a pending page', (
    tester,
  ) async {
    final repository = _PendingRepository();
    final bloc = HomeBloc(repository);
    addTearDown(bloc.close);

    bloc.add(const HomeQueryChanged('search'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    repository.requests.single.succeed('match', hasMore: true);
    await tester.pump();
    bloc.add(const HomeNextPageRequested());
    await tester.pump();
    final stalePage = repository.requests.last;

    bloc
      ..add(const HomeQueryChanged(''))
      ..add(const HomeNextPageRequested());
    await tester.pump();
    expect(repository.requests, hasLength(2));
    await tester.pump(const Duration(milliseconds: 500));
    final staleBrowse = repository.requests.last;
    expect(staleBrowse.query, '');
    expect(stalePage.cancellation.isCancelled, isTrue);

    bloc.add(const HomeRefreshRequested());
    await tester.pump();
    final refreshed = repository.requests.last;
    expect(staleBrowse.cancellation.isCancelled, isTrue);
    expect(refreshed.page, 1);
    refreshed.succeed('latest');
    stalePage.succeed('old results');
    staleBrowse.completion.complete(const PackageListFailure('old error'));
    await tester.pump();

    expect(bloc.state.query, '');
    expect(bloc.state.packages.single.name, 'latest');
    expect(bloc.state.error, isNull);
  });

  test('closing cancels debounce and ignores an in-flight result', () async {
    final repository = _PendingRepository();
    final bloc = HomeBloc(repository)
      ..add(const HomeStarted())
      ..add(const HomeQueryChanged('pending'));
    await Future<void>.delayed(Duration.zero);

    await bloc.close().timeout(const Duration(seconds: 2));
    expect(repository.requests.single.cancellation.isCancelled, isTrue);
    repository.requests.single.succeed('late');
    await Future<void>.delayed(const Duration(milliseconds: 500));

    expect(repository.requests, hasLength(1));
    expect(bloc.state.packages, isEmpty);
  });
}

class _PendingRepository implements PackageRepository {
  final requests = <_Request>[];

  @override
  Future<PackageListResult> fetchPackages({
    required String searchQuery,
    Uri? continuation,
    PackageRequestCancellation? cancellation,
    bool refreshMetadata = false,
  }) {
    final page = int.parse(continuation?.queryParameters['page'] ?? '1');
    final request = _Request(searchQuery, page, cancellation!);
    requests.add(request);
    return request.completion.future;
  }
}

class _Request {
  _Request(this.query, this.page, this.cancellation);

  final String query;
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
