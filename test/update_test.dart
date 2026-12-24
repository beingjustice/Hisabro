import 'dart:convert';
import 'dart:io';

import 'package:cryptography/dart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hisabro/core/theme/app_theme.dart';
import 'package:hisabro/features/update/update_provider.dart';
import 'package:hisabro/features/update/update_sheet.dart';
import 'package:hisabro/features/update/updater.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';

class _FakeUpdater implements Updater {
  _FakeUpdater(this.newest);

  int newest;
  bool offline = false;
  int downloads = 0;
  final installs = <String>[];

  @override
  Future<({int code, String name})> installed() async =>
      (code: 101, name: '1.0.1');
  @override
  Future<AppUpdate> latest() async => AppUpdate(
    code: newest,
    name: '1.0.${newest - 100}',
    size: 24000000,
    sha256: '',
  );
  @override
  Future<String> download(
    AppUpdate update,
    void Function(double) onProgress,
  ) async {
    downloads++;
    onProgress(0.5);
    if (offline) throw const SocketException('offline');
    return 'file';
  }

  @override
  Future<void> install(String path) async => installs.add(path);
}

void main() {
  Future<void> open(WidgetTester tester, Updater updater) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [updaterProvider.overrideWithValue(updater)],
        child: MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(body: UpdatePrompt(child: VersionTile())),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('offers a newer version and installs it', (tester) async {
    final updater = _FakeUpdater(105)..offline = true;
    await open(tester, updater);
    expect(find.text('New version available'), findsOneWidget);
    expect(find.textContaining('Version 1.0.5, 24 MB'), findsOneWidget);

    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not update'), findsOneWidget);
    expect(updater.installs, isEmpty);

    updater.offline = false;
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(updater.installs, ['file']);
    expect(find.textContaining('closes by itself'), findsOneWidget);
    // Refused at Android's question: the file is there already.
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(updater.installs, hasLength(2));
    expect(updater.downloads, 2);

    await tester.tap(find.text('Later'));
    await tester.pumpAndSettle();
    expect(find.text('New version available'), findsNothing);
    await tester.tap(find.text('Update to 1.0.5'));
    await tester.pumpAndSettle();
    expect(find.text('New version available'), findsOneWidget);
  });

  testWidgets('says nothing when this is the newest', (tester) async {
    await open(tester, _FakeUpdater(101));
    expect(find.text('New version available'), findsNothing);
    expect(find.text('1.0.1'), findsOneWidget);
  });

  test('only a complete file from GitHub is accepted', () async {
    final folder = await Directory.systemTemp.createTemp('hisabro-update');
    addTearDown(() => folder.delete(recursive: true));
    final apk = utf8.encode('the new app');
    final small = utf8.encode('for one processor');
    String sum(List<int> bytes) => [
      for (final b in const DartSha256().hashSync(bytes).bytes)
        b.toRadixString(16).padLeft(2, '0'),
    ].join();
    final hash = sum(apk);
    var processors = ['x86_64'];
    // "for one " is new, and "processor" comes from the installed file.
    final old = utf8.encode('processor of the old app');
    var patch = [
      ...utf8.encode('HSP1'),
      ...[1, 0, 0, 0, 8],
      ...utf8.encode('for one '),
      ...[0, 0, 0, 0, 0, 0, 0, 0, 9],
    ];
    final installed = File('${folder.path}/installed.apk')
      ..writeAsBytesSync(utf8.encode('from somewhere else'));
    var sent = apk;
    final updater = GitHubUpdater(
      MockClient(
        (request) async => switch (request.url.path) {
          '/beingjustice/Hisabro/releases/latest/download/version.json' =>
            http.Response(
              jsonEncode({
                'code': 105,
                'name': '1.0.5',
                'size': apk.length,
                'sha256': hash,
                'files': {
                  'arm64-v8a': {
                    'file': 'hisabro-arm64-v8a.apk',
                    'size': small.length,
                    'sha256': sum(small),
                    'patches': {
                      sum(old): {'file': 'a.patch', 'size': patch.length},
                    },
                  },
                },
              }),
              200,
            ),
          '/beingjustice/Hisabro/releases/download/v1.0.5/'
              'hisabro-arm64-v8a.apk' =>
            http.Response.bytes(small, 200),
          '/beingjustice/Hisabro/releases/download/v1.0.5/a.patch' =>
            http.Response.bytes(patch, 200),
          '/beingjustice/Hisabro/releases/download/v1.0.5/hisabro.apk' =>
            http.Response.bytes(sent, 200),
          _ => http.Response('', 404),
        },
      ),
      Directory('${folder.path}/update'),
      processors: () async => processors,
      source: () async => installed.path,
    );
    final update = await updater.latest();
    expect(update.code, 105);
    final steps = <double>[];
    final path = await updater.download(update, steps.add);
    expect(await File(path).readAsBytes(), apk);
    expect(steps.last, 1);

    // A phone only gets the part that is made for its processor.
    processors = ['arm64-v8a', 'armeabi-v7a'];
    final own = await updater.latest();
    expect(own.downloadSize, small.length);
    expect(
      await File(await updater.download(own, (_) {})).readAsBytes(),
      small,
    );

    // After an update from this app, only what is new is downloaded.
    installed.writeAsBytesSync(old);
    final next = await updater.latest();
    expect(next.downloadSize, patch.length);
    Future<List<int>> updated() async =>
        File(await updater.download(next, (_) {})).readAsBytes();
    expect(await updated(), small);
    // A bad patch is replaced by the complete file.
    patch = [...patch.take(patch.length - 1), 8];
    expect(await updated(), small);
    patch = [1, 2, 3];
    expect(await updated(), small);

    sent = utf8.encode('something else');
    await expectLater(
      updater.download(update, (_) {}),
      throwsA(isA<FormatException>()),
    );
    expect(File(path).existsSync(), isFalse);
  });
}
