# Pokédex (Flutter)

A Pokédex app built on the free [PokéAPI](https://pokeapi.co/), written to show production-style Flutter: Clean Architecture, BLoC, dependency injection, typed error handling and tests.

> 🚧 Work in progress. Features are added one at a time; see the roadmap below.

## Features

- ✅ Pokémon list with infinite scroll (20 per page), pull to refresh, loading / error / retry states
- ✅ Type chips colored by Pokémon type, cached artwork
- ✅ Bottom navigation with state kept per tab
- ✅ Detail screen: Hero animation, animated base stats, evolution chain (branching chains too)
- ✅ Search by name or Pokédex number (debounced), plus a filter for each of the 18 types
- ⏳ Favorites and offline cache (Hive)
- ⏳ Dashboard charts (fl_chart)
- ⏳ Push (FCM) and scheduled local notifications with deep links
- ⏳ Login demo with secure token storage and a refresh-token Dio interceptor

## Tech stack

| Area | Choice |
| --- | --- |
| State management | flutter_bloc (Bloc, Cubit, bloc_concurrency, stream_transform) |
| Architecture | Clean Architecture, feature-first (`data` / `domain` / `presentation`) |
| Dependency injection | get_it |
| Networking | dio |
| Errors | fpdart `Either<Failure, T>`; the UI never sees raw exceptions |
| Routing | go_router (`StatefulShellRoute` for tabs) |
| Images | cached_network_image |
| Testing | flutter_test, bloc_test, mocktail |

## Project structure

```
lib/
├── app/                  # app widget, DI setup, router and tab shell
├── core/                 # shared: network, errors, theme, widgets, utils
└── features/
    ├── pokemon_list/
    │   ├── data/         # Dio data source, JSON models, repository implementation
    │   ├── domain/       # entities, repository contract, use case
    │   └── presentation/ # Bloc, page, widgets
    └── pokemon_detail/   # same three layers, with a Cubit
```

## How it handles concurrency

- **Infinite scroll:** page requests use `droppable()`, so fast scrolling never loads the same page twice.
- **Search:** typing is debounced (300 ms) and an older search is cancelled when a newer one starts. Every result is checked against the current filter before it is shown, so a slow response can't overwrite a newer search.
- **Detail screen:** the Pokémon and its species are fetched in parallel; a missing species or evolution chain doesn't fail the screen.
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
