// Drives the example's real Dart callbacks over the VM debug service.
// Usage: dart run tools/windowing_smoke.dart <VM-service-HTTP-URL>
import 'package:vm_service/vm_service_io.dart';

typedef Json = Map<String, dynamic>;

Future<void> main(List<String> args) async {
  final http = Uri.parse(args.single);
  final ws = http.replace(scheme: 'ws', path: '${http.path}ws');
  final vm = await vmServiceConnectUri(ws.toString());
  final isolate = (await vm.getVM()).isolates!
      .firstWhere((i) => i.name == 'main')
      .id!;
  final zone = await vm.createIdZone(
    isolate,
    'Ring',
    'ReuseExisting',
    capacity: 100000,
  );

  Future<Json> rpc(String method, [Json params = const {}]) async {
    final result = (await vm.callMethod(
      method,
      isolateId: isolate,
      args: {
        ...params,
        if (['getObject', 'getInstances', 'invoke'].contains(method))
          'idZoneId': zone.id,
      },
    )).json!;
    if (result['type'] == '@Error' ||
        result['type'] == 'Error' ||
        result['type'] == 'Sentinel') {
      throw StateError('$result');
    }
    return result;
  }

  Future<Json> obj(Json ref) => rpc('getObject', {'objectId': ref['id']});
  Future<Json> fields(Json ref) async => {
    for (final field in (await obj(ref))['fields'] ?? [])
      (field['decl']['name'] as String).split('@').first: field['value'],
  };
  final libs = (await rpc('getIsolate'))['libraries'] as List;
  Future<(List<Json>, Json)> instances(String suffix, String name) async {
    final lib =
        libs.firstWhere((l) => (l['uri'] as String).endsWith(suffix)) as Json;
    final cls =
        ((await obj(lib))['classes'] as List).firstWhere(
              (c) => c['name'] == name,
            )
            as Json;
    await rpc('getAllocationProfile', {'gc': true});
    final result = await rpc('getInstances', {
      'objectId': cls['id'],
      'limit': 100,
    });
    return ((result['instances'] as List).cast<Json>(), cls);
  }

  Future<Json> invoke(
    Json ref,
    String selector, [
    List<Json> arguments = const [],
  ]) => rpc('invoke', {
    'targetId': ref['id'],
    'selector': selector,
    'argumentIds': arguments.map((a) => a['id']).toList(),
  });
  final bindingRefs = await rpc('getInstances', {
    'objectId':
        (((await obj(
                  libs.firstWhere(
                        (l) =>
                            l['uri'] ==
                            'package:flutter/src/widgets/binding.dart',
                      )
                      as Json,
                ))['classes'])
                as List)
            .firstWhere((c) => c['name'] == 'WidgetsFlutterBinding')['id'],
    'limit': 1,
  });
  final binding = (bindingRefs['instances'] as List).single as Json;
  Future<void> waitFor(Future<bool> Function() check, String message) async {
    final timer = Stopwatch()..start();
    while (timer.elapsed < const Duration(seconds: 8)) {
      if (await check()) return;
      // Native satellites hide when the app deactivates. Pump scheduled tree
      // updates during a background debug test, like an integration-test pump.
      await invoke(binding, 'scheduleForcedFrame');
      await Future<void>.delayed(const Duration(milliseconds: 100));
    }
    throw StateError(message);
  }

  void check(bool value, Object message) {
    if (!value) throw StateError('$message');
  }

  try {
    final (hosts, hostClass) = await instances(
      'main_single_engine.dart',
      '_HostState',
    );
    check(hosts.length == 1, 'Expected one live host');
    final host = hosts.single;
    final privateKey = (hostClass['_vmName'] as String).substring(
      (hostClass['name'] as String).length,
    );
    Future<List<Json>> entries() async =>
        ((await obj((await fields(host))['_palettes']))['elements'] as List)
            .cast<Json>();
    Future<Json> controller(Json entry) async =>
        (await fields(entry))['controller'];
    Future<double> height(Json entry) async {
      final size = await invoke(await controller(entry), 'get:contentSize');
      return double.parse((await invoke(size, 'get:height'))['valueAsString']);
    }

    Future<int> attached() async {
      final (refs, _) = await instances(
        'effects_attachment.dart',
        'EffectsAttachment',
      );
      var count = 0;
      for (final ref in refs) {
        final props = await fields(ref);
        if (props['_attached']['valueAsString'] == 'true' &&
            props['_disposed']['valueAsString'] == 'false') {
          count++;
        }
      }
      return count;
    }

    Future<Json> button(String label) async {
      final (refs, _) = await instances('text_button.dart', 'TextButton');
      for (final ref in refs) {
        final props = await fields(ref);
        if (props['child']?['class']?['name'] == 'Text' &&
            (await fields(props['child']))['data']?['valueAsString'] == label) {
          return props['onPressed'];
        }
      }
      throw StateError('Button missing: $label');
    }

    Future<bool> counts(int n) async =>
        (await entries()).length == n && await attached() == n;

    await invoke(host, '_closePalettes$privateKey');
    await waitFor(() => counts(0), 'Initial cleanup failed');
    await invoke(host, '_openPalettes$privateKey');
    await waitFor(() => counts(2), 'Two windows/effects did not attach');
    await waitFor(() async {
      final sizes = <double>[];
      for (final entry in await entries()) {
        sizes.add(await height(entry));
      }
      return sizes.length == 2 && sizes.every((h) => h > 150 && h < 400);
    }, 'Content-sized windows did not settle');
    final initialHeight = await height((await entries()).first);
    print('PASS: two Flutter-owned satellites with independent native effects');

    final counter = (await fields(host))['counter'] as Json;
    await invoke(counter, 'set:value', [
      {'id': 'objects/int-23'},
    ]);
    final (counters, _) = await instances(
      'main_single_engine.dart',
      '_Counter',
    );
    check(counters.length == 3, 'Expected three counter widgets');
    for (final ref in counters) {
      final notifier = (await fields(ref))['value'] as Json;
      check(
        (await invoke(notifier, 'get:value'))['valueAsString'] == '23',
        'Counter not shared',
      );
    }
    print('PASS: host and both palettes share the same notifier');

    await invoke(await button('More content'), 'call');
    await waitFor(() async {
      final sizes = <double>[];
      for (final entry in await entries()) {
        sizes.add(await height(entry));
      }
      sizes.sort();
      return (sizes.first - initialHeight).abs() < 1 &&
          sizes.last > initialHeight + 50;
    }, 'Flutter shrinkWrap did not grow only one satellite');
    print(
      'PASS: Flutter shrinkWrap grows only the changed window; no size reporter or setSize call',
    );
    await invoke(await button('Less content'), 'call');
    await waitFor(() async {
      for (final entry in await entries()) {
        if ((await height(entry) - initialHeight).abs() >= 1) return false;
      }
      return true;
    }, 'Flutter shrinkWrap did not shrink after content removal');
    print('PASS: Flutter shrinkWrap shrinks again when content is removed');

    final (switches, _) = await instances(
      'switch_list_tile.dart',
      'SwitchListTile',
    );
    await invoke((await fields(switches.single))['onChanged'], 'call', [
      {'id': 'objects/bool-false'},
    ]);
    await waitFor(
      () async => (await fields(host))['blur']['valueAsString'] == 'false',
      'Effects did not update',
    );
    check(await attached() == 2, 'Effects update changed attachments');
    print('PASS: native effects update keeps both attachments alive');

    await invoke(await button('Close this palette'), 'call');
    await waitFor(
      () => counts(1),
      'Closing one window leaked effects or removed both',
    );
    print(
      'PASS: Flutter close removes one registry entry and effects attachment',
    );
    await invoke(host, '_openPalettes$privateKey');
    await waitFor(() => counts(2), 'Reopening failed');
    print('PASS: closed satellite reopens with new effects');

    await invoke(host, '_closePalettes$privateKey');
    try {
      await waitFor(() => counts(0), 'Closing both leaked effects');
    } catch (_) {
      print(
        'DEBUG remaining entries: ${(await entries()).length}; attachments: ${await attached()}',
      );
      for (final entry in await entries()) {
        print(
          'DEBUG controller ${(await invoke(await controller(entry), 'get:isDestroyed'))}',
        );
      }
      rethrow;
    }
    check(
      (await invoke(counter, 'get:value'))['valueAsString'] == '23',
      'Host state lost',
    );
    print('PASS: closing both satellites leaves host state alive');
    await invoke(host, '_openPalettes$privateKey');
    await waitFor(() => counts(2), 'Final reopen failed');
    print('PASS: demo restored with both satellites open');
  } finally {
    await vm.deleteIdZone(isolate, zone.id!);
    await vm.dispose();
  }
}
