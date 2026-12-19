import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive_ce.dart';
import 'package:pokedex/core/storage/json_store.dart';

void main() {
  late Directory directory;
  late HiveJsonStore store;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('hive_json_store');
    Hive.init(directory.path);
    store = HiveJsonStore(await Hive.openBox<String>('test'));
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('writes, reads and deletes JSON objects', () async {
    await store.write('25', {
      'name': 'pikachu',
      'types': ['electric'],
    });

    expect(store.read('25'), {
      'name': 'pikachu',
      'types': ['electric'],
    });
    expect(store.read('1'), isNull);

    await store.delete('25');
    expect(store.read('25'), isNull);
  });

  test('writeAll saves every entry', () async {
    await store.writeAll({
      '1': {'name': 'bulbasaur'},
      '4': {'name': 'charmander'},
    });

    expect(
      store.readAll().map((json) => json['name']),
      unorderedEquals(['bulbasaur', 'charmander']),
    );
  });

  test('clear deletes everything and length counts entries', () async {
    await store.writeAll({
      '1': {'name': 'bulbasaur'},
      '4': {'name': 'charmander'},
    });
    expect(store.length, 2);

    await store.clear();

    expect(store.length, 0);
    expect(store.readAll(), isEmpty);
  });

  test('changes fires after a write', () async {
    final changed = expectLater(store.changes, emits(anything));

    await store.write('1', {'name': 'bulbasaur'});

    await changed;
  });
}
