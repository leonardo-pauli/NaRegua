import type { Appointment } from "@/types/barber";

export type ClientsSort = "recent" | "mostVisits" | "highestSpent";

export interface BarberClientSummary {
  key: string;
  name: string;
  phone: string;
  initials: string;
  totalVisits: number;
  cancelledVisits: number;
  totalSpent: number;
  isVip: boolean;
  lastVisitDateKey: string | null;
  lastServiceSummary: string;
  appointments: Appointment[];
  note: string;
}

export function keyForAppointment(appt: Appointment): string {
  const clientId = appt.clientId.trim();
  if (clientId && !clientId.startsWith("manual")) {
    return `uid_${clientId}`;
  }
  const phoneDigits = appt.clientPhone.replace(/\D/g, "");
  if (phoneDigits.length >= 8) {
    return `phone_${phoneDigits}`;
  }
  const normalizedName = appt.clientName.trim().toLowerCase();
  return `name_${normalizedName || appt.id}`;
}

function getInitials(name: string): string {
  const parts = name.trim().split(/\s+/).filter(Boolean);
  if (parts.length === 0) return "?";
  if (parts.length === 1) return parts[0][0].toUpperCase();
  return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
}

export function buildBarberClients(params: {
  appointments: Appointment[];
  clientNotes: Record<string, string>;
  query?: string;
  sort?: ClientsSort;
}): BarberClientSummary[] {
  const grouped = new Map<string, Appointment[]>();
  for (const appt of params.appointments) {
    const key = keyForAppointment(appt);
    const list = grouped.get(key) ?? [];
    list.push(appt);
    grouped.set(key, list);
  }

  const summaries: BarberClientSummary[] = [];
  for (const [key, list] of grouped.entries()) {
    const sorted = [...list].sort((a, b) => {
      const dateCmp = b.scheduledDate.localeCompare(a.scheduledDate);
      if (dateCmp !== 0) return dateCmp;
      return b.scheduledTime.localeCompare(a.scheduledTime);
    });

    const nonCancelled = sorted.filter(
      (a) => a.status !== "cancelled" && a.status !== "noShow"
    );
    const latestValid = nonCancelled[0] ?? null;
    const latestAny = sorted[0];

    const name =
      sorted.find((a) => a.clientName.trim().length > 0)?.clientName.trim() ??
      "Cliente";
    const phone =
      sorted.find((a) => a.clientPhone.trim().length > 0)?.clientPhone.trim() ??
      "";
    const totalSpent = nonCancelled.reduce((sum, a) => sum + a.totalPrice, 0);

    summaries.push({
      key,
      name,
      phone,
      initials: getInitials(name),
      totalVisits: nonCancelled.length,
      cancelledVisits: sorted.length - nonCancelled.length,
      totalSpent,
      isVip: nonCancelled.length >= 3,
      lastVisitDateKey:
        latestValid?.scheduledDate ?? latestAny?.scheduledDate ?? null,
      lastServiceSummary:
        latestValid?.servicesSummary ?? latestAny?.servicesSummary ?? "",
      appointments: sorted,
      note: (params.clientNotes[key] ?? "").trim(),
    });
  }

  const q = params.query?.trim().toLowerCase() ?? "";
  const filtered = q
    ? summaries.filter(
        (c) =>
          c.name.toLowerCase().includes(q) ||
          c.phone.toLowerCase().includes(q) ||
          c.lastServiceSummary.toLowerCase().includes(q) ||
          c.note.toLowerCase().includes(q)
      )
    : summaries;

  const sort = params.sort ?? "recent";
  return [...filtered].sort((a, b) => {
    if (sort === "mostVisits") return b.totalVisits - a.totalVisits;
    if (sort === "highestSpent") return b.totalSpent - a.totalSpent;
    return (b.lastVisitDateKey ?? "").localeCompare(a.lastVisitDateKey ?? "");
  });
}
