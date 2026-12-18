import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/core/di/service_locator.dart';
import 'package:pokedex/core/router/app_routes.dart';
import 'package:pokedex/core/widgets/empty_view.dart';
import 'package:pokedex/core/widgets/error_view.dart';
import 'package:pokedex/features/pokemon_list/presentation/bloc/pokemon_list_bloc.dart';
import 'package:pokedex/features/pokemon_list/presentation/widgets/pokemon_card.dart';

class PokemonListPage extends StatelessWidget {
  const PokemonListPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<PokemonListBloc>()..add(const PokemonListStarted()),
      child: const PokemonListView(),
    );
  }
}

class PokemonListView extends StatefulWidget {
  const PokemonListView({super.key});

  @override
  State<PokemonListView> createState() => _PokemonListViewState();
}

class _PokemonListViewState extends State<PokemonListView> {
  /// Start loading the next page this far before the end,
  /// so the user rarely sees the spinner.
  static const _loadMoreThreshold = 600.0;

  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final bloc = context.read<PokemonListBloc>();
    // After a failure, wait for the user to tap Retry instead of
    // firing a new request on every scroll tick.
    if (bloc.state.status == PokemonListStatus.failure) return;
    if (position.pixels >= position.maxScrollExtent - _loadMoreThreshold) {
      bloc.add(const PokemonListNextPageRequested());
    }
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<PokemonListBloc>()
      ..add(const PokemonListRefreshed());
    await bloc.stream.firstWhere(
      (state) => state.status != PokemonListStatus.loading,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pokédex')),
      body: BlocBuilder<PokemonListBloc, PokemonListState>(
        builder: (context, state) {
          if (state.items.isEmpty) {
            return switch (state.status) {
              PokemonListStatus.failure => ErrorView(
                message: state.failure?.message ?? 'Something went wrong.',
                onRetry: () => context.read<PokemonListBloc>().add(
                  const PokemonListStarted(),
                ),
              ),
              PokemonListStatus.success => const EmptyView(
                message: 'No Pokémon found.',
              ),
              _ => const Center(child: CircularProgressIndicator()),
            };
          }

          return RefreshIndicator(
            onRefresh: _onRefresh,
            child: CustomScrollView(
              controller: _scrollController,
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.all(12),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                    itemCount: state.items.length,
                    itemBuilder: (context, index) {
                      final pokemon = state.items[index];
                      return PokemonCard(
                        pokemon: pokemon,
                        onTap: () => context.push(
                          AppRoutes.pokemonDetail(pokemon.id),
                          extra: pokemon,
                        ),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(child: _ListFooter(state: state)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _ListFooter extends StatelessWidget {
  const _ListFooter({required this.state});

  final PokemonListState state;

  @override
  Widget build(BuildContext context) {
    final Widget child = switch (state.status) {
      PokemonListStatus.loading => const CircularProgressIndicator(),
      PokemonListStatus.failure => Column(
        children: [
          Text(state.failure?.message ?? 'Could not load more.'),
          TextButton(
            onPressed: () => context.read<PokemonListBloc>().add(
              const PokemonListNextPageRequested(),
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
      _ when !state.hasMore => const Text("That's all of them!"),
      _ => const SizedBox.shrink(),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      child: Center(child: child),
    );
  }
}
