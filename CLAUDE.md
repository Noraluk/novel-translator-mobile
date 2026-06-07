# CLAUDE.md

Guidance for Claude Code when working in this repo. Always read [README.md](README.md) for the full architecture overview.

## Overview

Flutter novel reader app — streams chapter content via **SSE** while reading, uses **REST** for general data (browse / detail / auth).

- **Pattern:** Feature-based + Clean Architecture (`data` / `domain` / `presentation`)
- **State:** Riverpod (`flutter_riverpod`)
- **Router:** `go_router`
- **HTTP:** `dio` (REST), `http` (SSE via `StreamedResponse`)
- **Models:** `freezed` + `json_serializable`

## Structure

```
lib/
├── main.dart
├── app.dart
├── core/        # network (dio + sse), constants, errors — shared across features
├── features/    # auth, home, novel_detail, reader — each has data/domain/presentation
└── shared/      # shared widgets + router
```

See [README.md](README.md) for the full file-level layout.

## Coding rules

### Layering (Clean Architecture)
- **domain** depends on nothing but itself — no `dio`, `http`, JSON models, or Riverpod imports
- **data** implements the interfaces declared in `domain/repositories/`
- **presentation** calls usecases or providers — never datasources directly
- Data flow: `datasource → repository_impl → usecase → provider → widget`

### Feature boundaries
- A feature must not import from another feature's `presentation/` or `data/` — promote shared code to `shared/` or `core/`
- Domain entities may be reused across features when needed

### REST vs SSE
- REST: use the single Dio instance from `core/network/api_client.dart` — endpoints live in `core/constants/api_endpoints.dart`
- SSE: use the `core/network/sse_client.dart` wrapper — repositories return `Stream<ChapterChunk>`, providers are `StreamProvider`
- The `reader` feature is **separate** from `novel_detail` because their lifecycle/state differ (connect/disconnect, error recovery, streaming buffer) — do not merge them

### Models
- Use `freezed` + `json_serializable` for data models (in `data/models/`)
- Domain entities (`domain/entities/`) are plain/freezed classes with no `fromJson` — convert from models inside `repository_impl`
- Run `dart run build_runner build --delete-conflicting-outputs` after editing any `@freezed` or `@JsonSerializable` file

### Error handling
- Throw `AppException` (from `core/errors/app_exception.dart`) out of the data layer
- Usecases/repositories propagate exceptions without catching
- Presentation handles error state through Riverpod's `AsyncValue`

## Common commands

```bash
flutter pub get
flutter run
flutter analyze
flutter test
dart run build_runner build --delete-conflicting-outputs   # after editing freezed/json models
dart run build_runner watch --delete-conflicting-outputs   # watch mode during dev
```

## Adding a new feature

1. Create `features/<name>/` with `data/`, `domain/`, `presentation/`
2. Start with `domain/entities/` and `domain/repositories/` (interface) — design the contract first
3. Implement `data/datasources/` + `data/models/` + `data/repositories/<...>_impl.dart`
4. Write usecases in `domain/usecases/`
5. Expose via Riverpod providers in `presentation/providers/`
6. Build UI in `presentation/screens/` + `presentation/widgets/`
7. Register the route in `shared/router/app_router.dart`
