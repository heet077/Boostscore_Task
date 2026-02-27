# BoostScore — Credit Score Dashboard (Flutter)

A production-ready fintech mobile application built with Flutter, demonstrating clean architecture, secure authentication, and a pixel-perfect credit score dashboard.

## 🏗 Architecture Overview

The app follows **feature-first clean architecture** with strict separation of concerns:

```
UI → Provider → Repository → API Client
```

**No business logic resides in UI widgets.** All state management flows through Riverpod providers, which delegate data operations to repositories.

### Folder Structure

```
lib/
├── core/                    # Shared infrastructure
│   ├── constants/           # AppColors, AppTextStyles, AppSpacing
│   ├── theme/               # Dark theme configuration
│   ├── router/              # GoRouter with auth-aware redirects
│   └── network/             # Dio client with auth interceptor
├── auth/                    # Authentication feature
│   ├── data/
│   │   ├── models/          # AuthState (status enum + data)
│   │   └── repository/      # Mock OTP send/verify, secure storage
│   ├── auth_providers.dart  # Riverpod StateNotifier + derived providers
│   └── ui/                  # LoginScreen, OtpScreen
├── dashboard/               # Dashboard feature
│   ├── data/
│   │   ├── models/          # DashboardData model
│   │   └── repository/      # Mock dashboard data repository
│   ├── providers/           # AsyncNotifier for loading/data/error
│   └── ui/                  # DashboardScreen + widgets
│       └── widgets/         # CreditScoreGauge, ShimmerDashboard
├── shared/
│   └── widgets/             # AppButton, PillButton, InfoCard
└── main.dart                # Entry point with ProviderScope
```

## 🧠 State Management — Riverpod

**Why Riverpod?**
- Compile-time safety (no runtime errors from missing providers)
- Testable (providers can be overridden in tests)
- Fine-grained rebuilds (only affected widgets rebuild)
- `AsyncValue` provides built-in loading/error/data states — ideal for API calls

### Provider Architecture

| Provider | Type | Purpose |
|---|---|---|
| `authStateProvider` | `StateNotifier<AuthState>` | Manages authentication lifecycle |
| `isAuthenticatedProvider` | `Provider<bool>` | Derived bool for router redirects |
| `dashboardProvider` | `AsyncNotifier<DashboardData>` | Dashboard data with auto-state handling |
| `dioClientProvider` | `Provider<DioClient>` | HTTP client with interceptor |
| `secureStorageProvider` | `Provider<FlutterSecureStorage>` | Encrypted token storage |

## 🔐 Security Decisions

1. **Token Storage**: Uses `flutter_secure_storage` (AES encryption on Android via EncryptedSharedPreferences, Keychain on iOS)
2. **No Token Logging**: Auth token is never printed to console or logs
3. **Dio Auth Interceptor**: Automatically attaches `Authorization: Bearer <token>` to all requests
4. **Global 401 Handler**: Any 401 response clears the token and redirects to login
5. **Logout Cleanup**: Deletes token from secure storage and resets all state

## 📊 Credit Score Gauge

Built entirely with `CustomPainter` — no third-party gauge libraries.

- **180° arc** with `SweepGradient` (red → orange → yellow → green)
- **Dynamic tick marks** (30 ticks, major every 5th)
- **Pointer indicator** (triangle) calculated from score angle
- **Responsive sizing** via `LayoutBuilder` — works on phone and tablet
- **Score range**: 300–900 with configurable min/max

## 📱 Responsiveness

- Uses `MediaQuery.sizeOf(context)` and `LayoutBuilder`
- Tablet breakpoint: width > 600px
- Adapted: input field widths, spacing, gauge size, card layouts

## ⏳ UI States

All three states are implemented with `AnimatedSwitcher`:

| State | UI |
|---|---|
| Loading | Shimmer skeleton matching dashboard layout |
| Error | Error icon + message + Retry button |
| Empty | "No Report Yet" illustration + Check Again button |
| Data | Full dashboard with gauge and cards |

## ⚖️ Trade-offs

| Decision | Rationale |
|---|---|
| Mock APIs (not real HTTP) | Assignment scope — simulated with `Future.delayed` |
| `StateNotifier` for auth (not `AsyncNotifier`) | Auth has multiple intermediate states (otpSent) that map better to a custom state class |
| `AsyncNotifier` for dashboard | Dashboard is a simple fetch → perfect fit for `AsyncValue` |
| `google_fonts` for Inter | Premium typography without bundling font files |
| No DI framework (e.g., injectable) | Riverpod providers handle DI natively |

## 🚀 Setup Steps

```bash
# 1. Clone the repository
git clone <repo-url>
cd boostscore

# 2. Install dependencies
flutter pub get

# 3. Run the app
flutter run

# 4. Run static analysis
flutter analyze
```

### Requirements
- Flutter SDK ≥ 3.10.4
- Dart ≥ 3.10.4
- Android Studio / VS Code with Flutter extension

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `dio` | HTTP client |
| `flutter_secure_storage` | Encrypted token storage |
| `go_router` | Declarative routing |
| `shimmer` | Loading skeleton effects |
| `google_fonts` | Inter font family |
