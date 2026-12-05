<div align="center">

<img src="assets/images/remontada_logo.png" alt="Remontada Logo" width="130" />

# REMONTADA

**Unified Sports Venue Discovery, Match Booking & Community Platform**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-%5E3.12-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Architecture](https://img.shields.io/badge/Architecture-Clean%20Architecture-16A34A)](#architecture)
[![State Management](https://img.shields.io/badge/State-Riverpod-7C5CFF)](https://riverpod.dev)
[![Backend](https://img.shields.io/badge/Backend-Firebase%20%2B%20Supabase-FFCA28?logo=firebase&logoColor=black)](#tech-stack)

</div>

---

## Overview

**Remontada** is a modern, scalable mobile and web sports-technology platform connecting **players**, **teams**, and **sports venue owners** in one unified ecosystem. Engineered with **Clean Architecture**, **Riverpod**, **GoRouter**, **Firebase**, and **Supabase**, the application delivers a responsive, bilingual (**Arabic RTL** & **English LTR**), and theme-adaptive (**Dark & Light**) experience.

---

## Key Features

- **Dynamic Server-Driven Onboarding**
  - Controlled remotely via the Remontada Admin Dashboard (`onboarding_configs/main` in Cloud Firestore) without requiring app store releases.
  - Supports parallax motion, localized copy (`ar` / `en`), custom visual assets, optional CTAs, and offline local caching.
- **Full Authentication & Role-Based Access**
  - Powered by **Firebase Authentication** (Email/Password, Google Sign-In, Password Reset) synchronized with Cloud Firestore `users` profiles (`player` and `owner` roles).
  - Reactive **GoRouter** route guards protecting authenticated flows.
- **Bilingual & Bidirectional UI (RTL / LTR)**
  - Native Arabic (`Cairo`) and English typography with automatic system locale detection and manual override.
- **Dark & Light Design System**
  - Semantic token-based theming (`AppTheme`, `AppColors`, `AppSpacing`, `AppRadius`) preserving Remontada's visual identity (`#16A34A` Primary Green, `#7C5CFF` Secondary Purple, `#FFC83D` Accent Gold).
- **Web Responsive & Debug Preview**
  - Built-in `DevicePreview` support scoped strictly to `kDebugMode && kIsWeb` for rapid multi-device QA.

---

## Architecture

The codebase follows a **feature-first Clean Architecture** pattern with strict separation between **Domain**, **Data**, and **Presentation** layers:

```mermaid
flowchart LR
    UI["Presentation Layer\n(Pages, Widgets, Riverpod Providers)"] --> Domain["Domain Layer\n(Entities, Repository Interfaces)"]
    Data["Data Layer\n(Firebase / Supabase / Local Datasources)"] --> Domain
    Bootstrap["App Bootstrap\n(DI, EnvironmentConfig, GoRouter)"] --> UI
    Bootstrap --> Data
```

### Project Structure

```text
lib/
├── app/                   # Root app widget, GoRouter provider, route definitions
├── bootstrap/             # AppBootstrap, DependencyInjection, EnvironmentConfig
├── config/
│   ├── localization/      # ARB / LocaleController / RTL-LTR configuration
│   ├── routing/           # Centralized GoRouter with auth guards
│   └── theme/             # Light & Dark themes, color tokens, spacing, radius
├── core/                  # Network clients, storage, geolocation, shared widgets
├── features/
│   ├── auth/              # Clean Architecture Firebase Auth & Firestore users
│   ├── home/              # Starter home & venue discovery entry
│   ├── onboarding/        # Dynamic Firestore-driven onboarding with parallax
│   └── splash/            # Animated splash with parallel backend initialization
├── l10n/                  # Generated localization files (ar / en)
└── shared/                # Reusable buttons, cards, and design-system components
```

---

## Tech Stack

| Layer | Technology |
|---|---|
| **Framework** | Flutter (Dart `^3.12.2`) |
| **State Management** | `flutter_riverpod` (`^2.6.1`) |
| **Navigation** | `go_router` (`^14.8.1`) |
| **Auth & Real-Time Config** | `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging` |
| **Transactional Backend & Storage** | `supabase_flutter` (`^2.18.3`), Edge Functions |
| **Networking & Caching** | `dio`, `cached_network_image`, `shared_preferences`, `flutter_secure_storage` |
| **Location Services** | `geolocator` |

---

## Getting Started

### Prerequisites

- Flutter SDK (`3.x` / Dart `^3.12.2`)
- Configured Firebase project (`firebase_options.dart`)
- Supabase project URL & public anon key

### Installation

```bash
git clone https://github.com/MahmoudAshraf19/remontada_app.git
cd remontada_app
flutter pub get
```

### Running Safely with Environment Variables

Never hardcode API keys or secrets in source files. Pass runtime configuration via `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your_supabase_anon_key
```

To run on **Web** with interactive `DevicePreview` enabled (automatically disabled in release builds):

```bash
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your_supabase_anon_key
```

---

## Quality & Testing

Run static analysis and unit/widget tests before submitting changes:

```bash
flutter analyze
flutter test
```

---

## Security Practices

- All sensitive credentials, keystores (`*.jks`, `*.keystore`), `.env` files, and service-account JSON files are excluded via `.gitignore`.
- Debug utilities such as `DevicePreview` are guarded behind `kDebugMode && kIsWeb` and stripped from release builds.
- Authenticated Edge Function calls attach verified Firebase ID tokens via `SupabaseFunctionClient`.

---

<div align="center">
  <sub>Built with engineering precision for the Remontada Sports Platform.</sub>
</div>
