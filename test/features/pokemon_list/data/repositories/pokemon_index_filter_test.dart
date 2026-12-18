import 'package:flutter_test/flutter_test.dart';
import 'package:pokedex/features/pokemon_list/data/models/pokemon_page_model.dart';
import 'package:pokedex/features/pokemon_list/data/repositories/pokemon_index_filter.dart';

NamedResourceModel _entry(String name, int id) => NamedResourceModel(
  name: name,
  url: 'https://pokeapi.co/api/v2/pokemon/$id/',
);

void main() {
  final index = [
    _entry('bulbasaur', 1),
    _entry('ivysaur', 2),
    _entry('charmander', 4),
    _entry('pikachu', 25),
    _entry('sandshrew', 27),
    _entry('mr-mime', 122),
  ];

  List<String> names(List<NamedResourceModel> entries) =>
      entries.map((entry) => entry.name).toList();

  test('an empty query returns everything in order', () {
    expect(filterIndex(index, query: ''), index);
  });

  test('matches part of the name', () {
    expect(names(filterIndex(index, query: 'saur')), ['bulbasaur', 'ivysaur']);
  });

  test('names that start with the query come first', () {
    expect(names(filterIndex(index, query: 's')), [
      'sandshrew',
      'bulbasaur',
      'ivysaur',
    ]);
  });

  test('a number matches the Pokédex number exactly', () {
    expect(names(filterIndex(index, query: '25')), ['pikachu']);
    expect(names(filterIndex(index, query: '#025')), ['pikachu']);
    expect(filterIndex(index, query: '2500'), isEmpty);
  });

  test('a space matches a hyphen', () {
    expect(names(filterIndex(index, query: 'mr mime')), ['mr-mime']);
  });

  test('allowedIds keeps only those Pokemon', () {
    expect(names(filterIndex(index, query: '', allowedIds: {4, 25})), [
      'charmander',
      'pikachu',
    ]);
    expect(
      names(filterIndex(index, query: 'saur', allowedIds: {4, 25})),
      isEmpty,
    );
  });
}
