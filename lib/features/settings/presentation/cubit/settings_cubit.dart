import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pokedex/features/settings/domain/entities/app_theme_mode.dart';
import 'package:pokedex/features/settings/domain/repositories/settings_repository.dart';

part 'settings_state.dart';

/// Provided at the app root, because MaterialApp reads the theme from it.
class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(this._repository)
    : super(
        SettingsState(
          themeMode: _repository.themeMode,
          offlinePokemonCount: _repository.offlinePokemonCount,
        ),
      ) {
    _countSubscription = _repository.watchOfflinePokemonCount().listen(
      (count) => emit(state.copyWith(offlinePokemonCount: count)),
    );
  }

  final SettingsRepository _repository;
  late final StreamSubscription<int> _countSubscription;

  /// Applies the theme at once, then saves it.
  Future<void> setThemeMode(AppThemeMode mode) async {
    emit(state.copyWith(themeMode: mode));
    await _repository.saveThemeMode(mode);
  }

  Future<void> clearOfflineData() async {
    await _repository.clearOfflineData();
    emit(state.copyWith(offlinePokemonCount: 0));
  }

  @override
  Future<void> close() async {
    await _countSubscription.cancel();
    return super.close();
  }
}
