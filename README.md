# Pokédex (Flutter)

[![CI](https://github.com/AlbertTech/pokedex/actions/workflows/ci.yml/badge.svg)](https://github.com/AlbertTech/pokedex/actions/workflows/ci.yml)

A Pokédex app built on the free [PokéAPI](https://pokeapi.co/), written to show production-style Flutter: Clean Architecture, BLoC, offline support, secure sign-in, notifications with deep links, and 120+ tests.

**[⬇ Download the Android APK](https://github.com/AlbertTech/pokedex/releases/latest)**

<p align="center">
  <img src="docs/screenshots/list.png" width="250" alt="Pokémon list with type chips">
  &nbsp;
  <img src="docs/screenshots/detail.png" width="250" alt="Charizard detail screen with base stats and evolution chain">
  &nbsp;
  <img src="docs/screenshots/favorites.png" width="250" alt="Favorites tab">
</p>

## Features

- **Pokémon list** with infinite scroll, pull to refresh, and loading / empty / error / retry states
- **Search** by name or Pokédex number (debounced), plus a filter for each of the 18 types
- **Detail screen** with a Hero animation, animated base stats and the evolution chain (branching chains too)
- **Favorites** saved on the device, with their own tab
- **Offline mode:** Pokémon and detail screens seen before still open without internet, with an offline banner
- **Dashboard** with charts (fl_chart): your team by type, your team's average stats, and all Pokémon by type
- **Pokémon of the day:** a daily notification at a time you pick; tapping it opens that Pokémon
- **Deep links:** `pokedex://app/pokedex/pokemon/25` opens Pikachu's page
- **Optional demo sign-in:** tokens in Keystore / Keychain, automatic token refresh, session restored on app start
- **Settings:** light / dark / system theme (remembered), clear offline data
- Bottom navigation that keeps each tab's state and scroll position

## Tech stack

| Area | Choice |
| --- | --- |
| State management | flutter_bloc (Bloc, Cubit, bloc_concurrency, stream_transform) |
| Architecture | Clean Architecture, feature-first (`data` / `domain` / `presentation`) |
| Dependency injection | get_it |
| Networking | dio |
| Errors | fpdart `Either<Failure, T>`; the UI never sees raw exceptions |
| Routing | go_router (`StatefulShellRoute` for tabs) |
| Local storage | Hive CE, behind a small `JsonStore` interface |
| Notifications | flutter_local_notifications (scheduled, with deep-link payloads) |
| Secure storage | flutter_secure_storage (Keystore / Keychain) for tokens |
| Charts | fl_chart |
| Images | cached_network_image |
| Testing | flutter_test, bloc_test, mocktail |
| CI | GitHub Actions: analyze and test on every push |

## Architecture

```mermaid
flowchart LR
  UI[Page / Widgets] --> B[Bloc / Cubit]
  B --> UC[Use case]
  UC --> R[Repository contract]
  RI[Repository implementation] -. implements .-> R
  RI --> RDS[Remote data source<br/>Dio]
  RI --> LDS[Local data source<br/>Hive / secure storage]
```

The domain layer has no Flutter, Dio or Hive imports. Repositories turn every error into a typed `Failure`, so a Bloc only ever handles success or a known failure. Each feature registers its own dependencies; only the `app` layer knows about all of them.

## Project structure

```
lib/
├── app/                  # app widget, DI setup, router and tab shell
├── core/                 # network, errors, storage, theme, widgets, utils
├── shared/               # PokemonSummary + card, used by the list and favorites
└── features/
    ├── pokemon_list/
    │   ├── data/         # Dio data source, JSON models, repository implementation
    │   ├── domain/       # entities, repository contract, use case
    │   └── presentation/ # Bloc, page, widgets
    ├── pokemon_detail/   # same three layers, with a Cubit
    ├── favorites/        # Hive-backed repository, app-wide Cubit
    ├── dashboard/        # charts; reuses the detail repository for team stats
    ├── auth/             # demo sign-in, secure session, token refresh interceptor
    ├── daily_pokemon/    # scheduled notifications that deep-link into the app
    └── settings/         # theme and offline data
```

## Offline and favorites

- Every page of Pokémon and every detail screen loaded online is saved on the device. When the network fails, the repository returns the saved copy instead of an error, and the list shows an "offline" banner. Past the end of what was saved, the normal error and Retry button come back.
- Favorites live only on the device, so they always work offline. One `FavoritesCubit` is provided above the router and follows the store, so the heart on the detail screen and the Favorites tab never disagree.
- Repositories depend on a `JsonStore` interface, not on Hive. Tests use an in-memory store; the Hive version has its own test against a real temporary box.

## Sign-in and token refresh

PokéAPI has no accounts, so the optional sign-in uses [DummyJSON](https://dummyjson.com/docs/auth)'s auth API (demo account `emilys` / `emilyspass`). Access tokens are requested with a 1-minute lifetime on purpose, so the refresh path runs often.

- Tokens are saved with flutter_secure_storage, never in Hive or shared preferences.
- An `AuthInterceptor` adds the token to each request. On a 401 it refreshes the token and retries the request once.
- **Single-flight refresh:** if several requests get a 401 at the same time, they all wait for one shared refresh call instead of each starting their own.
- Refresh and retries go through a client without the interceptor, so a failing refresh can't loop. If the refresh fails, the session is cleared and the user is signed out.
- On app start the saved user shows at once, then the profile is checked in the background; offline, the user stays signed in.

## Notifications and deep links

- **Pokémon of the day:** turn it on in Settings and pick a time. The app schedules the next 7 days at once and tops the schedule up every time it starts, so it keeps going without a server. Reminders survive a phone restart.
- **Which Pokémon:** a pure function of the date, so it's the same for everyone on a given day and doesn't repeat until all 1,025 have come up. The scheduling logic is plain Dart and fully unit tested.
- **Permission** is asked only when the user turns the reminder on (Android 13+ and iOS), and the screen explains if notifications are blocked.
- **Deep links:** tapping a notification opens that Pokémon whether the app was running or not. The same route works from outside the app:

  ```bash
  adb shell am start -a android.intent.action.VIEW -d "pokedex://app/pokedex/pokemon/25"
  ```

- Links are checked against an allow-list (`/pokedex/pokemon/<number>`) before navigating, so a notification payload can't open arbitrary screens.

## How it handles concurrency

- **Infinite scroll:** page requests use `droppable()`, so fast scrolling never loads the same page twice.
- **Search:** typing is debounced (300 ms) and an older search is cancelled when a newer one starts. Every result is checked against the current filter before it is shown, so a slow response can't overwrite a newer search.
- **Detail screen:** the Pokémon and its species are fetched in parallel; a missing species or evolution chain doesn't fail the screen.
- **Dashboard:** the 18 type counts load in parallel and are kept for the session. Team stats load every favorite in parallel (from the device when offline), leave out any that fail, and drop a result if the favorites changed while it was loading.
- **Search data:** PokéAPI has no search endpoint, so the full name list (about 1,300 entries) is fetched once, cached, and searched on the device. Type lists are cached the same way.

## Run it

Requires Flutter 3.44 or newer.

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter analyze
flutter test
```

Repositories, Blocs, Cubits, the token-refresh interceptor, JSON parsing, local storage and the reminder scheduling are covered by unit tests; the app shell, search, sign-in, dashboard and settings have widget tests. CI runs the analyzer and every test on each push.

---

Pokémon data from [PokéAPI](https://pokeapi.co/). Pokémon and Pokémon character names are trademarks of Nintendo, Creatures and Game Freak. This is a non-commercial portfolio project.
