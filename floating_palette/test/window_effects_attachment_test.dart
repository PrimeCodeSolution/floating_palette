import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:floating_palette/src/windowing/effects_attachment.dart';
import 'package:floating_palette/src/windowing/window_behavior.dart';
import 'package:floating_palette/src/windowing/window_effects.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('floating_palette/window_effects');
  final calls = <MethodCall>[];
  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
  });
  tearDown(
    () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null),
  );

  test(
    'updates retain identity; removing effects only detaches their token',
    () async {
      final attachment = EffectsAttachment(viewId: 7, windowHandle: 42);
      await attachment.update(const WindowEffects(blur: true));
      await attachment.update(const WindowEffects(clickThrough: true));
      await attachment.dispose();
      expect(calls.map((c) => c.method), ['apply', 'apply', 'detach']);
      final token = (calls.first.arguments as Map)['token'];
      expect(
        calls.every((c) => (c.arguments as Map)['token'] == token),
        isTrue,
      );
      expect((calls[1].arguments as Map)['clickThrough'], isTrue);
    },
  );

  test(
    'disposal waits for an in-flight apply then releases its attachment',
    () async {
      final applying = Completer<void>();
      final started = Completer<void>();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            calls.add(call);
            if (call.method == 'apply') {
              started.complete();
              await applying.future;
            }
            return null;
          });
      final attachment = EffectsAttachment(viewId: 7, windowHandle: 42);
      final update = attachment.update(const WindowEffects());
      await started.future;
      final dispose = attachment.dispose();
      applying.complete();
      await Future.wait([update, dispose]);
      expect(calls.map((c) => c.method), ['apply', 'detach']);
      await attachment.dispose();
      expect(calls.length, 2);
    },
  );

  test('independent surfaces never share attachment identity', () async {
    final a = EffectsAttachment(viewId: 7, windowHandle: 42);
    final b = EffectsAttachment(viewId: 8, windowHandle: 43);
    await a.update(const WindowEffects());
    await b.update(const WindowEffects());
    final bToken = (calls[1].arguments as Map)['token'];
    await a.dispose();
    expect((calls.last.arguments as Map)['token'], isNot(bToken));
    await b.update(const WindowEffects(blur: true));
    expect((calls.last.arguments as Map)['token'], bToken);
    await b.dispose();
  });

  test('platform failures propagate and a later update can retry', () async {
    var fail = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          if (fail) throw PlatformException(code: 'WINDOW_GONE');
          return null;
        });
    final attachment = EffectsAttachment(viewId: 7, windowHandle: 42);
    await expectLater(
      attachment.update(const WindowEffects()),
      throwsA(isA<PlatformException>()),
    );
    fail = false;
    await attachment.update(const WindowEffects());
    await attachment.dispose();
    expect(calls.map((c) => c.method), ['apply', 'apply', 'detach']);
  });

  test('behavior flags are forwarded alongside effects', () async {
    final attachment = EffectsAttachment(viewId: 7, windowHandle: 42);
    await attachment.update(
      const WindowEffects(blur: true),
      WindowBehavior.utility,
    );
    final args = calls.single.arguments as Map;
    expect(args['blur'], isTrue);
    expect(args['visibleWhenInactive'], isTrue);
    expect(args['allSpaces'], isTrue);
    expect(args['borderless'], isTrue);
    expect(args['detachFromParent'], isTrue);
    await attachment.dispose();
  });
}
