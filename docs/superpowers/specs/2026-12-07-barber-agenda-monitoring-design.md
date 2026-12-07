# Barber Agenda & Client Monitoring — Design Spec

**Date:** 2026-12-07  
**Project:** `barber_flow`  
**Scope:** Stage 2 of the Barber application — Real-time appointments monitoring (`appointments` collection in Cloud Firestore), status workflow (`pending` → `confirmed` → `inProgress` → `completed` / `cancelled`), live dashboard metrics, Barber Agenda tab, and end-to-end persistence when clients confirm bookings.

---

## 1. Firestore Schema (`appointments/{id}`)

Collection: `AppConstants.appointmentsCollection` (`'appointments'`)

```json
{
  "id": "appointment_id",
  "barberShopId": "owner_uid",
  "barberShopName": "Barbearia Dom Bigode",
  "clientId": "client_uid",
  "clientName": "Carlos Silva",
  "clientPhone": "+5511999999999",
  "servicesSummary": "Corte + Barba",
  "totalPrice": 75.0,
  "totalDurationMinutes": 50,
  "scheduledDate": "2026-12-07",
  "scheduledTime": "14:30",
  "professionalName": "Primeiro disponível",
  "paymentMethod": "app",
  "notes": "Degradê navalhado",
  "status": "pending",
  "createdAt": "Timestamp",
  "updatedAt": "Timestamp"
}
```

- Query strategy: `.where('barberShopId', isEqualTo: barberShopId).snapshots()` with client-side chronological sorting (`scheduledDate`, `scheduledTime`) and date/status filtering so no manual composite Firestore indexes are required.

## 2. Status Workflow

Reuses `BookingStatus` (`pending`, `confirmed`, `inProgress`, `completed`, `cancelled`):
- `pending` → next action: **Confirmar** (`confirmed`), secondary: **Cancelar** (`cancelled`)
- `confirmed` → next action: **Iniciar atendimento** (`inProgress`), secondary: **Cancelar** (`cancelled`)
- `inProgress` → next action: **Concluir** (`completed`), secondary: **Cancelar** (`cancelled`)
- `completed` / `cancelled` → terminal states displayed in **Histórico**.

## 3. Architecture

- **Domain (`lib/features/barber/domain/`):**
  - `AppointmentEntity` (Equatable) with status transition helpers (`nextStatus`, `nextActionLabel`, `canCancel`, `isScheduledOn(DateTime)`).
  - `AppointmentRepository` (`watchBarberAppointments`, `createAppointment`, `updateAppointmentStatus`).
  - UseCases: `WatchBarberAppointments`, `CreateAppointment`, `UpdateAppointmentStatus`.
- **Data (`lib/features/barber/data/`):**
  - `AppointmentModel` (`fromMap`, `toMap`, `fromEntity`, ISO `yyyy-MM-dd` date formatting).
  - `AppointmentRemoteDataSource` + `AppointmentRepositoryImpl`.
- **Presentation (`lib/features/barber/presentation/`):**
  - `BarberAgendaBloc` using `emit.forEach` on `WatchBarberAppointments`, supporting `AgendaDateFilter` (`today`, `upcoming`, `all`), live daily counters, and `updatingAppointmentId` state.
  - `BarberShellPage` updated to 4 tabs (`Painel`, `Agenda`, `Barbearia`, `Perfil`) and provides `BarberAgendaBloc`.
  - `BarberDashboardPage` shows live 2x2 daily metrics + top 3 active today appointments with 1-tap status action and shortcut to the Agenda tab.
  - `BarberAgendaPage` + `AppointmentCard` with date filter chips, `Ativos` / `Histórico` tabs, `ListView.builder`, confirmation dialog for cancellation, and loading/empty/error+retry states.
- **Client Integration:**
  - `PaymentSummaryPage` persists confirmed bookings to Firestore via `sl<CreateAppointment>()` with `status: BookingStatus.pending`, while keeping `bookingStore` updated locally.

## 4. Testing

- Unit tests: `appointment_model_test.dart`, `barber_agenda_bloc_test.dart`.
- Widget tests: `barber_agenda_page_test.dart`.
- Full verification: `build_runner`, `flutter analyze`, `flutter test`, `flutter build web`.
