import { parseMinutes } from "@/domain/working-hours";
import { ACTIVE_STATUSES, type Appointment, type TimeBlock } from "@/types/barber";

export function intervalsOverlap(
  startA: number,
  endA: number,
  startB: number,
  endB: number
): boolean {
  return startA < endB && startB < endA;
}

export function buildSlotLockId(params: {
  dateKey: string;
  scheduledTime: string;
  professionalName: string;
  isSoloBarber: boolean;
}): string {
  const cleanTime = params.scheduledTime.trim().replaceAll(":", "");
  const profPart = params.isSoloBarber
    ? "solo"
    : params.professionalName
        .trim()
        .toLowerCase()
        .replace(/[^a-z0-9]+/g, "_");
  const safeProf = profPart.length === 0 ? "any" : profPart;
  return `${params.dateKey}_${cleanTime}_${safeProf}`;
}

export function findAppointmentConflict(params: {
  dateKey: string;
  startTime: string;
  durationMinutes: number;
  appointments: Appointment[];
  isSoloBarber: boolean;
  professionalName?: string | null;
  teamMemberNames?: string[];
  ignoreAppointmentId?: string;
}): Appointment | null {
  const reqStart = parseMinutes(params.startTime);
  if (reqStart === null) return null;
  const reqEnd =
    reqStart + (params.durationMinutes > 0 ? params.durationMinutes : 30);

  const overlapping = params.appointments.filter((appt) => {
    if (!ACTIVE_STATUSES.has(appt.status)) return false;
    if (
      params.ignoreAppointmentId &&
      appt.id === params.ignoreAppointmentId
    ) {
      return false;
    }
    if (appt.scheduledDate !== params.dateKey) return false;
    const start = parseMinutes(appt.scheduledTime);
    if (start === null) return false;
    const end =
      start + (appt.totalDurationMinutes > 0 ? appt.totalDurationMinutes : 30);
    return intervalsOverlap(reqStart, reqEnd, start, end);
  });

  if (overlapping.length === 0) return null;
  const team = params.teamMemberNames ?? [];
  if (params.isSoloBarber || team.length === 0) return overlapping[0];

  const target = params.professionalName?.trim().toLowerCase() ?? "";
  if (target && target !== "primeiro disponível") {
    return (
      overlapping.find((a) => {
        const p = a.professionalName.trim().toLowerCase();
        return p === target || p === "" || p === "primeiro disponível";
      }) ?? null
    );
  }
  return overlapping.length >= team.length ? overlapping[0] : null;
}

export function hasTimeBlockConflict(params: {
  dateKey: string;
  startTime: string;
  durationMinutes: number;
  timeBlocks: TimeBlock[];
}): boolean {
  const reqStart = parseMinutes(params.startTime);
  if (reqStart === null) return false;
  const reqEnd =
    reqStart + (params.durationMinutes > 0 ? params.durationMinutes : 30);

  return params.timeBlocks.some((block) => {
    if (block.date !== params.dateKey) return false;
    if (block.isFullDay) return true;
    const bStart = parseMinutes(block.startTime);
    const bEnd = parseMinutes(block.endTime);
    if (bStart === null || bEnd === null || bEnd <= bStart) return false;
    return intervalsOverlap(reqStart, reqEnd, bStart, bEnd);
  });
}
