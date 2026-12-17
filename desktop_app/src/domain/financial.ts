import { formatDateKey, parseDateKey } from "@/lib/format";
import {
  ACTIVE_STATUSES,
  type Appointment,
  type ShopTeamMember,
} from "@/types/barber";

export type FinancialPeriod = "today" | "week" | "month" | "all";

export const FINANCIAL_PERIOD_LABELS: Record<FinancialPeriod, string> = {
  today: "Hoje",
  week: "7 dias",
  month: "Este mês",
  all: "Tudo",
};

export interface DailyRevenuePoint {
  dateKey: string;
  label: string;
  amount: number;
}

export interface ProfessionalCommission {
  professionalName: string;
  completedCount: number;
  grossRevenue: number;
  commissionPercent: number;
  commissionAmount: number;
  shopNetAmount: number;
}

export interface FinancialSummary {
  period: FinancialPeriod;
  completedRevenue: number;
  projectedRevenue: number;
  completedCount: number;
  activeCount: number;
  cancelledCount: number;
  averageTicket: number;
  completionRate: number;
  totalCommissionPayout: number;
  shopNetRevenue: number;
  lastSevenDays: DailyRevenuePoint[];
  completedAppointments: Appointment[];
  professionalCommissions: ProfessionalCommission[];
}

const WEEKDAY_SHORT = ["Dom", "Seg", "Ter", "Qua", "Qui", "Sex", "Sáb"];

function matchesPeriod(
  dateKey: string,
  period: FinancialPeriod,
  today: Date
): boolean {
  if (period === "all") return true;
  const d = parseDateKey(dateKey);
  const todayStart = new Date(
    today.getFullYear(),
    today.getMonth(),
    today.getDate()
  );

  if (period === "today") {
    return formatDateKey(d) === formatDateKey(todayStart);
  }
  if (period === "week") {
    const start = new Date(todayStart);
    start.setDate(start.getDate() - 6);
    return d >= start && d <= todayStart;
  }
  return (
    d.getFullYear() === todayStart.getFullYear() &&
    d.getMonth() === todayStart.getMonth()
  );
}

export function calculateFinancialSummary(params: {
  appointments: Appointment[];
  period: FinancialPeriod;
  team: ShopTeamMember[];
  professionalFilter?: string | null;
  now?: Date;
}): FinancialSummary {
  const ref = params.now ?? new Date();
  const today = new Date(ref.getFullYear(), ref.getMonth(), ref.getDate());
  const normalizedFilter = params.professionalFilter?.trim().toLowerCase() ?? "";

  const matchingProf = normalizedFilter
    ? params.appointments.filter(
        (a) => a.professionalName.trim().toLowerCase() === normalizedFilter
      )
    : params.appointments;

  const inPeriod = matchingProf.filter((a) =>
    matchesPeriod(a.scheduledDate, params.period, today)
  );

  let completedRevenue = 0;
  let projectedRevenue = 0;
  let completedCount = 0;
  let activeCount = 0;
  let cancelledCount = 0;
  const completedAppointments: Appointment[] = [];

  for (const appt of inPeriod) {
    if (appt.status === "completed") {
      completedRevenue += appt.totalPrice;
      completedCount += 1;
      completedAppointments.push(appt);
    } else if (appt.status === "cancelled" || appt.status === "noShow") {
      cancelledCount += 1;
    } else if (ACTIVE_STATUSES.has(appt.status)) {
      projectedRevenue += appt.totalPrice;
      activeCount += 1;
    }
  }

  completedAppointments.sort((a, b) => {
    const dateCmp = b.scheduledDate.localeCompare(a.scheduledDate);
    if (dateCmp !== 0) return dateCmp;
    return b.scheduledTime.localeCompare(a.scheduledTime);
  });

  const lastSevenDays: DailyRevenuePoint[] = Array.from(
    { length: 7 },
    (_, idx) => {
      const day = new Date(today);
      day.setDate(today.getDate() - (6 - idx));
      const key = formatDateKey(day);
      const amount = matchingProf
        .filter((a) => a.status === "completed" && a.scheduledDate === key)
        .reduce((sum, a) => sum + a.totalPrice, 0);
      return {
        dateKey: key,
        label: WEEKDAY_SHORT[day.getDay()] ?? "",
        amount,
      };
    }
  );

  const teamMap = new Map<string, { name: string; percent: number }>();
  for (const member of params.team) {
    const key = member.name.trim().toLowerCase();
    if (!key) continue;
    teamMap.set(key, {
      name: member.name.trim(),
      percent: Math.min(100, Math.max(0, member.commissionPercent)),
    });
  }

  const grouped = new Map<
    string,
    { displayName: string; count: number; gross: number }
  >();
  for (const appt of completedAppointments) {
    const rawName = appt.professionalName.trim();
    const key = rawName ? rawName.toLowerCase() : "__unassigned__";
    const displayName = rawName
      ? (teamMap.get(key)?.name ?? rawName)
      : "Sem profissional definido";
    const prev = grouped.get(key);
    grouped.set(key, {
      displayName,
      count: (prev?.count ?? 0) + 1,
      gross: (prev?.gross ?? 0) + appt.totalPrice,
    });
  }

  for (const member of params.team.filter((m) => m.isActive)) {
    const key = member.name.trim().toLowerCase();
    if (key && !grouped.has(key)) {
      grouped.set(key, { displayName: member.name.trim(), count: 0, gross: 0 });
    }
  }

  const professionalCommissions: ProfessionalCommission[] = Array.from(
    grouped.entries()
  )
    .map(([key, val]) => {
      const percent = teamMap.get(key)?.percent ?? 0;
      const commissionAmount = val.gross * (percent / 100);
      return {
        professionalName: val.displayName,
        completedCount: val.count,
        grossRevenue: val.gross,
        commissionPercent: percent,
        commissionAmount,
        shopNetAmount: val.gross - commissionAmount,
      };
    })
    .sort(
      (a, b) =>
        b.grossRevenue - a.grossRevenue ||
        a.professionalName.localeCompare(b.professionalName)
    );

  const totalCommissionPayout = professionalCommissions.reduce(
    (sum, c) => sum + c.commissionAmount,
    0
  );
  const finalized = completedCount + cancelledCount;

  return {
    period: params.period,
    completedRevenue,
    projectedRevenue,
    completedCount,
    activeCount,
    cancelledCount,
    averageTicket: completedCount > 0 ? completedRevenue / completedCount : 0,
    completionRate: finalized > 0 ? (completedCount / finalized) * 100 : 0,
    totalCommissionPayout,
    shopNetRevenue: Math.max(0, completedRevenue - totalCommissionPayout),
    lastSevenDays,
    completedAppointments,
    professionalCommissions,
  };
}
