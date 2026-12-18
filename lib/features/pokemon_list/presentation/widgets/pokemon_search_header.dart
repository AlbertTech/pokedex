import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/core/theme/pokemon_type_colors.dart';
import 'package:pokedex/core/utils/string_extensions.dart';
import 'package:pokedex/features/pokemon_list/presentation/bloc/pokemon_list_bloc.dart';

/// Search box and a row of type chips above the list.
class PokemonSearchHeader extends StatefulWidget {
  const PokemonSearchHeader({super.key});

  @override
  State<PokemonSearchHeader> createState() => _PokemonSearchHeaderState();
}

class _PokemonSearchHeaderState extends State<PokemonSearchHeader> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String value) {
    context.read<PokemonListBloc>().add(PokemonListQueryChanged(value));
  }

  void _clear() {
    _controller.clear();
    _onQueryChanged('');
  }

  @override
  Widget build(BuildContext context) {
    final selectedType = context.select(
      (PokemonListBloc bloc) => bloc.state.filter.type,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _controller,
            builder: (context, value, _) => TextField(
              controller: _controller,
              onChanged: _onQueryChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search by name or number',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: value.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        icon: const Icon(Icons.close),
                        onPressed: _clear,
                      ),
                filled: true,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: 52,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: PokemonTypeColors.types.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final type = PokemonTypeColors.types[index];
              return Center(
                child: _TypeFilterChip(
                  type: type,
                  selected: type == selectedType,
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _TypeFilterChip extends StatelessWidget {
  const _TypeFilterChip({required this.type, required this.selected});

  final String type;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final color = PokemonTypeColors.of(type);
    return FilterChip(
      label: Text(type.capitalized),
      selected: selected,
      showCheckmark: false,
      selectedColor: color,
      side: BorderSide(color: color),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      labelStyle: TextStyle(
        color: selected ? Colors.white : null,
        fontWeight: FontWeight.w600,
      ),
      // Tapping the selected chip again clears the type filter.
      onSelected: (_) => context.read<PokemonListBloc>().add(
        PokemonListTypeSelected(selected ? null : type),
      ),
    );
  }
}
