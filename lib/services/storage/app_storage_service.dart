abstract class AppStorageService {
  Future<void> init();

  Future<void> saveString(String key, String value);
  Future<void> saveInt(String key, int value);
  Future<void> saveBool(String key, bool value);
  Future<void> saveDouble(String key, double value);

  String? getString(String key, {String? defaultValue});
  int? getInt(String key, {int? defaultValue});
  bool? getBool(String key, {bool? defaultValue});
  double? getDouble(String key, {double? defaultValue});

  Future<void> remove(String key);
  Future<void> clear();
}
