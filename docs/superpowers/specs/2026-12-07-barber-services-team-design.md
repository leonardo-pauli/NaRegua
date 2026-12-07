# Barber Services & Team Management — Design Spec

**Date:** 2026-12-07  
**Project:** `barber_flow`  
**Scope:** Stage 3 of the Barber application — CRUD for barbershop services and team members stored as `services` and `team` arrays inside `barbers/{ownerUid}` in Cloud Firestore.

## 1. Firestore Schema (`barbers/{ownerUid}`)

- `services`: `List<Map>` of `{ id, name, description, price, durationMinutes, imageUrl, isActive }`
- `team`: `List<Map>` of `{ id, name, role, rating, imageUrl, isActive }`

Compatible with client `BarberService` and `TeamMember` entities without migration.

## 2. State & Persistence

Reuses `BarberShopBloc` (`SaveBarberShopEvent`) to persist updated `services`, `team`, or `isSoloBarber` directly to `barbers/{ownerUid}` with existing loading, error, and success handling.

## 3. UI & Navigation

- `BarberShopProfilePage`: Quick management cards for **Serviços** (`N cadastrados`) and **Equipe** (`N profissionais` / `Modo Autônomo`).
- `ManageServicesPage` + `ServiceFormSheet`: `ListView.builder`, create/edit/delete with confirmation dialog, quick duration chips (`15/30/45/60/90 min`), active toggle.
- `ManageTeamPage` + `TeamMemberFormSheet`: If `isSoloBarber == true`, displays a dedicated card with 1-tap **"Ativar modo Com Equipe"** CTA; otherwise lists team members with create/edit/delete and active toggle.
- Routes in `AppRouter`: `barberManageServices`, `barberManageTeam`.
