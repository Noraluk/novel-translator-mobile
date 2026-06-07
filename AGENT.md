# AGENT.md

Guide for AI coding agents working in this repo. See [README.md](README.md) for the full architecture and [CLAUDE.md](CLAUDE.md) for full conventions (same content).

## TL;DR

Flutter novel reader app: REST (Dio) for browse/detail/auth, **SSE** (http `StreamedResponse`) for the reader screen.
Stack: **Riverpod** + **go_router** + **freezed** + feature-based **Clean Architecture** (data/domain/presentation).

## Structure

```
lib/
├── main.dart
├── app.dart                 # MaterialApp + router
├── core/                    # network, constants, errors (shared infra)
│   └── network/             # api_client.dart (Dio), sse_client.dart, interceptors/
├── features/
│   ├── auth/
│   ├── home/                # browse novels (REST)
│   ├── novel_detail/        # detail + chapter list (REST)
│   └── reader/              # reader screen via SSE — separate from novel_detail
└── shared/                  # shared widgets + router/app_router.dart
```

Each feature must have full `data/`, `domain/`, `presentation/` layers.

## Data flow

**REST**
```
remote_datasource (Dio) → repository_impl → usecase → FutureProvider → widget
```

**SSE (reader)**
```
sse_datasource (StreamedResponse → yield chunk) → repository (Stream<ChapterChunk>)
  → usecase → StreamProvider → rebuild on every chunk
```

## Hard rules

1. **`domain` must not import infrastructure** — no `dio`, `http`, JSON, or Riverpod inside `domain/`
2. **`presentation` must not call datasources directly** — always go through usecase / provider
3. **No cross-feature imports** at the `data/` or `presentation/` level — promote shared code to `core/` or `shared/`
4. **`reader` stays separate from `novel_detail`** — different lifecycle (SSE connect/disconnect, buffer, error recovery)
5. **All REST endpoints** live in `core/constants/api_endpoints.dart` — no hardcoded URL strings inside datasources
6. **One Dio instance** from `core/network/api_client.dart` — register interceptors (auth, etc.) there

## Codegen

Uses `freezed` + `json_serializable`. Run build_runner after editing models:

```bash
dart run build_runner build --delete-conflicting-outputs
```

## Key commands

| Task | Command |
|---|---|
| Run app | `flutter run` |
| Analyze | `flutter analyze` |
| Test | `flutter test` |
| Install deps | `flutter pub get` |
| Codegen | `dart run build_runner build --delete-conflicting-outputs` |

## New feature checklist

1. Create `features/<name>/{data,domain,presentation}/` — all three layers
2. Start with `domain/entities/` + `domain/repositories/` (interface)
3. `data/`: datasource → model (freezed) → repository_impl
4. Usecases in `domain/usecases/`
5. `presentation/providers/` (Future/StreamProvider) → screens/widgets
6. Register the route in `shared/router/app_router.dart`
7. Errors → throw `AppException` from `core/errors/`
