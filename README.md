# Pokédex (Flutter)

A Pokédex app built on the free [PokéAPI](https://pokeapi.co/), written to show production-style Flutter: Clean Architecture, BLoC, dependency injection, typed error handling and tests.

> 🚧 Work in progress. Features are added one at a time; see the roadmap below.

## Features

- ✅ Pokémon list with infinite scroll (20 per page), pull to refresh, loading / error / retry states
- ✅ Type chips colored by Pokémon type, cached artwork
- ✅ Bottom navigation with state kept per tab
- ✅ Detail screen: Hero animation, animated base stats, evolution chain (branching chains too)
- ✅ Search by name or Pokédex number (debounced), plus a filter for each of the 18 types
- ✅ Favorites saved on the device (heart on the detail screen, Favorites tab, newest first)
- ✅ Offline mode: Pokémon and detail screens seen before still open without internet, with an offline banner
- ✅ Dashboard with charts (fl_chart): your team by type, your team's average stats, and all Pokémon by type
- ✅ Settings: light / dark / system theme (remembered), and a button to clear offline data
- ✅ Optional demo sign-in (DummyJSON auth API): tokens in Keystore / Keychain, automatic token refresh, session restored on app start
- ⏳ Push (FCM) and scheduled local notifications with deep links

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
| Secure storage | flutter_secure_storage (Keystore / Keychain) for tokens |
| Charts | fl_chart |
| Images | cached_network_image |
| Testing | flutter_test, bloc_test, mocktail |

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

## How it handles concurrency

- **Infinite scroll:** page requests use `droppable()`, so fast scrolling never loads the same page twice.
- **Search:** typing is debounced (300 ms) and an older search is cancelled when a newer one starts. Every result is checked against the current filter before it is shown, so a slow response can't overwrite a newer search.
- **Detail screen:** the Pokémon and its species are fetched in parallel; a missing species or evolution chain doesn't fail the screen.
- **Dashboard:** the 18 type counts load in parallel and are kept for the session. Team stats load every favorite in parallel (from the device when offline), leave out any that fail, and drop a result if the favorites changed while it was loading.
- **Search data:** PokéAPI has no search endpoint, so the full name list (about 1,300 entries) is fetched once, cached, and searched on the device. Type lists are cached the same way.

## Run it

```bash
flutter pub get
flutter run
```

## Tests

```bash
flutter analyze
flutter test
```

Repositories, Blocs and JSON parsing are covered by unit tests; the app shell has widget tests.
