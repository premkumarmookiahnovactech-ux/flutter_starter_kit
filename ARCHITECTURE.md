# Flutter Starter Kit — Architecture & Component Reference

A production-ready Flutter starter kit using **Clean Architecture**, **BLoC state management**, **GoRouter**, **GetIt DI**, and **EasyLocalization**. Passes `flutter analyze` with 0 issues.

---

## Table of Contents

1. [Project Structure](#1-project-structure)
2. [Architecture Overview](#2-architecture-overview)
3. [Dependencies](#3-dependencies)
4. [Core — Config](#4-core--config)
5. [Core — Error Handling](#5-core--error-handling)
6. [Core — Network](#6-core--network)
7. [Core — Storage](#7-core--storage)
8. [Core — Theme](#8-core--theme)
9. [Core — Routing](#9-core--routing)
10. [Core — Dependency Injection](#10-core--dependency-injection)
11. [Core — BLoC Base](#11-core--bloc-base)
12. [Core — Utils](#12-core--utils)
13. [Core — Widgets](#13-core--widgets)
14. [Feature: Auth](#14-feature-auth)
15. [Feature: Splash](#15-feature-splash)
16. [Feature: Home](#16-feature-home)
17. [Localization](#17-localization)
18. [Adding a New Feature](#18-adding-a-new-feature)
19. [Mock Credentials (Dev)](#19-mock-credentials-dev)

---

## 1. Project Structure

```
lib/
├── main.dart
├── core/
│   ├── bloc/           base_bloc.dart              — shared BLoC states/events
│   ├── config/         app_config.dart             — environment config
│   ├── di/             injection.dart              — GetIt setup
│   ├── error/          failures.dart, result.dart  — typed error handling
│   ├── network/        api_client.dart + interceptors
│   ├── router/         app_router.dart, app_routes.dart
│   ├── storage/        secure_storage_service.dart, preferences_service.dart
│   ├── theme/          app_colors, app_theme, app_theme_data, theme_cubit
│   ├── utils/          app_logger, responsive, extensions, validators
│   └── widgets/        buttons, inputs, feedback, dialogs, layout
└── features/
    ├── auth/
    │   ├── domain/     entities, repositories (contracts), use cases
    │   ├── data/       models, datasources, repository impl
    │   └── presentation/ bloc, pages
    ├── splash/
    │   └── presentation/ bloc, pages
    └── home/
        └── presentation/ pages

assets/
└── translations/
    ├── en.json
    └── ar.json
```

---

## 2. Architecture Overview

```
UI (Pages)
   │  BlocBuilder / BlocListener
   ▼
BLoC / Cubit
   │  calls use cases
   ▼
Use Cases (Domain)
   │  depends on repository contract
   ▼
Repository Interface (Domain)
   │  implemented by
   ▼
Repository Implementation (Data)
   │  calls
   ▼
Remote DataSource / Local Storage
```

**Rules:**
- Domain layer has **zero Flutter/framework imports** — pure Dart.
- Data layer depends on Domain but not vice versa.
- Presentation depends on Domain (use cases) only, never on Data directly.
- All async operations return `Result<T>` — never throw to the UI.

---

## 3. Dependencies

| Package | Purpose |
|---|---|
| `flutter_bloc` / `bloc` | State management |
| `equatable` | Value equality for states/events |
| `bloc_concurrency` | Event transformers (droppable, restartable) |
| `get_it` | Service locator / DI |
| `injectable` | Code-gen annotations for GetIt (optional use) |
| `dio` | HTTP client |
| `pretty_dio_logger` | Request/response logging in dev |
| `go_router` | Declarative routing with auth guard |
| `shared_preferences` | Non-sensitive key-value storage |
| `flutter_secure_storage` | Encrypted token storage |
| `flutter_screenutil` | Screen-size responsive utilities |
| `responsive_framework` | Breakpoint-based responsive layouts |
| `easy_localization` | i18n with JSON translation files |
| `logger` | Structured logging |
| `connectivity_plus` | Network connectivity detection |

---

## 4. Core — Config

**File:** `lib/core/config/app_config.dart`

Singleton that configures the app for a given environment. Call once in `main()`.

```dart
AppConfig.initialize(AppEnvironment.development);
// then anywhere:
AppConfig.instance.baseUrl
AppConfig.instance.enableLogging
AppConfig.instance.isDevelopment
```

| Environment | Base URL | Logging |
|---|---|---|
| `development` | `https://dev-api.example.com` | ✅ |
| `staging` | `https://staging-api.example.com` | ✅ |
| `production` | `https://api.example.com` | ❌ |

To switch environments, change the argument in `main.dart`:
```dart
AppConfig.initialize(AppEnvironment.production);
```

---

## 5. Core — Error Handling

### `failures.dart`

All errors are subtypes of `Failure`. Never throw raw exceptions to the UI.

| Class | When |
|---|---|
| `NetworkFailure` | No internet / timeout |
| `ServerFailure(message, statusCode)` | 4xx / 5xx responses |
| `UnauthorizedFailure` | 401 |
| `CacheFailure` | Local storage read/write error |
| `ValidationFailure(message)` | Input validation failed |
| `UnknownFailure` | Unexpected errors |

### `result.dart`

`Result<T>` is a sealed class — replaces throwing exceptions.

```dart
// Returning from a repo/datasource:
return Success(user);
return ResultFailure(ServerFailure('Invalid credentials', statusCode: 401));

// Consuming in BLoC:
result.fold(
  onSuccess: (data) => emit(SomeLoaded(data)),
  onFailure: (f)    => emit(SomeError(f.message)),
);

// Null-safe accessors:
result.dataOrNull     // T? — data if success
result.failureOrNull  // Failure? — failure if failed
result.isSuccess      // bool
result.isFailure      // bool
```

---

## 6. Core — Network

### `api_client.dart`

Wraps Dio with base config, timeouts (30s), and interceptors.

```dart
final apiClient = sl<ApiClient>();

await apiClient.get('/products', params: {'page': 1});
await apiClient.post('/orders', data: orderJson);
await apiClient.put('/users/1', data: updateJson);
await apiClient.delete('/cart/item/5');

// Raw Dio instance (for multipart, etc.):
apiClient.dio.fetch(requestOptions);
```

### `api_endpoints.dart`

Centralised string constants:
```dart
ApiEndpoints.login           // '/auth/login'
ApiEndpoints.register        // '/auth/register'
ApiEndpoints.forgotPassword  // '/auth/forgot-password'
ApiEndpoints.refreshToken    // '/auth/refresh'
ApiEndpoints.logout          // '/auth/logout'
```
Add new endpoints here as `static const String`.

### `api_response.dart`

Standard API wrapper — assumes `{ success, message, data }` envelope:
```dart
final response = ApiResponse.fromJson(json, (d) => UserModel.fromJson(d));
response.success  // bool
response.message  // String?
response.data     // T?
```

### Interceptors

| File | Behaviour |
|---|---|
| `auth_interceptor.dart` | Reads access token from `SecureStorageService` and injects `Authorization: Bearer <token>` header on every request |
| `error_interceptor.dart` | Catches `DioException`, maps it to the correct `Failure` subtype, and re-rejects — so the repo receives a typed failure, not a raw exception |

---

## 7. Core — Storage

### `SecureStorageService`

Encrypted key-value store (uses Android Keystore / iOS Keychain).

```dart
await storage.saveAccessToken(token);
await storage.saveRefreshToken(token);
final token = await storage.getAccessToken();   // String?
final refresh = await storage.getRefreshToken(); // String?
await storage.clearAll();  // call on logout
```

### `PreferencesService`

Non-sensitive `SharedPreferences` wrapper.

```dart
await prefs.saveThemeMode('dark');   // 'light' | 'dark' | 'system'
prefs.getThemeMode();                // String

await prefs.saveLocale('ar');
prefs.getLocale();                   // String

await prefs.saveRememberMe(value: true, email: 'user@example.com');
prefs.getRememberMe();               // bool
prefs.getSavedEmail();               // String?
```

---

## 8. Core — Theme

### `AppColors`

All colours are static constants in `app_colors.dart`.

| Token | Value |
|---|---|
| `AppColors.primary` | `#2563EB` (blue) |
| `AppColors.primaryDark` | `#1D4ED8` |
| `AppColors.primaryLight` | `#3B82F6` |
| `AppColors.secondary` | `#7C3AED` (purple) |
| `AppColors.success` | `#10B981` |
| `AppColors.warning` | `#F59E0B` |
| `AppColors.error` | `#EF4444` |
| `AppColors.grey50–900` | Full neutral scale |
| `AppColors.surfaceDark` | `#1E1E2E` |
| `AppColors.backgroundDark` | `#121218` |

### `AppTypography` / `AppSpacing` / `AppRadius` / `AppShadows`

Defined in `app_theme_data.dart`.

```dart
// Spacing (double)
AppSpacing.xs = 4   sm = 8   md = 16   lg = 24   xl = 32   xxl = 48   xxxl = 64

// Radius (double + BorderRadius)
AppRadius.sm_   // BorderRadius.all(Radius.circular(8))
AppRadius.md_   // BorderRadius.all(Radius.circular(12))
AppRadius.lg_   // BorderRadius.all(Radius.circular(16))
AppRadius.xl_   // BorderRadius.all(Radius.circular(24))
AppRadius.full  // 999

// Shadows (List<BoxShadow>)
AppShadows.sm / .md / .lg
```

### `AppTheme`

```dart
MaterialApp(
  theme: AppTheme.light,
  darkTheme: AppTheme.dark,
  themeMode: themeMode,   // from ThemeCubit
)
```

### `ThemeCubit`

Persists and restores theme mode via `PreferencesService`.

```dart
context.read<ThemeCubit>().toggle();              // light ↔ dark
context.read<ThemeCubit>().setTheme(ThemeMode.dark);
```

---

## 9. Core — Routing

### `AppRoutes`

```dart
AppRoutes.splash          // '/'
AppRoutes.login           // '/login'
AppRoutes.register        // '/register'
AppRoutes.forgotPassword  // '/forgot-password'
AppRoutes.otp             // '/otp'
AppRoutes.home            // '/home'
```

### `AppRouter`

GoRouter with auth guard. Created per-build to read current `AuthBloc` state.

**Auth guard logic:**
- If authenticated AND on an auth route (not splash) → redirect to `/home`
- Otherwise → allow navigation

**Navigating:**
```dart
context.go(AppRoutes.home);       // replace stack
context.push(AppRoutes.register); // push on stack
context.pop();                    // go back

// Pass extra data:
context.push(AppRoutes.otp, extra: {'email': 'user@example.com'});

// Receive in route builder:
final extra = state.extra as Map<String, dynamic>?;
OtpPage(email: extra?['email'] ?? '');
```

**Adding a new route:**
1. Add a constant to `AppRoutes`.
2. Add a `GoRoute` entry in `AppRouter.create()`.

---

## 10. Core — Dependency Injection

**File:** `lib/core/di/injection.dart`

Uses `GetIt`. Access the service locator via the global `sl` instance.

```dart
sl<ApiClient>()            // LazySingleton — created once on first access
sl<AuthBloc>()             // Factory — new instance each time
sl<ThemeCubit>()           // LazySingleton
```

**Registration order in `setupDependencies()`:**
```
External (SharedPreferences, FlutterSecureStorage)
  → Services (SecureStorageService, PreferencesService)
    → Network (ApiClient)
      → DataSources (AuthRemoteDataSource)
        → Repositories (AuthRepositoryImpl)
          → Use Cases (LoginUseCase, ...)
            → BLoCs (AuthBloc, SplashBloc)
              → Cubits (ThemeCubit)
```

**Adding a new dependency:**
```dart
sl.registerLazySingleton<MyService>(() => MyService(sl()));
sl.registerFactory(() => MyBloc(sl())); // BLoCs always use registerFactory
```

---

## 11. Core — BLoC Base

**File:** `lib/core/bloc/base_bloc.dart`

Reusable states for features that follow a simple loading/success/error cycle.

```dart
InitialState()        // before any action
LoadingState()        // while async work is running
SuccessState<T>(data) // typed success payload
FailureState(failure) // contains a Failure object
EmptyState()          // result was empty
```

Use these in simple feature BLoCs to avoid boilerplate:
```dart
class MyBloc extends Bloc<MyEvent, BaseState> {
  MyBloc() : super(const InitialState()) {
    on<FetchData>(_onFetch);
  }

  Future<void> _onFetch(FetchData event, Emitter<BaseState> emit) async {
    emit(const LoadingState());
    final result = await myUseCase();
    result.fold(
      onSuccess: (data) => emit(SuccessState(data)),
      onFailure: (f)    => emit(FailureState(f)),
    );
  }
}
```

---

## 12. Core — Utils

### `AppLogger`

Structured logger. Auto-disabled in production (`enableLogging: false`).

```dart
AppLogger.d('Debug info');
AppLogger.i('Navigated to home');
AppLogger.w('Token about to expire');
AppLogger.e('Login failed', error: exception, stackTrace: st);
```

### `AppValidators`

```dart
AppValidators.required(value, 'Email')    // 'Email is required' or null
AppValidators.email(value)                // validates regex
AppValidators.password(value)             // min 8 chars
AppValidators.phone(value)                // +? 8–15 digits
AppValidators.name(value)                 // min 2 chars
AppValidators.confirmPassword(value, original)
```

Use directly as the `validator` argument on any `TextFormField`.

### `app_extensions.dart`

**`ContextExtensions`** (on `BuildContext`):
```dart
context.theme          // ThemeData
context.textTheme      // TextTheme
context.colorScheme    // ColorScheme
context.screenWidth    // double
context.screenHeight   // double
context.isDarkMode     // bool
context.isMobile       // width < 600
context.isTablet       // 600 ≤ width < 1200
context.isDesktop      // width ≥ 1200
context.showSnackBar('Message', isError: true)
```

**`StringExtensions`** (on `String`):
```dart
'hello world'.capitalize  // 'Hello world'
'hello world'.titleCase   // 'Hello World'
'test@mail.com'.isValidEmail  // true
```

**`NumExtensions`** (on `num`):
```dart
19.99.toCurrency   // '$19.99'
5.isPositive       // true
```

### `responsive.dart`

```dart
// Widget that renders different layouts per breakpoint:
ResponsiveBuilder(
  mobile:  MobileLayout(),
  tablet:  TabletLayout(),    // optional
  desktop: DesktopLayout(),   // optional
)

// Constrain width for forms/cards:
ResponsiveContainer(
  maxWidth: 480,  // default
  child: myForm,
)

// Programmatic check:
final device = getDeviceType(context); // DeviceType.mobile | .tablet | .desktop
```

Breakpoints: mobile < 600, tablet < 1200, desktop ≥ 1200.

---

## 13. Core — Widgets

### Buttons (`lib/core/widgets/buttons/app_buttons.dart`)

| Widget | Usage |
|---|---|
| `PrimaryButton(label, onPressed, isLoading)` | Main CTA — full width, `AppColors.primary` background. Pass `isLoading: true` to show spinner and disable. |
| `SecondaryButton(label, onPressed)` | Secondary action — uses `secondaryContainer` colour. |
| `OutlineButton(label, onPressed)` | Outlined style — inherits `OutlinedButtonTheme`. |

```dart
PrimaryButton(
  label: 'Save',
  isLoading: state is LoadingState,
  onPressed: _onSave,
)
```

### Inputs (`lib/core/widgets/inputs/app_inputs.dart`)

| Widget | Key Props |
|---|---|
| `AppTextField` | `label`, `hint`, `controller`, `validator`, `keyboardType`, `prefixIcon`, `suffixIcon`, `onChanged`, `maxLines` |
| `PasswordField` | `label`, `controller`, `validator`, `onChanged` — has built-in show/hide toggle |
| `SearchField` | `hint`, `controller`, `onChanged` — search icon prefix |
| `OTPField` | `length` (default 6), `onCompleted(String otp)` — auto-focuses next box, validates digits only |

```dart
AppTextField(
  label: 'Email',
  controller: _emailController,
  keyboardType: TextInputType.emailAddress,
  validator: AppValidators.email,
  prefixIcon: const Icon(Icons.email_outlined),
)

OTPField(
  length: 6,
  onCompleted: (otp) => _submitOtp(otp),
)
```

### Feedback (`lib/core/widgets/feedback/feedback_widgets.dart`)

| Widget | Props |
|---|---|
| `AppLoader` | `color` — centered `CircularProgressIndicator` |
| `ErrorView` | `message`, `onRetry?` — icon + text + optional retry button |
| `EmptyView` | `message`, `icon` — for empty list states |
| `NoInternetView` | `onRetry?` — WiFi-off icon + retry |
| `SkeletonBox` | `width`, `height`, `borderRadius` — shimmer placeholder |

```dart
if (state is LoadingState) const AppLoader()
else if (state is FailureState) ErrorView(
  message: state.failure.message,
  onRetry: () => context.read<MyBloc>().add(const Retry()),
)
```

### Dialogs (`lib/core/widgets/dialogs/app_dialogs.dart`)

```dart
// Confirmation with callback:
ConfirmationDialog.show(
  context,
  title: 'Delete item',
  message: 'Are you sure?',
  onConfirm: () => _deleteItem(),
);

// Success / Error alerts:
AppDialog.showSuccess(context, message: 'Saved!');
AppDialog.showError(context, message: 'Something went wrong.', title: 'Oops');
```

### Layout (`lib/core/widgets/layout/app_scaffold.dart`)

`AppScaffold` wraps `Scaffold` + `SafeArea` + optional `AppBar`.

```dart
AppScaffold(
  title: 'Profile',         // null = no AppBar
  showBackButton: true,     // default true
  padding: EdgeInsets.all(16),
  actions: [IconButton(...)],
  floatingActionButton: FloatingActionButton(...),
  body: myContent,
)
```

---

## 14. Feature: Auth

### Domain Layer

**Entity:** `User` — id, name, email, accessToken?, refreshToken?

**Repository contract:** `AuthRepository`
```dart
login({email, password})   → Future<Result<User>>
register({name, email, password}) → Future<Result<User>>
forgotPassword(email)      → Future<Result<void>>
verifyOtp({email, otp})    → Future<Result<void>>
logout()                   → Future<Result<void>>
isAuthenticated()          → Future<bool>
```

**Use Cases** (one class per operation — all in `auth_usecases.dart`):
```
LoginUseCase · RegisterUseCase · ForgotPasswordUseCase
VerifyOtpUseCase · LogoutUseCase · IsAuthenticatedUseCase
```
Each wraps exactly one repository call and is injected into `AuthBloc`.

### Data Layer

**`UserModel`** extends `User` — adds `fromJson` / `toJson`.

**`AuthRemoteDataSource`** — currently mock (simulated delay + test credentials). Replace method bodies with real `ApiClient` calls when the backend is ready.

**`AuthRepositoryImpl`** — saves tokens to `SecureStorageService` on success, maps failures from the data source to domain `Failure` types.

### BLoC

**Events:**
```
LoginRequested(email, password, rememberMe)
RegisterRequested(name, email, password)
ForgotPasswordRequested(email)
VerifyOtpRequested(email, otp)
LogoutRequested()
```

**States:**
```
AuthInitial → AuthLoading → AuthAuthenticated(user)
                          → AuthFailure(message)
                          → AuthEmailSent
                          → AuthOtpVerified
                          → AuthUnauthenticated
```

**Usage in a page:**
```dart
// Dispatch:
context.read<AuthBloc>().add(LoginRequested(email: e, password: p));

// Listen:
BlocListener<AuthBloc, AuthState>(
  listener: (context, state) {
    if (state is AuthAuthenticated) context.go(AppRoutes.home);
    if (state is AuthFailure) context.showSnackBar(state.message, isError: true);
  },
  child: ...,
)

// Build based on state:
BlocBuilder<AuthBloc, AuthState>(
  builder: (context, state) => PrimaryButton(
    label: 'Sign In',
    isLoading: state is AuthLoading,
    onPressed: _submit,
  ),
)
```

### Pages

| Page | Route | Description |
|---|---|---|
| `LoginPage` | `/login` | Email + password form, remember me checkbox, forgot password link |
| `RegisterPage` | `/register` | Name + email + password form |
| `ForgotPasswordPage` | `/forgot-password` | Email field, sends reset link, navigates to OTP on success |
| `OtpPage` | `/otp` | 6-box OTP input, verify button enabled when all 6 digits entered |

---

## 15. Feature: Splash

**BLoC** (`splash_bloc.dart`) — states and BLoC are co-located in one file.

**Flow:**
1. `SplashPage.initState` adds `SplashStarted`.
2. BLoC waits 2 seconds (branding display), calls `IsAuthenticatedUseCase`.
3. Emits `SplashAuthenticated` or `SplashUnauthenticated`.
4. `SplashPage` listener navigates to `/home` or `/login`.

---

## 16. Feature: Home

Minimal placeholder. Shows app icon, welcome text, a theme toggle button, and a logout button.

**To replace with real content:**
- Add tabs/bottom nav in `home_page.dart`.
- Create sub-features under `features/home/` following the same domain/data/presentation split.

---

## 17. Localization

**Setup:** `EasyLocalization` wraps the root widget in `main.dart`.

**Translation files:** `assets/translations/en.json` and `ar.json`.

**Key structure:**
```
app_name
common.ok / cancel / confirm / loading / error / success / retry / no_internet
auth.login / register / email / password / sign_in / sign_up / forgot_password ...
home.title / welcome
errors.unauthorized / network / server / unknown
```

**Usage in Dart:**
```dart
'auth.sign_in'.tr()       // translated string
'common.ok'.tr()
```

**Adding a new language:**
1. Add a JSON file e.g. `assets/translations/fr.json` with the same keys.
2. Add `Locale('fr')` to `supportedLocales` in `main.dart`.

**Switching locale at runtime:**
```dart
context.setLocale(const Locale('ar'));
```

---

## 18. Adding a New Feature

Follow this checklist for any new feature (e.g. `products`):

```
lib/features/products/
├── domain/
│   ├── entities/product.dart              — plain Dart class extending Equatable
│   ├── repositories/product_repository.dart — abstract contract returning Result<T>
│   └── usecases/
│       ├── get_products_usecase.dart
│       └── get_product_detail_usecase.dart
├── data/
│   ├── models/product_model.dart          — extends entity, adds fromJson/toJson
│   ├── datasources/product_datasource.dart — calls ApiClient
│   └── repositories/product_repository_impl.dart
└── presentation/
    ├── bloc/
    │   ├── product_bloc.dart
    │   ├── product_event.dart
    │   └── product_state.dart
    ├── pages/
    │   └── product_list_page.dart
    └── widgets/                           — feature-specific widgets
```

**Then:**
1. Register datasource, repository, use cases, and BLoC in `injection.dart`.
2. Add route constants to `app_routes.dart` and `GoRoute` entries to `app_router.dart`.
3. Add translation keys to `en.json` (and `ar.json`).

---

## 19. Mock Credentials (Dev)

The `AuthRemoteDataSource` uses a mock implementation:

| Field | Value |
|---|---|
| Email | `test@example.com` |
| Password | `password123` |
| Valid OTP | `123456` |

Any other credentials return a `ServerFailure(401)`. Replace the mock methods with real `ApiClient` calls when integrating the backend.
