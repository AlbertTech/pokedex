# Pokédex (Flutter)

A Pokédex app built on the free [PokéAPI](https://pokeapi.co/), written to show production-style Flutter: Clean Architecture, BLoC, dependency injection, typed error handling and tests.

> 🚧 Work in progress. Features are added one at a time; see the roadmap below.

## Features

- ✅ Pokémon list with infinite scroll (20 per page), pull to refresh, loading / error / retry states
- ✅ Type chips colored by Pokémon type, cached artwork
- ✅ Bottom navigation with state kept per tab
- ⏳ Detail screen: Hero animation, base stats, evolution chain
- ⏳ Search with debounce and type filter
- ⏳ Favorites and offline cache (Hive)
- ⏳ Dashboard charts (fl_chart)
- ⏳ Push (FCM) and scheduled local notifications with deep links
- ⏳ Login demo with secure token storage and a refresh-token Dio interceptor

## Tech stack

| Area | Choice |
| --- | --- |
| State management | flutter_bloc (Bloc + bloc_concurrency) |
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
├── core/                 # shared: DI, network, errors, router, theme, widgets
└── features/
    └── pokemon_list/
        ├── data/         # Dio data source, JSON models, repository implementation
        ├── domain/       # entities, repository contract, use case
        └── presentation/ # Bloc, page, widgets
```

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
