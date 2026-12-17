import { formatDateKey } from "@/lib/format";
import type { BarberProfile, DayKey, DayWorkingHours } from "@/types/barber";

export const ORDERED_DAY_KEYS: readonly DayKey[] = [
  "mon",
  "tue",
  "wed",
  "thu",
  "fri",
  "sat",
  "sun",
];

export const DAY_LABELS: Record<DayKey, string> = {
  mon: "Segunda-feira",
  tue: "Terça-feira",
  wed: "Quarta-feira",
  thu: "Quinta-feira",
  fri: "Sexta-feira",
  sat: "Sábado",
  sun: "Domingo",
};

export function createDefaultSchedule(): Record<DayKey, DayWorkingHours> {
  return {
    mon: { isOpen: true, openTime: "09:00", closeTime: "19:00", hasBreak: false, breakStart: "12:00", breakEnd: "13:00" },
    tue: { isOpen: true, openTime: "09:00", closeTime: "19:00", hasBreak: false, breakStart: "12:00", breakEnd: "13:00" },
    wed: { isOpen: true, openTime: "09:00", closeTime: "19:00", hasBreak: false, breakStart: "12:00", breakEnd: "13:00" },
    thu: { isOpen: true, openTime: "09:00", closeTime: "19:00", hasBreak: false, breakStart: "12:00", breakEnd: "13:00" },
    fri: { isOpen: true, openTime: "09:00", closeTime: "19:00", hasBreak: false, breakStart: "12:00", breakEnd: "13:00" },
    sat: { isOpen: true, openTime: "09:00", closeTime: "17:00", hasBreak: false, breakStart: "12:00", breakEnd: "13:00" },
    sun: { isOpen: false, openTime: "09:00", closeTime: "13:00", hasBreak: false, breakStart: "12:00", breakEnd: "13:00" },
  };
}

export function keyForDate(date: Date): DayKey {
  const map: Record<number, DayKey> = {
    0: "sun",
    1: "mon",
    2: "tue",
    3: "wed",
    4: "thu",
    5: "fri",
    6: "sat",
  };
  return map[date.getDay()] ?? "mon";
}

export function parseMinutes(time: string): number | null {
  const parts = time.trim().split(":");
  if (parts.length !== 2) return null;
  const h = Number.parseInt(parts[0], 10);
  const m = Number.parseInt(parts[1], 10);
  if (Number.isNaN(h) || Number.isNaN(m)) return null;
  if (h < 0 || h > 23 || m < 0 || m > 59) return null;
  return h * 60 + m;
}

export function isOpenAt(
  schedule: Partial<Record<DayKey, DayWorkingHours>>,
  now: Date
): boolean {
  const day = schedule[keyForDate(now)];
  if (!day || !day.isOpen) return false;
  const open = parseMinutes(day.openTime);
  const close = parseMinutes(day.closeTime);
  if (open === null || close === null) return false;

  const cur = now.getHours() * 60 + now.getMinutes();
  if (cur < open || cur >= close) return false;

  if (day.hasBreak) {
    const bStart = parseMinutes(day.breakStart);
    const bEnd = parseMinutes(day.breakEnd);
    if (bStart !== null && bEnd !== null && cur >= bStart && cur < bEnd) {
      return false;
    }
  }
  return true;
}

export function resolveEffectiveOpenStatus(
  profile: Pick<
    BarberProfile,
    "workingHours" | "isOpen" | "manualStatusOverride" | "manualStatusDate"
  >,
  now = new Date()
): { isOpen: boolean; isManual: boolean } {
  const todayKey = formatDateKey(now);
  if (
    profile.manualStatusOverride &&
    profile.manualStatusDate === todayKey
  ) {
    if (profile.manualStatusOverride === "open") {
      return { isOpen: true, isManual: true };
    }
    if (profile.manualStatusOverride === "closed") {
      return { isOpen: false, isManual: true };
    }
  }
  if (Object.keys(profile.workingHours).length > 0) {
    return { isOpen: isOpenAt(profile.workingHours, now), isManual: false };
  }
  return { isOpen: profile.isOpen, isManual: false };
}

export function formatDayRange(day?: DayWorkingHours): string {
  if (!day || !day.isOpen) return "Fechado";
  if (day.hasBreak) {
    return `${day.openTime} - ${day.closeTime} (almoço ${day.breakStart}-${day.breakEnd})`;
  }
  return `${day.openTime} - ${day.closeTime}`;
}

export function generateSlotsForDate(
  schedule: Partial<Record<DayKey, DayWorkingHours>>,
  date: Date
): string[] {
  const day = schedule[keyForDate(date)];
  if (!day || !day.isOpen) return [];
  const start = parseMinutes(day.openTime);
  const end = parseMinutes(day.closeTime);
  if (start === null || end === null || end <= start) return [];

  const bStart = day.hasBreak ? parseMinutes(day.breakStart) : null;
  const bEnd = day.hasBreak ? parseMinutes(day.breakEnd) : null;

  const slots: string[] = [];
  for (let m = start; m < end; m += 30) {
    if (bStart !== null && bEnd !== null && m >= bStart && m < bEnd) continue;
    const hh = String(Math.floor(m / 60)).padStart(2, "0");
    const mm = String(m % 60).padStart(2, "0");
    slots.push(`${hh}:${mm}`);
  }
  return slots;
}

export function buildHoursSummaries(
  schedule: Record<DayKey, DayWorkingHours>
): { weekdayHours: string; weekendHours: string } {
  const mon = schedule.mon;
  const sat = schedule.sat;
  const weekdayHours = mon?.isOpen
    ? `${mon.openTime} - ${mon.closeTime}`
    : "09:00 - 19:00";
  const weekendHours = sat?.isOpen
    ? `Sáb: ${sat.openTime} - ${sat.closeTime}`
    : "Fechado aos fins de semana";
  return { weekdayHours, weekendHours };
}
