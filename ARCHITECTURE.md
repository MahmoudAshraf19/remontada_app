# REMONTADA Architecture Guide

## Architectural Principles

REMONTADA follows **Clean Architecture** inside a **Feature-First** directory layout:

1. **Presentation Layer** (`presentation/pages`, `widgets`, `providers`, `controllers`)
   - Renders UI using `Theme.of(context)` and `context.l10n`.
   - Delegates business operations to Riverpod providers/notifiers and domain use cases.
   - Contains zero direct HTTP or storage calls.

2. **Domain Layer** (`domain/entities`, `repositories`, `usecases`)
   - Pure Dart business models, repository interfaces, and single-purpose use cases.
   - Must **never** import Flutter UI widgets, Dio, SharedPreferences, or concrete Data implementations.

3. **Data Layer** (`data/datasources`, `models`, `repositories`)
   - Implements Domain repository contracts.
   - Maps DTOs/JSON models to Domain entities and converts low-level exceptions via `ErrorHandler.mapToFailure`.

4. **Core & Config Infrastructure** (`core/`, `config/`, `shared/`, `bootstrap/`)
   - Cross-cutting concerns: networking (`ApiClient`), storage (`LocalStorage`, `SecureStorage`), error handling, responsive helpers, design system tokens, localization, and routing.

## Dependency Rules

```text
Presentation  --->  Domain  <---  Data
      \               ^            /
       \              |           /
        +---------> Core / Config / Shared
```

- **Dependency Inversion**: Domain defines `abstract interface class` repositories; Data provides implementations wired through Riverpod providers.
- **No Service Locators**: All dependencies are injected via Riverpod (`ProviderScope` overrides during bootstrap and tests).
- **Testability**: `DependencyInjection.initialize` and `createTestOverrides` allow swapping `LocalStorage`, `SecureStorage`, and `NotificationService` in unit and widget tests without platform channels.

## State Management & Navigation

- **Riverpod** (`flutter_riverpod` + `riverpod_annotation`) manages all reactive state and DI.
- **GoRouter** (`lib/config/routing/router_config.dart`) handles named routes, web URLs, route guards, and unknown-route fallbacks.
