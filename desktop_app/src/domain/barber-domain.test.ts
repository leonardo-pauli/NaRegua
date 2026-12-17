import { describe, expect, it } from "vitest";
import { buildBarberClients } from "@/domain/crm";
import { calculateFinancialSummary } from "@/domain/financial";
import { buildSlotLockId, findAppointmentConflict } from "@/domain/slot-availability";
import type { Appointment, ShopTeamMember } from "@/types/barber";

function makeAppt(overrides: Partial<Appointment>): Appointment {
  return {
    id: "a1",
    barberShopId: "shop-1",
    barberShopName: "Barbearia Teste",
    clientId: "client-1",
    clientName: "Leonardo Pauli",
    clientPhone: "11999998888",
    servicesSummary: "Corte + Barba",
    totalPrice: 65,
    totalDurationMinutes: 60,
    scheduledDate: "2026-12-17",
    scheduledTime: "10:00",
    professionalName: "Lucas",
    paymentMethod: "store",
    notes: "",
    status: "completed",
    reviewed: false,
    reviewDismissed: false,
    ...overrides,
  };
}

describe("Barber Desktop Domain parity", () => {
  it("calculates revenue, projected revenue, average ticket, and team commissions", () => {
    const team: ShopTeamMember[] = [
      {
        id: "t1",
        name: "Lucas",
        role: "Barbeiro",
        commissionPercent: 40,
        imageUrl: "",
        isActive: true,
        rating: 5,
      },
      {
        id: "t2",
        name: "Rafael",
        role: "Barbeiro",
        commissionPercent: 50,
        imageUrl: "",
        isActive: true,
        rating: 5,
      },
    ];

    const appts: Appointment[] = [
      makeAppt({ id: "1", totalPrice: 100, status: "completed", professionalName: "Lucas" }),
      makeAppt({ id: "2", totalPrice: 50, status: "confirmed", professionalName: "Rafael" }),
      makeAppt({ id: "3", totalPrice: 40, status: "cancelled", professionalName: "Lucas" }),
    ];

    const summary = calculateFinancialSummary({
      appointments: appts,
      period: "today",
      team,
      now: new Date(2026, 11, 17, 12, 0),
    });

    expect(summary.completedRevenue).toBe(100);
    expect(summary.projectedRevenue).toBe(50);
    expect(summary.averageTicket).toBe(100);
    expect(summary.totalCommissionPayout).toBe(40);
    expect(summary.shopNetRevenue).toBe(60);
    expect(summary.professionalCommissions).toHaveLength(2);
  });

  it("groups CRM clients with matching uid_ keys and detects VIP (>= 3 visits)", () => {
    const appts: Appointment[] = [
      makeAppt({ id: "1", scheduledDate: "2026-12-10", totalPrice: 60 }),
      makeAppt({ id: "2", scheduledDate: "2026-12-14", totalPrice: 60 }),
      makeAppt({ id: "3", scheduledDate: "2026-12-17", totalPrice: 70 }),
    ];

    const clients = buildBarberClients({
      appointments: appts,
      clientNotes: { uid_client_other: "Outro", "uid_client-1": "Degradê na zero" },
    });

    expect(clients).toHaveLength(1);
    expect(clients[0].key).toBe("uid_client-1");
    expect(clients[0].isVip).toBe(true);
    expect(clients[0].totalSpent).toBe(190);
    expect(clients[0].note).toBe("Degradê na zero");
  });

  it("builds deterministic slotLock IDs and detects overlapping duration conflicts", () => {
    expect(
      buildSlotLockId({
        dateKey: "2026-12-17",
        scheduledTime: "10:30",
        professionalName: "Lucas",
        isSoloBarber: true,
      })
    ).toBe("2026-12-17_1030_solo");

    const conflict = findAppointmentConflict({
      dateKey: "2026-12-17",
      startTime: "10:30",
      durationMinutes: 30,
      appointments: [makeAppt({ status: "confirmed", scheduledTime: "10:00", totalDurationMinutes: 60 })],
      isSoloBarber: true,
    });
    expect(conflict).not.toBeNull();
  });
});
