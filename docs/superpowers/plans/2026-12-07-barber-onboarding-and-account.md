# Barber Onboarding & Account Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the Barber account creation/routing foundation, 3-step Barbershop Onboarding wizard, Barber Shell, and Barbershop Profile editing backed by Firebase Auth + Cloud Firestore inside `barber_flow`.

**Architecture:** Extend the existing `auth` feature to persist and preserve `UserEntity.role` (`'client'` | `'barber'`), introduce a reactive `RoleShellPage` at the app root that switches between `MainShellPage` (client) and `BarberGatePage` (barber), and create a Clean Architecture `lib/features/barber/` feature with `BarberShopBloc` persisting to Cloud Firestore `barbers/{ownerUid}`.

**Tech Stack:** Flutter (Dart ^3.12.1), `flutter_bloc`, `equatable`, `get_it` + `injectable`, `fpdart`, `firebase_auth`, `cloud_firestore`, `intl_phone_field`, `mask_text_input_formatter`.

**Spec:** `docs/superpowers/specs/2026-12-07-barber-onboarding-and-account-design.md`

## Global Constraints

- Follow Clean Architecture (`domain` / `data` / `presentation`) and existing `fpdart` `FutureEither<T>` + `injectable` DI conventions.
- Do not break any existing client flows (`MainShellPage`, `HomePage`, `MyBookingsPage`, client `ProfilePage`).
- Touch targets ≥ 48dp; primary CTAs in the bottom thumb zone; explicit loading and error/retry states on every async flow.
- Never misclassify a Firestore read/network error as "onboarding needed".
- Run `dart run build_runner build --delete-conflicting-outputs`, `flutter analyze`, `flutter test`, and `flutter build apk --debug` before completion.
- Create and work on dedicated branch `feature/barber-onboarding-account` (leaving unrelated modified files untouched).

---

### Task 1: Auth Role Support (`client` | `barber`) & Entry Points

**Files:**
- Modify: `lib/features/auth/data/datasources/auth_remote_datasource.dart`
- Modify: `lib/features/auth/domain/repositories/auth_repository.dart`
- Modify: `lib/features/auth/data/repositories/auth_repository_impl.dart`
- Modify: `lib/features/auth/domain/usecases/sign_up_with_email.dart`
- Modify: `lib/features/auth/presentation/bloc/auth_event.dart`
- Modify: `lib/features/auth/presentation/bloc/auth_bloc.dart`
- Modify: `lib/features/auth/presentation/pages/register_page.dart`
- Modify: `lib/features/profile/presentation/pages/profile_page.dart`
- Modify: `lib/core/routes/app_router.dart`
- Test: `test/features/auth/register_page_role_test.dart`

**Interfaces:**
- Produces:
  - `SignUpWithEmailEvent({required name, required email, required password, phoneNumber, String role = 'client'})`
  - `SignUpWithEmailParams({required name, required email, required password, phoneNumber, String role = 'client'})`
  - `RegisterPage({super.key, String initialRole = 'client'})`
  - `AuthRemoteDataSourceImpl.signInWithGoogle()` preserves existing Firestore `role` and `phoneNumber` if `users/{uid}` already exists.

- [ ] **Step 1: Write failing widget test for role selector in `RegisterPage`**

Create `test/features/auth/register_page_role_test.dart` that renders `RegisterPage(initialRole: 'barber')` with a mock/fake `AuthBloc`, verifies both `'Sou Cliente'` and `'Sou Barbeiro'` options exist, fills valid fields, taps `'Cadastrar'`, and asserts `SignUpWithEmailEvent` is dispatched with `role == 'barber'`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/auth/register_page_role_test.dart`
Expected: FAIL (missing `initialRole` parameter on `RegisterPage` and `role` on `SignUpWithEmailEvent`).

- [ ] **Step 3: Add `role` parameter across Auth DataSource, Repository, UseCase, and BLoC**

1. In `auth_remote_datasource.dart`:
   - Add `String role = 'client'` to `signUpWithEmail(...)` and pass `role: role` when constructing `UserModel`.
   - In `signInWithGoogle()`, read `users/{user.uid}` from Firestore first: if the document exists, return `UserModel.fromMap(doc.data()!)` (preserving `role`); otherwise `await _saveUserToFirestore(userModel)` and return `userModel`.
2. In `auth_repository.dart` and `auth_repository_impl.dart`: propagate `String role = 'client'`.
3. In `sign_up_with_email.dart`: add `final String role;` (default `'client'`) to `SignUpWithEmailParams` and pass it to `_repository.signUpWithEmail(...)`.
4. In `auth_event.dart` and `auth_bloc.dart`: add `final String role;` (default `'client'`) to `SignUpWithEmailEvent` and forward it in `_onSignUpWithEmail`.

- [ ] **Step 4: Add role selector to `RegisterPage`, shortcut to `ProfilePage`, and route arg in `AppRouter`**

1. In `register_page.dart`:
   - Add `final String initialRole;` (default `'client'`).
   - Add a 2-option segmented control (`Sou Cliente` / `Sou Barbeiro`) with ≥ 48dp height above the name field.
   - Pass `role: _selectedRole` in `SignUpWithEmailEvent`.
2. In `profile_page.dart`:
   - When `state is AuthSuccess && state.user.role == 'barber'`, display a subtle `'Conta Barbeiro'` badge in the settings header.
   - When unauthenticated, show a clear tile/button `'Sou barbeiro? Cadastre sua barbearia'` that navigates to `AppRouter.register` with arguments `'barber'`.
3. In `app_router.dart`:
   - In `case register:`, read `final initialRole = settings.arguments as String? ?? 'client';` and pass `RegisterPage(initialRole: initialRole)`.

- [ ] **Step 5: Run tests and analyze**

Run: `flutter test test/features/auth/register_page_role_test.dart && flutter analyze`
Expected: PASS, 0 analyzer issues.

- [ ] **Step 6: Commit**

Commit only the modified auth/profile/router/test files with message `feat(auth): add barber role selection and preserve role on login`.

---

### Task 2: Barber Domain & Data Layer (Firestore `barbers/{ownerUid}`)

**Files:**
- Create: `lib/features/barber/domain/entities/working_hours_entity.dart`
- Create: `lib/features/barber/domain/entities/barber_profile_entity.dart`
- Create: `lib/features/barber/domain/repositories/barber_repository.dart`
- Create: `lib/features/barber/domain/usecases/get_my_barber_shop.dart`
- Create: `lib/features/barber/domain/usecases/save_barber_shop.dart`
- Create: `lib/features/barber/domain/usecases/toggle_shop_open_status.dart`
- Create: `lib/features/barber/data/models/working_hours_model.dart`
- Create: `lib/features/barber/data/models/barber_profile_model.dart`
- Create: `lib/features/barber/data/datasources/barber_remote_datasource.dart`
- Create: `lib/features/barber/data/repositories/barber_repository_impl.dart`
- Test: `test/features/barber/barber_profile_model_test.dart`

**Interfaces:**
- Produces:
  - `DayWorkingHours({required bool isOpen, required String openTime, required String closeTime})` with `bool get isValidTimeRange` and `static Map<String, DayWorkingHours> defaultSchedule()`
  - `BarberProfileEntity` (extends `Equatable`) with fields: `id`, `ownerId`, `name`, `subtitle`, `aboutText`, `imageUrl`, `phoneNumber`, `address`, `neighborhood`, `city`, `cep`, `isSoloBarber`, `isOpen`, `onboardingCompleted`, `categories`, `workingHours`, `rating`, `reviewsCount`, `copyWith(...)`, `String get fullAddress`, `String get todayHoursLabel`
  - `BarberRepository`:
    - `FutureEither<BarberProfileEntity?> getMyBarberShop(String ownerId)`
    - `FutureEither<BarberProfileEntity> saveBarberShop(BarberProfileEntity profile)`
    - `FutureEither<BarberProfileEntity> toggleShopOpenStatus({required String ownerId, required bool isOpen})`
  - Injectable UseCases: `GetMyBarberShop`, `SaveBarberShop`, `ToggleShopOpenStatus`.

- [ ] **Step 1: Write failing unit tests for `BarberProfileModel` and `DayWorkingHours`**

Create `test/features/barber/barber_profile_model_test.dart` testing:
1. `fromMap` / `toMap` round-trip preserves all fields including `workingHours`, `isSoloBarber`, `categories`, `onboardingCompleted`.
2. `toMap()` computes `weekdayHours` and `weekendHours` formatted strings for client compatibility.
3. `DayWorkingHours.isValidTimeRange` returns `true` for `09:00`–`19:00`, `false` for `19:00`–`09:00` or equal times, and `true` when `isOpen == false`.
4. `fromMap` safely falls back to defaults when optional fields are missing.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/barber/barber_profile_model_test.dart`
Expected: FAIL (files do not exist yet).

- [ ] **Step 3: Implement Domain entities, Repository interface, and UseCases**

Create `working_hours_entity.dart`, `barber_profile_entity.dart`, `barber_repository.dart`, `get_my_barber_shop.dart`, `save_barber_shop.dart`, `toggle_shop_open_status.dart`.

- [ ] **Step 4: Implement Data models, Firestore DataSource, and RepositoryImpl**

Create `working_hours_model.dart`, `barber_profile_model.dart`, `barber_remote_datasource.dart` (using `FirebaseFirestore` + `AppConstants.barbersCollection` + `ServerException`), and `barber_repository_impl.dart` (`@LazySingleton(as: BarberRepository)`).

- [ ] **Step 5: Run tests to verify they pass**

Run: `flutter test test/features/barber/barber_profile_model_test.dart`
Expected: PASS.

- [ ] **Step 6: Commit**

Commit `lib/features/barber/domain`, `lib/features/barber/data`, and `test/features/barber/barber_profile_model_test.dart` with message `feat(barber): add barber profile domain and Firestore data layer`.

---

### Task 3: `BarberShopBloc` State Management & DI Regeneration

**Files:**
- Create: `lib/features/barber/presentation/bloc/barber_shop_event.dart`
- Create: `lib/features/barber/presentation/bloc/barber_shop_state.dart`
- Create: `lib/features/barber/presentation/bloc/barber_shop_bloc.dart`
- Regenerate: `lib/core/di/injection_container.config.dart`
- Test: `test/features/barber/barber_shop_bloc_test.dart`

**Interfaces:**
- Consumes: `GetMyBarberShop`, `SaveBarberShop`, `ToggleShopOpenStatus`, `BarberProfileEntity`.
- Produces:
  - `BarberShopBloc` (`@injectable`)
  - Events: `LoadMyBarberShopEvent(String ownerId)`, `SaveBarberShopEvent(BarberProfileEntity profile, {String? successMessage})`, `ToggleShopOpenStatusEvent({required String ownerId, required bool isOpen})`, `ResetBarberShopEvent()`
  - States: `BarberShopInitial`, `BarberShopLoading`, `BarberShopNeedsOnboarding({bool isSaving = false, String? actionError})`, `BarberShopLoaded(BarberProfileEntity profile, {bool isSaving = false, bool isTogglingStatus = false, String? actionError, String? actionSuccessMessage})`, `BarberShopError(String message)`

- [ ] **Step 1: Write failing unit tests for `BarberShopBloc`**

Create `test/features/barber/barber_shop_bloc_test.dart` with a fake `BarberRepository` covering:
1. `LoadMyBarberShopEvent` when shop exists and `onboardingCompleted == true` → emits `[BarberShopLoading, BarberShopLoaded]`.
2. `LoadMyBarberShopEvent` when shop is `null` or `onboardingCompleted == false` → emits `[BarberShopLoading, BarberShopNeedsOnboarding]`.
3. `LoadMyBarberShopEvent` when repository returns `Left(ServerFailure(...))` → emits `[BarberShopLoading, BarberShopError]`.
4. `SaveBarberShopEvent` from `BarberShopNeedsOnboarding` on success → emits saving then `BarberShopLoaded`; on failure → stays in `BarberShopNeedsOnboarding` with `actionError`.
5. `ToggleShopOpenStatusEvent` from `BarberShopLoaded` on success → updates `profile.isOpen`; on failure → keeps previous `isOpen` and exposes `actionError`.
6. `ResetBarberShopEvent` → emits `BarberShopInitial`.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/barber/barber_shop_bloc_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `BarberShopEvent`, `BarberShopState`, and `BarberShopBloc`**

Create the three BLoC files following the exact `sealed class` + `Equatable` style.

- [ ] **Step 4: Regenerate Injectable DI config**

Run: `dart run build_runner build --delete-conflicting-outputs`
Expected: `injection_container.config.dart` registers `BarberRemoteDataSource`, `BarberRepository`, use cases, and `BarberShopBloc`.

- [ ] **Step 5: Run tests to verify they pass**

Run: `flutter test test/features/barber/barber_shop_bloc_test.dart && flutter analyze`
Expected: PASS, 0 issues.

- [ ] **Step 6: Commit**

Commit BLoC files, generated DI config, and test with message `feat(barber): add BarberShopBloc and register DI dependencies`.

---

### Task 4: Reactive Role Routing (`RoleShellPage`, `BarberGatePage`, `App`, `AppRouter`)

**Files:**
- Create: `lib/core/presentation/widgets/role_shell_page.dart`
- Create: `lib/features/barber/presentation/pages/barber_gate_page.dart`
- Modify: `lib/app.dart`
- Modify: `lib/core/routes/app_router.dart`

**Interfaces:**
- Consumes: `AuthBloc`, `BarberShopBloc`, `MainShellPage`, `BarberOnboardingPage`, `BarberShellPage`.
- Produces:
  - `RoleShellPage`: renders `MainShellPage` for guests/clients and `BarberGatePage` for `role == 'barber'`.
  - `BarberGatePage`: triggers `LoadMyBarberShopEvent(user.uid)` when needed, shows loading indicator, error screen with retry + sign out on `BarberShopError`, `BarberOnboardingPage` on `BarberShopNeedsOnboarding`, and `BarberShellPage` on `BarberShopLoaded`.
  - Provides `BarberShopBloc` in `App`'s `MultiBlocProvider` (alongside `AuthBloc`) and resets it via `ResetBarberShopEvent` on `AuthUnauthenticated`.

- [ ] **Step 1: Update `App` (`lib/app.dart`) to use `MultiBlocProvider` with `AuthBloc` + `BarberShopBloc`**

Reset `BarberShopBloc` when `AuthState` transitions to `AuthUnauthenticated`.

- [ ] **Step 2: Create `RoleShellPage` and update `AppRouter.home`**

Point `AppRouter.home` to `RoleShellPage()`. Add `AppRouter.barberEditShop` route constant and handler.

- [ ] **Step 3: Create `BarberGatePage`**

Handle all 5 `BarberShopState` variants cleanly:
- `BarberShopInitial` / `BarberShopLoading` → centered spinner with brand styling.
- `BarberShopError` → friendly error view with **"Tentar novamente"** button (`LoadMyBarberShopEvent`) and **"Sair da conta"** button (`SignOutEvent`).
- `BarberShopNeedsOnboarding` → `BarberOnboardingPage(user: user)`.
- `BarberShopLoaded` → `BarberShellPage(profile: state.profile)`.

*(Note: `BarberOnboardingPage` and `BarberShellPage` are built in Tasks 5 and 6; create clean minimal stubs if compiling between tasks, or implement Task 5 & 6 right after before running full integration.)*

---

### Task 5: 3-Step `BarberOnboardingPage` Wizard & Reusable `WorkingHoursEditor`

**Files:**
- Create: `lib/features/barber/presentation/widgets/working_hours_editor.dart`
- Create: `lib/features/barber/presentation/widgets/onboarding_step_business.dart`
- Create: `lib/features/barber/presentation/widgets/onboarding_step_address.dart`
- Create: `lib/features/barber/presentation/widgets/onboarding_step_hours.dart`
- Create: `lib/features/barber/presentation/pages/barber_onboarding_page.dart`
- Test: `test/features/barber/barber_onboarding_page_test.dart`

**Interfaces:**
- Consumes: `UserEntity`, `BarberProfileEntity`, `DayWorkingHours`, `BarberShopBloc`.
- Produces:
  - `WorkingHoursEditor`: reusable Mon–Sun schedule editor (shared by Onboarding Step 3 and `EditBarberShopPage`) with ≥ 48dp touch targets and native `showTimePicker`.
  - `BarberOnboardingPage({super.key, required UserEntity user})`: 3-step wizard with progress indicator, per-step validation, thumb-zone bottom bar, and `SaveBarberShopEvent` dispatch with `onboardingCompleted: true`.

- [ ] **Step 1: Write failing widget test for `BarberOnboardingPage`**

Create `test/features/barber/barber_onboarding_page_test.dart` verifying:
1. Step 1 blocks advancing when name is empty and shows validation error.
2. Filling Step 1 name and tapping `'Avançar'` moves to Step 2 (Address & Contact).
3. Filling Step 2 required fields and tapping `'Avançar'` moves to Step 3 (Working Hours) with `'Finalizar Cadastro'` visible.

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/features/barber/barber_onboarding_page_test.dart`
Expected: FAIL.

- [ ] **Step 3: Implement `WorkingHoursEditor` and the 3 step widgets**

- `OnboardingStepBusiness`: Name, subtitle, 2 large selectable cards (`Barbeiro Autônomo` vs `Barbearia com Equipe`), selectable category chips (`Corte`, `Barba`, `Sobrancelha`, `Degradê`, `Pigmentação`, `Hidratação`, `Infantil`), and `aboutText`.
- `OnboardingStepAddress`: Phone/WhatsApp (pre-filled from `user.phoneNumber`), CEP with mask, Street/Number (`address`), Neighborhood, City, and optional Cover Image URL with preview.
- `OnboardingStepHours`: Wraps `WorkingHoursEditor` pre-populated with `DayWorkingHours.defaultSchedule()`, validating at least 1 open day and `closeTime > openTime`.

- [ ] **Step 4: Implement `BarberOnboardingPage`**

Header with step indicator (`Passo 1 de 3`, progress bar, sign-out option if user wants to switch accounts), scrollable step body, bottom thumb-zone action bar (`Voltar` + `Avançar` / `Finalizar Cadastro`), and `BlocListener<BarberShopBloc, BarberShopState>` for error `SnackBar`.

- [ ] **Step 5: Run widget test to verify it passes**

Run: `flutter test test/features/barber/barber_onboarding_page_test.dart`
Expected: PASS.

- [ ] **Step 6: Commit**

Commit onboarding widgets, page, and test with message `feat(barber): add 3-step barbershop onboarding wizard`.

---

### Task 6: `BarberShellPage`, `BarberDashboardPage`, `BarberShopProfilePage`, `EditBarberShopPage` & Final Verification

**Files:**
- Create: `lib/features/barber/presentation/widgets/shop_status_card.dart`
- Create: `lib/features/barber/presentation/pages/barber_dashboard_page.dart`
- Create: `lib/features/barber/presentation/pages/barber_shop_profile_page.dart`
- Create: `lib/features/barber/presentation/pages/edit_barber_shop_page.dart`
- Create: `lib/features/barber/presentation/pages/barber_shell_page.dart`

**Interfaces:**
- Consumes: `BarberProfileEntity`, `BarberShopBloc`, `WorkingHoursEditor`, `ProfilePage`, `NavigationCubit`.
- Produces:
  - `BarberShellPage({super.key, required BarberProfileEntity profile})` with 3-tab `BottomNavigationBar` (`Painel`, `Barbearia`, `Perfil`).
  - `BarberDashboardPage`: Header + `ShopStatusCard` (1-tap `ToggleShopOpenStatusEvent`), today's hours + operation model summary cards, and clean upcoming-module card for Agenda & Client Monitoring.
  - `BarberShopProfilePage`: Full view of the barbershop profile with `'Editar Barbearia'` CTA opening `EditBarberShopPage`.
  - `EditBarberShopPage`: Full edit form reusing `WorkingHoursEditor`, dispatching `SaveBarberShopEvent` and popping back with success feedback.

- [ ] **Step 1: Implement `ShopStatusCard` and `BarberDashboardPage`**
- [ ] **Step 2: Implement `BarberShopProfilePage` and `EditBarberShopPage`**
- [ ] **Step 3: Implement `BarberShellPage` and wire `AppRouter.barberEditShop`**
- [ ] **Step 4: Run full verification suite**

Run:
1. `flutter analyze`
2. `flutter test`
3. `flutter build apk --debug`

Expected: All tests pass, 0 analyzer errors, Android debug APK builds cleanly.

- [ ] **Step 5: Commit**

Commit shell/dashboard/profile/edit pages and routing with message `feat(barber): add barber shell, dashboard, and shop profile editing`.
