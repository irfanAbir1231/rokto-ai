import 'package:shared_preferences/shared_preferences.dart';
import '../../config/logger.dart';
import '../../models/exceptions/app_exceptions.dart';
import 'app_storage_service.dart';

class LocalStorageService implements AppStorageService {
  late SharedPreferences _prefs;
  bool _initialized = false;

  @override
  Future<void> init() async {
    try {
      _prefs = await SharedPreferences.getInstance();
      _initialized = true;
      AppLogger.info('LocalStorage initialized', tag: 'Storage');
    } catch (e, st) {
      AppLogger.error(
        'Failed to initialize LocalStorage',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to initialize local storage',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> saveString(String key, String value) async {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      await _prefs.setString(key, value);
      AppLogger.debug('Saved string: $key', tag: 'Storage');
    } catch (e, st) {
      AppLogger.error(
        'Failed to save string: $key',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to save data',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> saveInt(String key, int value) async {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      await _prefs.setInt(key, value);
      AppLogger.debug('Saved int: $key', tag: 'Storage');
    } catch (e, st) {
      AppLogger.error(
        'Failed to save int: $key',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to save data',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> saveBool(String key, bool value) async {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      await _prefs.setBool(key, value);
      AppLogger.debug('Saved bool: $key', tag: 'Storage');
    } catch (e, st) {
      AppLogger.error(
        'Failed to save bool: $key',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to save data',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> saveDouble(String key, double value) async {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      await _prefs.setDouble(key, value);
      AppLogger.debug('Saved double: $key', tag: 'Storage');
    } catch (e, st) {
      AppLogger.error(
        'Failed to save double: $key',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to save data',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  String? getString(String key, {String? defaultValue}) {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      return _prefs.getString(key) ?? defaultValue;
    } catch (e, st) {
      AppLogger.error(
        'Failed to read string: $key',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to read data',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  int? getInt(String key, {int? defaultValue}) {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      return _prefs.getInt(key) ?? defaultValue;
    } catch (e, st) {
      AppLogger.error(
        'Failed to read int: $key',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to read data',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  bool? getBool(String key, {bool? defaultValue}) {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      return _prefs.getBool(key) ?? defaultValue;
    } catch (e, st) {
      AppLogger.error(
        'Failed to read bool: $key',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to read data',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  double? getDouble(String key, {double? defaultValue}) {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      return _prefs.getDouble(key) ?? defaultValue;
    } catch (e, st) {
      AppLogger.error(
        'Failed to read double: $key',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to read data',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> remove(String key) async {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      await _prefs.remove(key);
      AppLogger.debug('Removed key: $key', tag: 'Storage');
    } catch (e, st) {
      AppLogger.error(
        'Failed to remove key: $key',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to remove data',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> clear() async {
    if (!_initialized)
      throw CacheException(message: 'LocalStorage not initialized');
    try {
      await _prefs.clear();
      AppLogger.info('Cleared all storage', tag: 'Storage');
    } catch (e, st) {
      AppLogger.error(
        'Failed to clear storage',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to clear storage',
        originalError: e,
        stackTrace: st,
      );
    }
  }
}
