import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

class LocalJsonStore {
  LocalJsonStore._(this._file);

  static const fileName = 'zentick.json';

  final File _file;

  static Future<LocalJsonStore?> open() async {
    if (Platform.environment['FLUTTER_TEST'] == 'true') return null;
    try {
      final directory = await getApplicationDocumentsDirectory().timeout(
        const Duration(seconds: 2),
      );
      return LocalJsonStore._(File('${directory.path}/$fileName'));
    } on MissingPluginException {
      return null;
    } on MissingPlatformDirectoryException {
      return null;
    } on FileSystemException {
      return null;
    } on UnsupportedError {
      return null;
    } on TimeoutException {
      return null;
    }
  }

  Future<String?> read() async {
    if (!await _file.exists()) return null;
    try {
      return await _file.readAsString();
    } on FileSystemException {
      return null;
    }
  }

  Future<bool> write(String source) async {
    return _writeFile(_file, source);
  }

  Future<bool> _writeFile(File file, String source) async {
    try {
      final temporaryFile = File('${file.path}.tmp');
      await temporaryFile.writeAsString(source, flush: true);
      if (await file.exists()) await file.delete();
      await temporaryFile.rename(file.path);
      return true;
    } on FileSystemException {
      return false;
    }
  }
}
