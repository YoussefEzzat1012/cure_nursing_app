# Cure Nursing — Flutter Assessment

Mobile application for booking home-care nursing services, built for the CURE Engineering internship assessment.

## Tech Stack

- **Flutter 3.x / Dart**
- **Cubit** (flutter_bloc) — state management
- **Clean Architecture** — Presentation / Domain / Data layers
- **Dio** — HTTP client with auth interceptor, token refresh, and retry logic
- **get_it** — dependency injection
- **go_router** — navigation
- **flutter_secure_storage** — JWT persistence
- **Hive** — offline caching (ready to extend)

## Project Structure

```
lib/
├── core/
│   ├── di/           # get_it setup
│   ├── error/        # Failure types + Dio error mapper
│   ├── network/      # DioClient, interceptors, retry
│   ├── router/       # go_router config
│   └── theme/        # Material 3 theme
│
└── features/
    ├── auth/
    │   ├── data/       # UserModel, RemoteDataSource, RepoImpl
    │   ├── domain/     # User entity, AuthRepository interface, UseCases
    │   └── presentation/   # AuthCubit + Login/Register pages
    │
    ├── booking/
    │   ├── data/       # BookingModel, SlotModel, RemoteDataSource, RepoImpl
    │   ├── domain/     # Booking/Service/Slot entities, UseCases
    │   └── presentation/   # BookingCubit (state machine) + multi-step BookingPage
    │
    └── dashboard/
        ├── data/       # DashboardRemoteDataSource, RepoImpl
        ├── domain/     # DashboardData entity, GetDashboardUseCase
        └── presentation/   # DashboardCubit + DashboardPage
```

## Getting Started

```bash
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
flutter run
```

## Running Tests

```bash
flutter test
```

## Architecture Notes

**Why Cubit over full BLoC?**  
Events add ceremony for flows that don't need undo/replay. Cubit gives explicit method calls that read like plain Dart — easier to trace and test.

**State machine in BookingCubit**  
Each booking step is its own sealed state (`ServicesLoaded → SlotsLoaded → BookingReview → BookingConfirmed`). The UI just switches on the state — no boolean flags.

**Network layer**  
`DioClient` wires three interceptors in order:
1. `_AuthInterceptor` — attaches Bearer token; retries once after a silent refresh on 401  
2. `_RetryInterceptor` — up to 3 exponential back-off retries on connection/timeout errors  
3. `PrettyDioLogger` — dev-only request/response logging

**Error flow**  
`DioException` → `dioToFailure()` → domain `Failure` → Cubit error state → UI snackbar. No raw exceptions leak into the presentation layer.

## What's Wired Up

- [x] Registration & login with form validation
- [x] Secure token storage (FlutterSecureStorage)
- [x] Silent token refresh on 401
- [x] Multi-step booking flow (service → slot → review → confirm)
- [x] Dashboard with stats and booking history
- [x] Pull-to-refresh
- [x] Unit tests for AuthCubit (success, auth error, network error)
- [ ] Hive offline cache (structure ready, cache writes TBD)
- [ ] Firebase push notifications
- [ ] CI/CD pipeline (GitHub Actions yml TBD)
