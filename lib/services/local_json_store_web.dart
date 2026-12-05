import 'package:shared_preferences/shared_preferences.dart';

class LocalJsonStore {
  LocalJsonStore._(this._preferences);

  static const fileName = 'zentick.json';

  final SharedPreferences _preferences;

  static Future<LocalJsonStore?> open() async {
    try {
      return LocalJsonStore._(await SharedPreferences.getInstance());
    } on Object {
      return null;
    }
  }

  Future<String?> read() async => _preferences.getString(fileName);

  Future<bool> write(String source) => _preferences.setString(fileName, source);

}
