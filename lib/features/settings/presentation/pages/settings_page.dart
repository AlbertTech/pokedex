import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/features/auth/presentation/widgets/account_tile.dart';
import 'package:pokedex/features/daily_pokemon/presentation/widgets/daily_pokemon_settings.dart';
import 'package:pokedex/features/settings/domain/entities/app_theme_mode.dart';
import 'package:pokedex/features/settings/presentation/cubit/settings_cubit.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SettingsCubit>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SectionTitle('Trainer account'),
          const AccountTile(),
          const _SectionTitle('Notifications'),
          const DailyPokemonSettings(),
          const _SectionTitle('Appearance'),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<AppThemeMode>(
              segments: const [
                ButtonSegment(
                  value: AppThemeMode.system,
                  icon: Icon(Icons.brightness_auto),
                  label: Text('System'),
                ),
                ButtonSegment(
                  value: AppThemeMode.light,
                  icon: Icon(Icons.light_mode),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: AppThemeMode.dark,
                  icon: Icon(Icons.dark_mode),
                  label: Text('Dark'),
                ),
              ],
              selected: {state.themeMode},
              onSelectionChanged: (selection) =>
                  context.read<SettingsCubit>().setThemeMode(selection.first),
            ),
          ),
          const _SectionTitle('Offline data'),
          ListTile(
            leading: const Icon(Icons.download_done),
            title: const Text('Saved for offline'),
            subtitle: Text(_offlineText(state.offlinePokemonCount)),
            trailing: TextButton(
              onPressed: state.offlinePokemonCount == 0
                  ? null
                  : () => _confirmClear(context),
              child: const Text('Clear'),
            ),
          ),
          const _SectionTitle('About'),
          const ListTile(
            leading: Icon(Icons.public),
            title: Text('Data from PokéAPI'),
            subtitle: Text('pokeapi.co: a free, open Pokémon API'),
          ),
          const AboutListTile(
            icon: Icon(Icons.info_outline),
            applicationName: 'Pokédex',
            applicationLegalese:
                'A non-commercial portfolio project. Pokémon and Pokémon '
                'character names are trademarks of Nintendo, Creatures and '
                'Game Freak.',
            child: Text('About and licenses'),
          ),
        ],
      ),
    );
  }

  static String _offlineText(int count) => switch (count) {
    0 => 'Nothing saved yet. Pokémon you open online are saved here.',
    1 => '1 Pokémon saved on this device. Favorites are kept.',
    _ => '$count Pokémon saved on this device. Favorites are kept.',
  };

  Future<void> _confirmClear(BuildContext context) async {
    // Read these before the await: the context may be gone afterwards.
    final cubit = context.read<SettingsCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear offline data?'),
        content: const Text(
          'Saved Pokémon pages and detail screens will be deleted. '
          'Your favorites are kept.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    await cubit.clearOfflineData();
    messenger.showSnackBar(
      const SnackBar(content: Text('Offline data cleared')),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }
}
