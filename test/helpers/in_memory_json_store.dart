import 'dart:async';
import 'dart:convert';

import 'package:pokedex/core/storage/json_store.dart';
import 'package:pokedex/core/utils/json_map.dart';

/// JsonStore for tests. Values go through jsonEncode/jsonDecode like the
/// real store, so a value that can't be saved fails here too.
class InMemoryJsonStore implements JsonStore {
  final _values = <String, String>{};
  final _changes = StreamController<void>.broadcast(sync: true);

  @override
  JsonMap? read(String key) {
    final raw = _values[key];
    return raw == null ? null : jsonDecode(raw) as JsonMap;
  }

  @override
  List<JsonMap> readAll() =>
      _values.values.map((raw) => jsonDecode(raw) as JsonMap).toList();

  @override
  Future<void> write(String key, JsonMap value) async {
    _values[key] = jsonEncode(value);
    _changes.add(null);
  }

  @override
  Future<void> writeAll(Map<String, JsonMap> entries) async {
    for (final entry in entries.entries) {
      _values[entry.key] = jsonEncode(entry.value);
    }
    _changes.add(null);
  }

  @override
  Future<void> delete(String key) async {
    _values.remove(key);
    _changes.add(null);
  }

  @override
  Future<void> clear() async {
    _values.clear();
    _changes.add(null);
  }

  @override
  int get length => _values.length;

  @override
  Stream<void> get changes => _changes.stream;
}
