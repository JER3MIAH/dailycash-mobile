import 'package:hive_flutter/hive_flutter.dart';

abstract final class CacheService {
  static const _boxName = 'cache';

  static Box<dynamic> get _box => Hive.box<dynamic>(_boxName);

  static void put(String key, dynamic data) => _box.put(key, data);

  static dynamic get(String key) {
    final value = _box.get(key);
    return value != null ? _deepCast(value) : null;
  }

  static Future<void> clear() => _box.clear();

  static String buildKey(String path, Map<String, dynamic>? params) {
    if (params == null || params.isEmpty) return path;
    final nonNull = {
      for (final e in params.entries)
        if (e.value != null) e.key: e.value,
    };
    if (nonNull.isEmpty) return path;
    final sorted = nonNull.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return '$path?${sorted.map((e) => '${e.key}=${e.value}').join('&')}';
  }

  // Hive returns Map<dynamic,dynamic> for nested maps. Deep-cast to match
  // the structure parsers expect (Map<String,dynamic> / List<dynamic>).
  static dynamic _deepCast(dynamic value) {
    if (value is Map) {
      return <String, dynamic>{
        for (final e in value.entries) e.key.toString(): _deepCast(e.value),
      };
    }
    if (value is List) {
      return [for (final item in value) _deepCast(item)];
    }
    return value;
  }
}
