import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

typedef SaveConfigWithFilePicker = Future<String?> Function(String source);
typedef ReadConfigWithFilePicker = Future<String?> Function();

class ConfigFileTransport {
  ConfigFileTransport({
    MethodChannel? channel,
    SaveConfigWithFilePicker? saveWithFilePicker,
    ReadConfigWithFilePicker? readWithFilePicker,
  }) : _channel = channel ?? const MethodChannel('qfliclock/config_file'),
       _saveWithFilePicker = saveWithFilePicker ?? _saveWithFilePickerDefault,
       _readWithFilePicker = readWithFilePicker ?? _readWithFilePickerDefault;

  final MethodChannel _channel;
  final SaveConfigWithFilePicker _saveWithFilePicker;
  final ReadConfigWithFilePicker _readWithFilePicker;

  Future<String?> exportConfig(String source) async {
    try {
      return await _channel.invokeMethod<String>('exportConfig', source);
    } on MissingPluginException {
      return _saveWithFilePicker(source);
    }
  }

  Future<String?> importConfig() async {
    try {
      return await _channel.invokeMethod<String>('importConfig');
    } on MissingPluginException {
      return _readWithFilePicker();
    }
  }

  static Future<String?> _saveWithFilePickerDefault(String source) {
    return FilePicker.saveFile(
      dialogTitle: '导出 ZenTick 配置',
      fileName: 'zentick-config.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
      bytes: Uint8List.fromList(utf8.encode(source)),
    );
  }

  static Future<String?> _readWithFilePickerDefault() async {
    final result = await FilePicker.pickFiles(
      dialogTitle: '导入 ZenTick 配置',
      type: FileType.custom,
      allowedExtensions: ['json'],
      withData: true,
    );
    if (result == null) return null;
    final bytes = result.files.single.bytes;
    if (bytes == null) throw const FormatException('无法读取配置文件内容');
    return utf8.decode(bytes);
  }
}
