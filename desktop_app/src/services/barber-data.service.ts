import {
  collection,
  doc,
  getDoc,
  onSnapshot,
  query,
  runTransaction,
  serverTimestamp,
  updateDoc,
  where,
  writeBatch,
  type Unsubscribe,
} from "firebase/firestore";
import { buildSlotLockId, findAppointmentConflict } from "@/domain/slot-availability";
import {
  ORDERED_DAY_KEYS,
  buildHoursSummaries,
  createDefaultSchedule,
} from "@/domain/working-hours";
import { getFirebaseDb } from "@/lib/firebase";
import { formatDateKey } from "@/lib/format";
import {
  ACTIVE_STATUSES,
  type Appointment,
  type BarberProfile,
  type BarberReview,
  type BookingStatus,
  type DayKey,
  type DayWorkingHours,
  type ShopService,
  type ShopTeamMember,
  type TimeBlock,
} from "@/types/barber";

function asRecord(v: unknown): Record<string, unknown> | null {
  return v && typeof v === "object" && !Array.isArray(v)
    ? (v as Record<string, unknown>)
    : null;
}

function asStr(v: unknown, fallback = ""): string {
  return typeof v === "string" ? v.trim() : fallback;
}

function asNum(v: unknown, fallback = 0): number {
  return typeof v === "number" && Number.isFinite(v) ? v : fallback;
}

function mapBarberProfile(
  raw: Record<string, unknown>,
  docId: string
): BarberProfile {
  const defaults = createDefaultSchedule();
  const rawHours = asRecord(raw.workingHours);
  const workingHours = { ...defaults };

  if (rawHours) {
    for (const key of ORDERED_DAY_KEYS) {
      const d = asRecord(rawHours[key]);
      if (!d) continue;
      workingHours[key] = {
        isOpen: d.isOpen === true,
        openTime: asStr(d.openTime, defaults[key].openTime),
        closeTime: asStr(d.closeTime, defaults[key].closeTime),
        hasBreak: d.hasBreak === true,
        breakStart: asStr(d.breakStart, "12:00"),
        breakEnd: asStr(d.breakEnd, "13:00"),
      };
    }
  }

  const services: ShopService[] = Array.isArray(raw.services)
    ? raw.services
        .map((item, idx) => {
          const m = asRecord(item);
          if (!m) return null;
          return {
            id: asStr(m.id) || `srv-${idx + 1}`,
            name: asStr(m.name, "Serviço"),
            description: asStr(m.description),
            price: asNum(m.price, 0),
            durationMinutes: Math.max(10, Math.round(asNum(m.durationMinutes, 30))),
            imageUrl: asStr(m.imageUrl),
            isActive: m.isActive !== false,
          };
        })
        .filter((s): s is ShopService => s !== null)
    : [];

  const team: ShopTeamMember[] = Array.isArray(raw.team)
    ? raw.team
        .map((item, idx) => {
          const m = asRecord(item);
          if (!m) return null;
          return {
            id: asStr(m.id) || `tm-${idx + 1}`,
            name: asStr(m.name, "Barbeiro"),
            role: asStr(m.role, "Barbeiro"),
            commissionPercent: Math.min(100, Math.max(0, asNum(m.commissionPercent, 50))),
            imageUrl: asStr(m.imageUrl),
            isActive: m.isActive !== false,
            rating: asNum(m.rating, 5),
          };
        })
        .filter((m): m is ShopTeamMember => m !== null)
    : [];

  const timeBlocks: TimeBlock[] = Array.isArray(raw.timeBlocks)
    ? raw.timeBlocks
        .map((item, idx) => {
          const m = asRecord(item);
          if (!m || !asStr(m.date)) return null;
          return {
            id: asStr(m.id) || `blk-${idx + 1}`,
            date: asStr(m.date),
            isFullDay: m.isFullDay === true,
            startTime: asStr(m.startTime, "09:00"),
            endTime: asStr(m.endTime, "18:00"),
            professionalName: asStr(m.professionalName),
            reason: asStr(m.reason),
          };
        })
        .filter((b): b is TimeBlock => b !== null)
    : [];

  const clientNotes: Record<string, string> = {};
  const rawNotes = asRecord(raw.clientNotes);
  if (rawNotes) {
    for (const [k, v] of Object.entries(rawNotes)) {
      const val = asStr(v);
      if (k.trim() && val) clientNotes[k.trim()] = val;
    }
  }

  const reviews: BarberReview[] = Array.isArray(raw.reviews)
    ? raw.reviews
        .map((item, idx): BarberReview | null => {
          const m = asRecord(item);
          if (!m) return null;
          return {
            id: asStr(m.id) || `rev-${idx + 1}`,
            authorName: asStr(m.authorName, "Cliente"),
            rating: asNum(m.rating, 5),
            comment: asStr(m.comment),
            authorImageUrl: asStr(m.authorImageUrl),
            barberReply: asStr(m.barberReply) || undefined,
            barberReplyAt:
              typeof m.barberReplyAt === "string" ? m.barberReplyAt : undefined,
            createdAt:
              typeof m.createdAt === "string" ? m.createdAt : undefined,
          };
        })
        .filter((r): r is BarberReview => r !== null)
    : [];

  return {
    id: asStr(raw.id) || docId,
    ownerId: asStr(raw.ownerId) || docId,
    name: asStr(raw.name, "Minha Barbearia"),
    subtitle: asStr(raw.subtitle),
    aboutText: asStr(raw.aboutText),
    imageUrl: asStr(raw.imageUrl),
    phoneNumber: asStr(raw.phoneNumber),
    address: asStr(raw.address),
    neighborhood: asStr(raw.neighborhood),
    city: asStr(raw.city),
    cep: asStr(raw.cep),
    latitude: typeof raw.latitude === "number" ? raw.latitude : null,
    longitude: typeof raw.longitude === "number" ? raw.longitude : null,
    isSoloBarber: raw.isSoloBarber !== false,
    isOpen: raw.isOpen !== false,
    onboardingCompleted: raw.onboardingCompleted === true,
    categories: Array.isArray(raw.categories)
      ? raw.categories.map((c) => asStr(c)).filter(Boolean)
      : ["Corte", "Barba"],
    workingHours,
    services,
    team,
    timeBlocks,
    clientNotes,
    cancellationPolicyHours: Math.max(
      0,
      Math.round(asNum(raw.cancellationPolicyHours, 2))
    ),
    requireConfirmation: raw.requireConfirmation === true,
    manualStatusOverride:
      typeof raw.manualStatusOverride === "string"
        ? raw.manualStatusOverride
        : null,
    manualStatusDate:
      typeof raw.manualStatusDate === "string" ? raw.manualStatusDate : null,
    portfolioImages: Array.isArray(raw.portfolioImages)
      ? raw.portfolioImages.map((u) => asStr(u)).filter(Boolean).slice(0, 6)
      : [],
    rating: asNum(raw.rating, 0),
    reviewsCount: Math.round(asNum(raw.reviewsCount, reviews.length)),
    reviews,
  };
}

function mapAppointment(
  raw: Record<string, unknown>,
  docId: string
): Appointment {
  const statusStr = asStr(raw.status, "pending") as BookingStatus;
  const validStatuses: BookingStatus[] = [
    "pending",
    "confirmed",
    "inProgress",
    "completed",
    "cancelled",
    "noShow",
  ];
  const status = validStatuses.includes(statusStr) ? statusStr : "pending";

  return {
    id: asStr(raw.id) || docId,
    barberShopId: asStr(raw.barberShopId),
    barberShopName: asStr(raw.barberShopName),
    clientId: asStr(raw.clientId),
    clientName: asStr(raw.clientName, "Cliente"),
    clientPhone: asStr(raw.clientPhone),
    servicesSummary: asStr(raw.servicesSummary),
    totalPrice: asNum(raw.totalPrice, 0),
    totalDurationMinutes: Math.max(
      10,
      Math.round(asNum(raw.totalDurationMinutes, 30))
    ),
    scheduledDate: asStr(raw.scheduledDate, formatDateKey(new Date())),
    scheduledTime: asStr(raw.scheduledTime, "09:00"),
    professionalName: asStr(raw.professionalName),
    paymentMethod: asStr(raw.paymentMethod, "store"),
    notes: asStr(raw.notes),
    status,
    reviewed: raw.reviewed === true,
    reviewDismissed: raw.reviewDismissed === true,
  };
}

export function watchMyBarberProfile(
  ownerId: string,
  onData: (profile: BarberProfile | null) => void,
  onError?: (err: Error) => void
): Unsubscribe {
  const db = getFirebaseDb();
  return onSnapshot(
    doc(db, "barbers", ownerId),
    (snap) => {
      if (!snap.exists()) {
        onData(null);
        return;
      }
      onData(mapBarberProfile(snap.data() as Record<string, unknown>, snap.id));
    },
    (err) => onError?.(err)
  );
}

export function watchBarberAppointments(
  barberShopId: string,
  onData: (appointments: Appointment[]) => void,
  onError?: (err: Error) => void
): Unsubscribe {
  const db = getFirebaseDb();
  const q = query(
    collection(db, "appointments"),
    where("barberShopId", "==", barberShopId)
  );

  return onSnapshot(
    q,
    (snapshot) => {
      const items = snapshot.docs.map((d) =>
        mapAppointment(d.data() as Record<string, unknown>, d.id)
      );
      items.sort((a, b) => {
        const dateCmp = a.scheduledDate.localeCompare(b.scheduledDate);
        if (dateCmp !== 0) return dateCmp;
        return a.scheduledTime.localeCompare(b.scheduledTime);
      });
      onData(items);
    },
    (err) => onError?.(err)
  );
}

export async function saveBarberProfilePatch(
  profile: BarberProfile
): Promise<void> {
  const db = getFirebaseDb();
  const { weekdayHours, weekendHours } = buildHoursSummaries(
    profile.workingHours
  );
  const serializedHours: Record<DayKey, DayWorkingHours> = {
    ...profile.workingHours,
  };

  await updateDoc(doc(db, "barbers", profile.ownerId), {
    name: profile.name.trim(),
    subtitle: profile.subtitle.trim(),
    aboutText: profile.aboutText.trim(),
    phoneNumber: profile.phoneNumber.trim(),
    address: profile.address.trim(),
    neighborhood: profile.neighborhood.trim(),
    city: profile.city.trim(),
    cep: profile.cep.trim(),
    isSoloBarber: profile.isSoloBarber,
    isOpen: profile.isOpen,
    categories: profile.categories,
    workingHours: serializedHours,
    services: profile.services,
    team: profile.team,
    timeBlocks: profile.timeBlocks,
    clientNotes: profile.clientNotes,
    cancellationPolicyHours: profile.cancellationPolicyHours,
    requireConfirmation: profile.requireConfirmation,
    manualStatusOverride: profile.manualStatusOverride ?? null,
    manualStatusDate: profile.manualStatusDate ?? null,
    weekdayHours,
    weekendHours,
    updatedAt: serverTimestamp(),
  });
}

export async function toggleManualShopOpenStatus(
  profile: BarberProfile,
  nextOpen: boolean
): Promise<void> {
  const db = getFirebaseDb();
  const todayKey = formatDateKey(new Date());
  await updateDoc(doc(db, "barbers", profile.ownerId), {
    isOpen: nextOpen,
    manualStatusOverride: nextOpen ? "open" : "closed",
    manualStatusDate: todayKey,
    updatedAt: serverTimestamp(),
  });
}

export async function resetManualShopStatus(
  profile: BarberProfile
): Promise<void> {
  const db = getFirebaseDb();
  await updateDoc(doc(db, "barbers", profile.ownerId), {
    isOpen: profile.isOpen,
    manualStatusOverride: null,
    manualStatusDate: null,
    updatedAt: serverTimestamp(),
  });
}

export async function saveClientNote(
  profile: BarberProfile,
  clientKey: string,
  note: string
): Promise<void> {
  const updated = { ...profile.clientNotes };
  const trimmed = note.trim();
  if (trimmed) {
    updated[clientKey] = trimmed;
  } else {
    delete updated[clientKey];
  }
  await saveBarberProfilePatch({ ...profile, clientNotes: updated });
}

export async function replyToBarberReview(params: {
  barberShopId: string;
  reviewId: string;
  reply: string;
}): Promise<void> {
  const db = getFirebaseDb();
  const shopRef = doc(db, "barbers", params.barberShopId);
  const trimmed = params.reply.trim();

  await runTransaction(db, async (tx) => {
    const snap = await tx.get(shopRef);
    if (!snap.exists()) return;
    const rawReviews = snap.data().reviews;
    if (!Array.isArray(rawReviews)) return;

    const updatedReviews = rawReviews.map((item) => {
      const m = asRecord(item);
      if (!m || m.id !== params.reviewId) return item;
      const copy = { ...m };
      if (!trimmed) {
        delete copy.barberReply;
        delete copy.barberReplyAt;
      } else {
        copy.barberReply = trimmed;
        copy.barberReplyAt = new Date().toISOString();
      }
      return copy;
    });

    tx.update(shopRef, {
      reviews: updatedReviews,
      updatedAt: serverTimestamp(),
    });
  });
}

export async function updateAppointmentStatus(params: {
  appointment: Appointment;
  nextStatus: BookingStatus;
  isSoloBarber: boolean;
}): Promise<void> {
  const db = getFirebaseDb();
  const { appointment, nextStatus, isSoloBarber } = params;
  const batch = writeBatch(db);

  const apptRef = doc(db, "appointments", appointment.id);
  const occupiedRef = doc(
    db,
    "barbers",
    appointment.barberShopId,
    "occupiedSlots",
    appointment.id
  );

  batch.update(apptRef, {
    status: nextStatus,
    updatedAt: serverTimestamp(),
  });

  if (ACTIVE_STATUSES.has(nextStatus)) {
    batch.set(occupiedRef, {
      appointmentId: appointment.id,
      barberShopId: appointment.barberShopId,
      scheduledDate: appointment.scheduledDate,
      scheduledTime: appointment.scheduledTime,
      totalDurationMinutes: appointment.totalDurationMinutes,
      professionalName: appointment.professionalName,
      status: nextStatus,
      updatedAt: serverTimestamp(),
    });
  } else {
    batch.delete(occupiedRef);
    const lockId = buildSlotLockId({
      dateKey: appointment.scheduledDate,
      scheduledTime: appointment.scheduledTime,
      professionalName: appointment.professionalName,
      isSoloBarber,
    });
    const lockRef = doc(
      db,
      "barbers",
      appointment.barberShopId,
      "slotLocks",
      lockId
    );
    const lockSnap = await getDoc(lockRef);
    if (lockSnap.exists() && lockSnap.data().appointmentId === appointment.id) {
      batch.delete(lockRef);
    }
  }

  await batch.commit();
}

export async function createManualAppointment(params: {
  profile: BarberProfile;
  existingAppointments: Appointment[];
  clientName: string;
  clientPhone: string;
  servicesSummary: string;
  totalPrice: number;
  totalDurationMinutes: number;
  scheduledDate: string;
  scheduledTime: string;
  professionalName: string;
  notes: string;
}): Promise<void> {
  const db = getFirebaseDb();
  const { profile } = params;
  const teamNames = profile.team.filter((m) => m.isActive).map((m) => m.name);
  const normalizedProf = params.professionalName.trim();
  const isAnyBarber =
    !normalizedProf || normalizedProf.toLowerCase() === "primeiro disponível";

  const conflict = findAppointmentConflict({
    dateKey: params.scheduledDate,
    startTime: params.scheduledTime,
    durationMinutes: params.totalDurationMinutes,
    appointments: params.existingAppointments,
    isSoloBarber: profile.isSoloBarber,
    professionalName: isAnyBarber ? null : normalizedProf,
    teamMemberNames: teamNames,
  });

  if (conflict) {
    throw new Error(
      `Já existe um atendimento (${conflict.clientName} às ${conflict.scheduledTime}) nesse horário.`
    );
  }

  const apptRef = doc(collection(db, "appointments"));
  const apptId = apptRef.id;
  const occupiedRef = doc(db, "barbers", profile.id, "occupiedSlots", apptId);
  const useAtomicLock = profile.isSoloBarber || !isAnyBarber;
  const lockId = buildSlotLockId({
    dateKey: params.scheduledDate,
    scheduledTime: params.scheduledTime,
    professionalName: normalizedProf,
    isSoloBarber: profile.isSoloBarber,
  });
  const lockRef = doc(db, "barbers", profile.id, "slotLocks", lockId);

  await runTransaction(db, async (tx) => {
    if (useAtomicLock) {
      const lockSnap = await tx.get(lockRef);
      if (
        lockSnap.exists() &&
        lockSnap.data().active === true &&
        lockSnap.data().appointmentId !== apptId
      ) {
        throw new Error("Este horário acabou de ser reservado.");
      }
    }

    tx.set(apptRef, {
      id: apptId,
      barberShopId: profile.id,
      barberShopName: profile.name,
      clientId: `manual_${Date.now()}`,
      clientName: params.clientName.trim(),
      clientPhone: params.clientPhone.trim(),
      servicesSummary: params.servicesSummary.trim(),
      totalPrice: params.totalPrice,
      totalDurationMinutes: params.totalDurationMinutes,
      scheduledDate: params.scheduledDate,
      scheduledTime: params.scheduledTime.trim(),
      professionalName: isAnyBarber ? "Primeiro disponível" : normalizedProf,
      paymentMethod: "store",
      notes: params.notes.trim(),
      status: "confirmed",
      reviewed: false,
      reviewDismissed: false,
      createdAt: serverTimestamp(),
      updatedAt: serverTimestamp(),
    });

    tx.set(occupiedRef, {
      appointmentId: apptId,
      barberShopId: profile.id,
      scheduledDate: params.scheduledDate,
      scheduledTime: params.scheduledTime.trim(),
      totalDurationMinutes: params.totalDurationMinutes,
      professionalName: isAnyBarber ? "Primeiro disponível" : normalizedProf,
      status: "confirmed",
      updatedAt: serverTimestamp(),
    });

    if (useAtomicLock) {
      tx.set(lockRef, {
        appointmentId: apptId,
        active: true,
        scheduledDate: params.scheduledDate,
        scheduledTime: params.scheduledTime.trim(),
        updatedAt: serverTimestamp(),
      });
    }
  });
}
