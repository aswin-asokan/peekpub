import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:trelza_peekpub/core/logging/app_logger.dart';
import 'package:trelza_peekpub/features/favorites/data/favorites_database.dart';
import 'package:trelza_peekpub/features/projects/data/project_sdk_service.dart';

import '../favorites/fake_log_store.dart';

void main() {
  test(
    'tracks bundled and standalone Dart separately and recovers stale data',
    () async {
      final database = FavoritesDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final logger = AppLogger(FakeLogStore());
      addTearDown(logger.flush);
      var flutterAvailable = true;
      final client = MockClient((request) async {
        if (request.url.path.endsWith('VERSION')) {
          return http.Response('{"version":"3.14.3"}', 200);
        }
        if (!flutterAvailable) return http.Response('', 503);
        return http.Response('''
        {"current_release":{"stable":"stable-hash"},"releases":[
          {"channel":"beta","hash":"beta-hash","version":"3.51.0-0.3.pre"},
          {"channel":"stable","hash":"stable-hash","version":"3.50.2",
           "dart_sdk_version":"3.14.2"}
        ]}
      ''', 200);
      });
      addTearDown(client.close);
      final service = ProjectSdkService(database, client, logger);
      Future<Map<String, ProjectSdkFeed>> feeds() async => {
        for (final row in await database.select(database.projectSdkFeeds).get())
          row.name: row,
      };
      await service.refresh();
      expect((await feeds())['flutter']?.bundledDart, '3.14.2');
      expect((await feeds())['dart']?.version, '3.14.3');
      flutterAvailable = false;
      await service.refresh(force: true);
      expect((await feeds())['flutter']?.stale, true);
      expect((await feeds())['flutter']?.version, '3.50.2');
      expect((await feeds())['dart']?.stale, false);
      flutterAvailable = true;
      await service.refresh(force: true);
      expect((await feeds())['flutter']?.stale, false);
    },
  );
}
