import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:qfliclock/services/app_controller.dart';
import 'package:qfliclock/services/config_file_transport.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('uses native export result when the channel is implemented', () async {
    const channel = MethodChannel('qfliclock/config_file_test_export');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => '/picked/config.json');
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });

    final transport = ConfigFileTransport(
      channel: channel,
      saveWithFilePicker: (_) async => fail('unexpected file picker fallback'),
    );

    expect(await transport.exportConfig('{}'), '/picked/config.json');
  });

  test('uses file picker only when the native channel is missing', () async {
    const channel = MethodChannel('qfliclock/config_file_test_fallback');
    String? savedSource;
    final transport = ConfigFileTransport(
      channel: channel,
      saveWithFilePicker: (source) async {
        savedSource = source;
        return '/picked/fallback.json';
      },
    );

    expect(await transport.exportConfig('{"ok":true}'), '/picked/fallback.json');
    expect(savedSource, '{"ok":true}');
  });

  test('returns the selected native import contents', () async {
    const channel = MethodChannel('qfliclock/config_file_test_import');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => '{"schemaVersion":1}');
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });
    final transport = ConfigFileTransport(
      channel: channel,
      readWithFilePicker: () async => fail('unexpected file picker fallback'),
    );

    expect(await transport.importConfig(), '{"schemaVersion":1}');
  });

  test('uses file picker for import only when the native channel is missing', () async {
    const channel = MethodChannel('qfliclock/config_file_test_import_fallback');
    final transport = ConfigFileTransport(
      channel: channel,
      readWithFilePicker: () async => '{"schemaVersion":1}',
    );

    expect(await transport.importConfig(), '{"schemaVersion":1}');
  });

  test('does not fall back when the native picker is canceled', () async {
    const channel = MethodChannel('qfliclock/config_file_test_cancel');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => null);
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });
    final transport = ConfigFileTransport(
      channel: channel,
      saveWithFilePicker: (_) async => fail('cancellation must not fall back'),
    );

    expect(await transport.exportConfig('{}'), isNull);
  });

  test('propagates native picker failures without invoking fallback', () async {
    const channel = MethodChannel('qfliclock/config_file_test_failure');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          throw PlatformException(code: 'PICKER_FAILED');
        });
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });
    final transport = ConfigFileTransport(
      channel: channel,
      saveWithFilePicker: (_) async => fail('failed native picker must propagate'),
    );

    await expectLater(
      transport.exportConfig('{}'),
      throwsA(isA<PlatformException>()),
    );
  });

  test('rejects invalid imported data before changing controller state', () async {
    SharedPreferences.setMockInitialValues({});
    const channel = MethodChannel('qfliclock/config_file_test_invalid_import');
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async => '{invalid');
    addTearDown(() {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, null);
    });
    final controller = await AppController.load(
      configFileTransport: ConfigFileTransport(channel: channel),
    );
    addTearDown(controller.dispose);
    controller.addTask('保留当前任务');
    final before = controller.tasks.map((task) => task.title).toList();

    await expectLater(controller.importConfig(), throwsFormatException);

    expect(controller.tasks.map((task) => task.title).toList(), before);
  });
}
