# Barber Onboarding & Account — Design Spec

**Date:** 2026-12-07  
**Project:** `barber_flow` (Flutter — Android, iOS, Web)  
**Scope:** Sub-project 1 of the Barber application — Barber account creation/login routing, 3-step Barbershop Onboarding wizard, Barber Shell, and Barbershop Profile editing backed by Firebase Auth + Cloud Firestore.

---

## 1. Goals & Scope

### In Scope
1. **Unified Auth with Role Selection (`client` | `barber`)**
   - Allow new users to register as a **Client** or **Barber / Barbershop Owner** in `RegisterPage`.
   - Add a clear entry point in `ProfilePage` (when unauthenticated) to register directly as a barber.
   - Preserve existing `role` in Firestore on Google and Phone logins so a barber account is never overwritten back to `'client'`.
2. **Automatic Role-Based Routing (`RoleShellPage` + `BarberGatePage`)**
   - Unauthenticated users or `role == 'client'` continue using `MainShellPage` with zero behavioral changes.
   - Authenticated users with `role == 'barber'` are routed to `BarberGatePage`, which loads their barbershop profile from Cloud Firestore (`barbers/{ownerUid}`).
   - If the barbershop does not exist yet or `onboardingCompleted == false`, open `BarberOnboardingPage`.
   - Once onboarding is complete, open `BarberShellPage`.
3. **3-Step Barbershop Onboarding Wizard (`BarberOnboardingPage`)**
   - Supports both **Solo Barber** (`isSoloBarber = true`) and **Barbershop with Team** (`isSoloBarber = false`).
   - Collects business identity, operation model, specialties/categories, address, WhatsApp/phone, optional cover image URL, and weekly working hours (Monday–Sunday).
4. **Barber Shell & Profile Management (`BarberShellPage`)**
   - **Tab 1 — Painel (`BarberDashboardPage`):** Barbershop header, real-time **Open / Closed** toggle (`isOpen` in Firestore), today's schedule summary, operation model badge, and a clean placeholder section ready for Sub-project 2 (Agenda & Client Monitoring).
   - **Tab 2 — Barbearia (`BarberShopProfilePage` + `EditBarberShopPage`):** View and edit all public barbershop fields (name, subtitle, about, operation model, categories, address, phone, cover image URL, and weekly working hours) persisted to Firestore.
   - **Tab 3 — Perfil (`ProfilePage`):** Reuses existing account, security, help, about, and sign-out flows, displaying a **"Conta Barbeiro"** badge and hiding the client-only *"Sou barbeiro"* shortcut.

### Out of Scope (Planned for Subsequent Sub-Projects)
- Real-time bookings/appointments queue, client check-in/status transitions (Sub-project 2).
- CRUD for individual services, pricing, and team members (Sub-project 3).
- Financial dashboard and analytics (Sub-project 4).
- File upload via `image_picker` + `firebase_storage` (cover image uses optional URL + default fallback in this sub-project).

---

## 2. Architecture

### 2.1 Auth Layer Updates (`lib/features/auth/`)
- `SignUpWithEmailParams` / `SignUpWithEmail` / `AuthRepository.signUpWithEmail` / `AuthRemoteDataSource.signUpWithEmail`:
  - Add optional `String role = 'client'`.
  - Persist `role` in `users/{uid}` upon registration.
- `AuthRemoteDataSourceImpl.signInWithGoogle()`:
  - Check if `users/{uid}` already exists in Firestore before writing.
  - If it exists, return the stored `UserModel` (preserving `role` and `phoneNumber`) instead of overwriting with default `'client'`.
  - Always `await` Firestore writes before returning.
- `SignUpWithEmailEvent`:
  - Add `final String role;` (defaults to `'client'`).
- `RegisterPage`:
  - Accepts optional `String initialRole = 'client'` (passed via `AppRouter.register` arguments).
  - Displays a 2-option segmented selector (**Cliente** | **Barbeiro**) at the top of the form.
- `AppRouter`:
  - Update `register` route to read optional `String? initialRole` argument.
  - Add barber routes: `barberOnboarding`, `barberEditShop`.

### 2.2 Role-Based Root Shell (`lib/core/presentation/widgets/role_shell_page.dart`)
- `AppRouter.home` renders `RoleShellPage`.
- `RoleShellPage` listens to `AuthBloc`:
  - `state is AuthSuccess && state.user.role == 'barber'` → renders `BarberGatePage(user: state.user)`.
  - All other states (`AuthInitial`, `AuthUnauthenticated`, `AuthLoading`, `AuthError`, or `role == 'client'`) → renders `MainShellPage()`.
- On sign-out, `AuthBloc` emits `AuthUnauthenticated` and `RoleShellPage` immediately returns to `MainShellPage`.

### 2.3 New Feature Structure (`lib/features/barber/`)
Follows the project's Clean Architecture + `flutter_bloc` + `fpdart` + `injectable`/`get_it` conventions:

```text
lib/features/barber/
├── domain/
│   ├── entities/
│   │   ├── barber_profile_entity.dart
│   │   └── working_hours_entity.dart
│   ├── repositories/
│   │   └── barber_repository.dart
│   └── usecases/
│       ├── get_my_barber_shop.dart
│       ├── save_barber_shop.dart
│       └── toggle_shop_open_status.dart
├── data/
│   ├── datasources/
│   │   └── barber_remote_datasource.dart
│   ├── models/
│   │   ├── barber_profile_model.dart
│   │   └── working_hours_model.dart
│   └── repositories/
│       └── barber_repository_impl.dart
└── presentation/
    ├── bloc/
    │   ├── barber_shop_bloc.dart
    │   ├── barber_shop_event.dart
    │   └── barber_shop_state.dart
    ├── pages/
    │   ├── barber_gate_page.dart
    │   ├── barber_onboarding_page.dart
    │   ├── barber_shell_page.dart
    │   ├── barber_dashboard_page.dart
    │   ├── barber_shop_profile_page.dart
    │   └── edit_barber_shop_page.dart
    └── widgets/
        ├── onboarding_step_business.dart
        ├── onboarding_step_address.dart
        ├── onboarding_step_hours.dart
        ├── working_hours_editor.dart
        └── shop_status_card.dart
```

---

## 3. Firestore Data Model

**Collection:** `barbers` (`AppConstants.barbersCollection`)  
**Document ID:** `{ownerUid}` (1 barbershop per owner account in this MVP)

```json
{
  "id": "uid_do_barbeiro",
  "ownerId": "uid_do_barbeiro",
  "name": "Barbearia Dom Bigode",
  "subtitle": "Cortes clássicos e degradê",
  "aboutText": "Atendimento com hora marcada no centro.",
  "imageUrl": "",
  "phoneNumber": "+5511999999999",
  "address": "Rua das Flores, 123",
  "neighborhood": "Centro",
  "city": "São Paulo - SP",
  "cep": "01001-000",
  "isSoloBarber": true,
  "isOpen": true,
  "onboardingCompleted": true,
  "categories": ["Corte", "Barba", "Sobrancelha"],
  "workingHours": {
    "mon": { "isOpen": true, "openTime": "09:00", "closeTime": "19:00" },
    "tue": { "isOpen": true, "openTime": "09:00", "closeTime": "19:00" },
    "wed": { "isOpen": true, "openTime": "09:00", "closeTime": "19:00" },
    "thu": { "isOpen": true, "openTime": "09:00", "closeTime": "19:00" },
    "fri": { "isOpen": true, "openTime": "09:00", "closeTime": "19:00" },
    "sat": { "isOpen": true, "openTime": "09:00", "closeTime": "17:00" },
    "sun": { "isOpen": false, "openTime": "09:00", "closeTime": "13:00" }
  },
  "weekdayHours": "09:00 - 19:00",
  "weekendHours": "Sáb: 09:00 - 17:00",
  "rating": 0.0,
  "reviewsCount": 0,
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp"
}
```

### Derived Compatibility Fields
- `weekdayHours` and `weekendHours` are automatically computed from `workingHours` inside `BarberProfileModel.toMap()` so the existing client `BarberShop` model can read real Firestore shops without schema migration.
- `DayWorkingHours` keys are fixed strings: `mon`, `tue`, `wed`, `thu`, `fri`, `sat`, `sun`.

---

## 4. State Management (`BarberShopBloc`)

### Events
- `LoadMyBarberShopEvent(String ownerId)`
- `SaveBarberShopEvent(BarberProfileEntity profile)`
- `ToggleShopOpenStatusEvent({required String ownerId, required bool isOpen})`
- `ResetBarberShopEvent()` (triggered on logout)

### States
- `BarberShopInitial`
- `BarberShopLoading` (initial fetch in `BarberGatePage`)
- `BarberShopNeedsOnboarding({bool isSaving = false, String? actionError})` (Firestore query succeeded, document does not exist or `onboardingCompleted == false`; keeps form state intact if saving fails)
- `BarberShopLoaded(BarberProfileEntity profile, {bool isSaving = false, bool isTogglingStatus = false, String? actionError, String? actionSuccessMessage})`
- `BarberShopError(String message)` (network/Firestore read failure — never misclassified as `NeedsOnboarding`)

---

## 5. UX & Mobile Design Guidelines

- **Visual Consistency:** Uses existing `AppColors.darkNavy`, `AppColors.primaryOrange`, `AppColors.white`, `AppColors.inputFill`, `CustomTextField`, and `CustomButton`.
- **Touch Targets & Thumb Zone:** All primary actions (`Avançar`, `Finalizar Cadastro`, `Salvar alterações`) sit in a bottom bar with height ≥ 48dp; day toggles and time chips have ≥ 48dp touch targets.
- **Smart Defaults:** Step 3 (Working Hours) starts pre-populated (Mon–Fri 09:00–19:00, Sat 09:00–17:00, Sun closed) so onboarding completes in under 60 seconds.
- **Validation:**
  - Step 1: Name required (min 2 chars), at least 1 category selected.
  - Step 2: Phone required (min 10 digits), Address and City required.
  - Step 3: At least 1 day marked as open; for every open day, `closeTime` must be after `openTime`.
- **Error Resilience:**
  - Network/Firestore read error in `BarberGatePage` shows an error view with **"Tentar novamente"** and **"Sair"**.
  - Save/toggle failures show a floating error `SnackBar` and preserve form state.
  - Submit buttons disable while `isSaving == true` to prevent duplicate writes.

---

## 6. Testing Strategy

1. **Unit Tests (`test/features/barber/`):**
   - `barber_profile_model_test.dart`: `fromMap` / `toMap` round-trip, missing-field defaults, `weekdayHours` / `weekendHours` derivation, and `DayWorkingHours` validation (`closeTime > openTime`).
   - `barber_shop_bloc_test.dart`: `LoadMyBarberShopEvent` (loaded, needs onboarding, error), `SaveBarberShopEvent` (success, failure), `ToggleShopOpenStatusEvent` (optimistic/confirmed update and rollback on failure).
2. **Widget Tests:**
   - `register_page_test.dart`: switching between Cliente and Barbeiro and verifying `SignUpWithEmailEvent` receives the selected `role`.
   - `barber_onboarding_page_test.dart`: step validation and forward/back navigation across all 3 steps.
3. **Verification:**
   - Run `dart run build_runner build --delete-conflicting-outputs` (for `injectable`).
   - Run `flutter analyze` and `flutter test` with zero errors.
   - Run `flutter build apk --debug` (per `mobile-developer` mandatory build verification).
