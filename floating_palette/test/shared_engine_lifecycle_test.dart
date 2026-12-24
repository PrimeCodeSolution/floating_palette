import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:floating_palette/src/backend/single_engine_backend.dart';
import 'package:floating_palette/src/runner/palette_runner.dart';
import 'package:floating_palette/src/testing/palette_test_host.dart';

class _Backend implements SingleEngineBackend {
  final views = <String>{};
  final operations = <String>[];

  @override
  Future<int> createPaletteView({
    required String id,
    required WidgetBuilder builder,
    Size? preferredSize,
    BoxConstraints? preferredConstraints,
    String? title,
  }) async {
    views.add(id);
    return views.length;
  }

  @override
  Future<void> destroyPaletteView(String id) async {
    operations.add('unmount:$id');
    views.remove(id);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PaletteTestHost host;
  late _Backend backend;

  setUp(() async {
    host = await PaletteTestHost.create();
    backend = _Backend();
    SingleEngineBackend.install(backend);
    for (final id in ['a', 'b']) {
      PaletteRegistry.register(id, (_) => const SizedBox());
    }
  });

  tearDown(() async {
    await host.dispose();
    SingleEngineBackend.install(null);
    PaletteRegistry.clear();
  });

  test(
    'two palettes register views without requesting engine creation',
    () async {
      await host.createController('a').warmUp();
      await host.createController('b').warmUp();
      expect(backend.views, {'a', 'b'});
      expect(host.mock.callCount('window', 'register'), 2);
      host.verifyNoCommand('window', 'create');
    },
  );

  test(
    'unmounts before native destruction and keeps the other palette',
    () async {
      final a = host.createController('a');
      await a.warmUp();
      await host.createController('b').warmUp();
      host.mock.onCommand((command) {
        if (command.command == 'destroy') {
          expect(backend.operations, ['unmount:a']);
        }
      });
      await a.coolDown();
      expect(backend.views, {'b'});
      expect(a.isWarm, isFalse);
    },
  );

  test(
    'registration failure rolls back its view and leaves warmup retryable',
    () async {
      final controller = host.createController('a');
      final removeListener = host.mock.onCommand((command) {
        if (command.command == 'register') {
          throw StateError('registration failed');
        }
      });
      await expectLater(controller.warmUp(), throwsStateError);
      expect(controller.isWarm, isFalse);
      expect(backend.views, isEmpty);
      removeListener();
      await controller.warmUp();
      expect(controller.isWarm, isTrue);
    },
  );
}
