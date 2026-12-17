export type DayKey = "mon" | "tue" | "wed" | "thu" | "fri" | "sat" | "sun";

export interface DayWorkingHours {
  isOpen: boolean;
  openTime: string;
  closeTime: string;
  hasBreak: boolean;
  breakStart: string;
  breakEnd: string;
}

export interface ShopService {
  id: string;
  name: string;
  description: string;
  price: number;
  durationMinutes: number;
  imageUrl: string;
  isActive: boolean;
}

export interface ShopTeamMember {
  id: string;
  name: string;
  role: string;
  commissionPercent: number;
  imageUrl: string;
  isActive: boolean;
  rating: number;
}

export interface TimeBlock {
  id: string;
  date: string; // YYYY-MM-DD
  isFullDay: boolean;
  startTime: string;
  endTime: string;
  professionalName: string;
  reason: string;
}

export interface BarberReview {
  id: string;
  authorName: string;
  rating: number;
  comment: string;
  authorImageUrl: string;
  barberReply?: string;
  barberReplyAt?: string;
  createdAt?: string;
}

export interface BarberProfile {
  id: string;
  ownerId: string;
  name: string;
  subtitle: string;
  aboutText: string;
  imageUrl: string;
  phoneNumber: string;
  address: string;
  neighborhood: string;
  city: string;
  cep: string;
  latitude?: number | null;
  longitude?: number | null;
  isSoloBarber: boolean;
  isOpen: boolean;
  onboardingCompleted: boolean;
  categories: string[];
  workingHours: Record<DayKey, DayWorkingHours>;
  services: ShopService[];
  team: ShopTeamMember[];
  timeBlocks: TimeBlock[];
  clientNotes: Record<string, string>;
  cancellationPolicyHours: number;
  requireConfirmation: boolean;
  manualStatusOverride?: string | null;
  manualStatusDate?: string | null;
  portfolioImages: string[];
  rating: number;
  reviewsCount: number;
  reviews: BarberReview[];
}

export type BookingStatus =
  | "pending"
  | "confirmed"
  | "inProgress"
  | "completed"
  | "cancelled"
  | "noShow";

export const ACTIVE_STATUSES: ReadonlySet<BookingStatus> = new Set([
  "pending",
  "confirmed",
  "inProgress",
]);

export const STATUS_LABELS: Record<BookingStatus, string> = {
  pending: "Aguardando confirmação",
  confirmed: "Confirmado",
  inProgress: "Em atendimento",
  completed: "Concluído",
  cancelled: "Cancelado",
  noShow: "Não compareceu",
};

export interface Appointment {
  id: string;
  barberShopId: string;
  barberShopName: string;
  clientId: string;
  clientName: string;
  clientPhone: string;
  servicesSummary: string;
  totalPrice: number;
  totalDurationMinutes: number;
  scheduledDate: string; // YYYY-MM-DD
  scheduledTime: string; // HH:mm
  professionalName: string;
  paymentMethod: string;
  notes: string;
  status: BookingStatus;
  reviewed: boolean;
  reviewDismissed: boolean;
}

export interface BarberUser {
  uid: string;
  name: string;
  email: string;
  photoUrl?: string;
  role: "barber";
}
