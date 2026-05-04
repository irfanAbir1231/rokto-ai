import 'package:mongo_dart/mongo_dart.dart';

import '../../config/app_config.dart';
import '../../config/logger.dart';
import '../../models/exceptions/app_exceptions.dart';
import 'app_storage_service.dart';

class MongoStorageService implements AppStorageService {
  MongoStorageService({
    String? connectionString,
    String? databaseName,
    String? collectionName,
  }) : _connectionString = connectionString ?? AppConfig.mongodbUri,
       _databaseName = databaseName ?? AppConfig.mongodbDatabaseName,
       _collectionName = collectionName ?? AppConfig.mongodbStorageCollection;

  final String _connectionString;
  final String _databaseName;
  final String _collectionName;
  final Map<String, Object?> _cache = {};

  Db? _db;
  DbCollection? _collection;
  bool _initialized = false;

  @override
  Future<void> init() async {
    if (_initialized) return;
    if (_connectionString.trim().isEmpty) {
      throw CacheException(
        message:
            'MongoDB connection string is missing. Start Flutter with --dart-define=MONGODB_URI=<your-uri>.',
      );
    }

    try {
      final db = await Db.create(_withDatabaseName(_connectionString));
      await db.open();
      _db = db;
      _collection = db.collection(_collectionName);
      await _hydrateCache();
      _initialized = true;
      AppLogger.info('MongoDB storage initialized', tag: 'Storage');
    } catch (e, st) {
      AppLogger.error(
        'Failed to initialize MongoDB storage',
        tag: 'Storage',
        error: e,
        stackTrace: st,
      );
      throw CacheException(
        message: 'Failed to initialize MongoDB storage',
        originalError: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> saveString(String key, String value) => _save(key, value);

  @override
  Future<void> saveInt(String key, int value) => _save(key, value);

  @override
  Future<void> saveBool(String key, bool value) => _save(key, value);

  @override
  Future<void> saveDouble(String key, double value) => _save(key, value);

  @override
  String? getString(String key, {String? defaultValue}) {
    _ensureInitialized();
    final value = _cache[key];
    return value is String ? value : defaultValue;
  }

  @override
  int? getInt(String key, {int? defaultValue}) {
    _ensureInitialized();
    final value = _cache[key];
    if (value is int) return value;
    if (value is num) return value.toInt();
    return defaultValue;
  }

  @override
  bool? getBool(String key, {bool? defaultValue}) {
    _ensureInitialized();
    final value = _cache[key];
    return value is bool ? value : defaultValue;
  }

  @override
  double? getDouble(String key, {double? defaultValue}) {
    _ensureInitialized();
    final value = _cache[key];
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return defaultValue;
  }

  @override
  Future<void> remove(String key) async {
    _ensureInitialized();
    try {
      await _collection!.deleteOne(where.eq('key', key));
      _cache.remove(key);
      AppLogger.debug('Removed MongoDB storage key: $key', tag: 'Storage');
    } catch (e, st) {
      _throwStorageError('Failed to remove MongoDB storage key: $key', e, st);
    }
  }

  @override
  Future<void> clear() async {
    _ensureInitialized();
    try {
      await _collection!.deleteMany({});
      _cache.clear();
      AppLogger.info('Cleared MongoDB storage collection', tag: 'Storage');
    } catch (e, st) {
      _throwStorageError('Failed to clear MongoDB storage', e, st);
    }
  }

  Future<void> close() async {
    await _db?.close();
    _initialized = false;
  }

  Future<void> _save(String key, Object value) async {
    _ensureInitialized();
    try {
      await _collection!.updateOne(
        where.eq('key', key),
        modify
            .set('key', key)
            .set('value', value)
            .set('updatedAt', DateTime.now().toUtc()),
        upsert: true,
      );
      _cache[key] = value;
      AppLogger.debug('Saved MongoDB storage key: $key', tag: 'Storage');
    } catch (e, st) {
      _throwStorageError('Failed to save MongoDB storage key: $key', e, st);
    }
  }

  Future<void> _hydrateCache() async {
    final collection = _collection!;
    final documents = await collection.find().toList();
    _cache
      ..clear()
      ..addEntries(
        documents
            .where((doc) => doc['key'] is String)
            .map((doc) => MapEntry(doc['key'] as String, doc['value'])),
      );
  }

  void _ensureInitialized() {
    if (!_initialized) {
      throw CacheException(message: 'MongoDB storage is not initialized');
    }
  }

  Never _throwStorageError(
    String message,
    Object error,
    StackTrace stackTrace,
  ) {
    AppLogger.error(
      message,
      tag: 'Storage',
      error: error,
      stackTrace: stackTrace,
    );
    throw CacheException(
      message: message,
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  String _withDatabaseName(String rawConnectionString) {
    final trimmed = rawConnectionString.trim();
    final queryStart = trimmed.indexOf('?');
    final base = queryStart == -1 ? trimmed : trimmed.substring(0, queryStart);
    final query = queryStart == -1 ? '' : trimmed.substring(queryStart);
    final slashAfterHost = base.indexOf('/', base.indexOf('://') + 3);

    if (slashAfterHost == -1 || slashAfterHost == base.length - 1) {
      return '${base.endsWith('/') ? base : '$base/'}$_databaseName$query';
    }

    return trimmed;
  }
}
