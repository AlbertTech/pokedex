import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/features/daily_pokemon/presentation/cubit/daily_pokemon_cubit.dart';

/// The "Pokémon of the day" rows on the Settings screen.
class DailyPokemonSettings extends StatelessWidget {
  const DailyPokemonSettings({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DailyPokemonCubit>().state;
    final settings = state.settings;
    final time = TimeOfDay(hour: settings.hour, minute: settings.minute);
    final timeText = MaterialLocalizations.of(context).formatTimeOfDay(time);

    return Column(
      children: [
        SwitchListTile(
          secondary: const Icon(Icons.notifications_outlined),
          title: const Text('Pokémon of the day'),
          subtitle: Text(
            state.permissionDenied
                ? 'Notifications are turned off for this app in system '
                      'settings.'
                : 'A daily reminder at $timeText. Tap it to open that '
                      'Pokémon.',
          ),
          value: settings.enabled,
          onChanged: (enabled) =>
              context.read<DailyPokemonCubit>().setEnabled(enabled: enabled),
        ),
        ListTile(
          leading: const Icon(Icons.schedule),
          title: const Text('Reminder time'),
          trailing: Text(timeText),
          onTap: () => _pickTime(context, time),
        ),
        ListTile(
          leading: const Icon(Icons.send_outlined),
          title: const Text('Send a test notification'),
          subtitle: const Text("Shows today's Pokémon now"),
          onTap: () => context.read<DailyPokemonCubit>().sendTest(),
        ),
      ],
    );
  }

  Future<void> _pickTime(BuildContext context, TimeOfDay current) async {
    final cubit = context.read<DailyPokemonCubit>();
    final picked = await showTimePicker(context: context, initialTime: current);
    if (picked == null) return;
    await cubit.setTime(hour: picked.hour, minute: picked.minute);
  }
}
