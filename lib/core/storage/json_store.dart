import 'dart:convert';

import 'package:hive_ce/hive_ce.dart';
import 'package:pokedex/core/utils/json_map.dart';

/// A small key-value store of JSON objects.
///
/// Repositories depend on this interface, not on Hive, so tests can use
/// an in-memory version and the storage engine can change later.
abstract interface class JsonStore {
  JsonMap? read(String key);

  List<JsonMap> readAll();

  Future<void> write(String key, JsonMap value);

  Future<void> writeAll(Map<String, JsonMap> entries);

  Future<void> delete(String key);

  /// Deletes everything in this store.
  Future<void> clear();

  int get length;

  /// Fires after every write or delete.
  Stream<void> get changes;
}

/// Stores each value as a JSON string, so no Hive type adapters or code
/// generation are needed.
class HiveJsonStore implements JsonStore {
  const HiveJsonStore(this._box);

  final Box<String> _box;

  @override
  JsonMap? read(String key) {
    final raw = _box.get(key);
    return raw == null ? null : _decode(raw);
  }

  @override
  List<JsonMap> readAll() => _box.values.map(_decode).toList();

  @override
  Future<void> write(String key, JsonMap value) =>
      _box.put(key, jsonEncode(value));

  @override
  Future<void> writeAll(Map<String, JsonMap> entries) => _box.putAll({
    for (final entry in entries.entries) entry.key: jsonEncode(entry.value),
  });

  @override
  Future<void> delete(String key) => _box.delete(key);

  @override
  Future<void> clear() => _box.clear();

  @override
  int get length => _box.length;

  @override
  Stream<void> get changes => _box.watch().map<void>((_) {});

  static JsonMap _decode(String raw) => jsonDecode(raw) as JsonMap;
}
