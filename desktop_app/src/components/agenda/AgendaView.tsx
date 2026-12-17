import { useMemo, useState } from "react";
import {
  CalendarX,
  CheckCircle,
  MagnifyingGlass,
  Plus,
  Prohibit,
  UserMinus,
  WhatsappLogo,
} from "@phosphor-icons/react";
import { toast } from "sonner";
import { cn } from "@/lib/cn";
import { openExternalUrl } from "@/lib/electron-bridge";
import {
  buildWhatsAppUrl,
  formatCurrency,
  formatDateBR,
  formatDateKey,
  formatDuration,
} from "@/lib/format";
import { updateAppointmentStatus } from "@/services/barber-data.service";
import {
  ACTIVE_STATUSES,
  STATUS_LABELS,
  type Appointment,
  type BarberProfile,
  type BookingStatus,
} from "@/types/barber";

type DateFilter = "today" | "upcoming" | "all";
type StatusTab = "active" | "history";

interface AgendaViewProps {
  profile: BarberProfile;
  appointments: Appointment[];
  onOpenManualModal: () => void;
  onGoToTimeBlocks: () => void;
}

export function AgendaView({
  profile,
  appointments,
  onOpenManualModal,
  onGoToTimeBlocks,
}: AgendaViewProps) {
  const [dateFilter, setDateFilter] = useState<DateFilter>("today");
  const [statusTab, setStatusTab] = useState<StatusTab>("active");
  const [search, setSearch] = useState("");
  const [profFilter, setProfFilter] = useState<string>("all");
  const [busyId, setBusyId] = useState<string | null>(null);

  const todayKey = formatDateKey(new Date());

  const filtered = useMemo(() => {
    const q = search.trim().toLowerCase();

    return appointments.filter((a) => {
      const isActive = ACTIVE_STATUSES.has(a.status);
      if (statusTab === "active" && !isActive) return false;
      if (statusTab === "history" && isActive) return false;

      if (dateFilter === "today" && a.scheduledDate !== todayKey) return false;
      if (dateFilter === "upcoming" && a.scheduledDate < todayKey) return false;

      if (
        profFilter !== "all" &&
        a.professionalName.trim().toLowerCase() !== profFilter.toLowerCase()
      ) {
        return false;
      }

      if (!q) return true;
      return (
        a.clientName.toLowerCase().includes(q) ||
        a.servicesSummary.toLowerCase().includes(q) ||
        a.clientPhone.includes(q)
      );
    });
  }, [appointments, statusTab, dateFilter, profFilter, search, todayKey]);

  const activeCount = useMemo(
    () =>
      appointments.filter((a) => {
        if (!ACTIVE_STATUSES.has(a.status)) return false;
        if (dateFilter === "today") return a.scheduledDate === todayKey;
        if (dateFilter === "upcoming") return a.scheduledDate >= todayKey;
        return true;
      }).length,
    [appointments, dateFilter, todayKey]
  );

  const historyCount = useMemo(
    () =>
      appointments.filter((a) => {
        if (ACTIVE_STATUSES.has(a.status)) return false;
        if (dateFilter === "today") return a.scheduledDate === todayKey;
        if (dateFilter === "upcoming") return a.scheduledDate >= todayKey;
        return true;
      }).length,
    [appointments, dateFilter, todayKey]
  );

  async function handleStatus(appt: Appointment, nextStatus: BookingStatus) {
    setBusyId(appt.id);
    try {
      await updateAppointmentStatus({
        appointment: appt,
        nextStatus,
        isSoloBarber: profile.isSoloBarber,
      });
      toast.success(`Agendamento atualizado: ${STATUS_LABELS[nextStatus]}.`);
    } catch {
      toast.error("Não foi possível atualizar o agendamento.");
    } finally {
      setBusyId(null);
    }
  }

  const teamNames = profile.team.filter((m) => m.isActive).map((m) => m.name);

  return (
    <div className="space-y-6">
      {/* Header */}
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-line pb-5">
        <div>
          <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
            Recepção & Horários
          </p>
          <h1 className="mt-1 font-display text-2xl font-bold tracking-tight text-ink sm:text-[28px]">
            Agenda de Clientes
          </h1>
          <div className="mt-2 flex items-center gap-2.5">
            <span className="precision-rule" />
            <p className="text-xs text-ink-muted">
              Sincronizada em tempo real com os agendamentos do aplicativo.
            </p>
          </div>
        </div>

        <div className="flex items-center gap-2.5">
          <button
            type="button"
            onClick={onGoToTimeBlocks}
            className="inline-flex h-10 items-center gap-2 rounded-lg border border-line bg-surface px-4 text-xs font-bold text-ink transition-colors hover:border-brand-orange/50 hover:text-brand-orange"
          >
            <CalendarX size={16} weight="bold" className="text-brand-orange" />
            Folgas
          </button>
          <button
            type="button"
            onClick={onOpenManualModal}
            className="inline-flex h-10 items-center gap-2 rounded-lg bg-brand-orange px-4 text-xs font-bold tracking-wide text-white transition-colors hover:bg-brand-orange-hover"
          >
            <Plus size={16} weight="bold" />
            Novo encaixe
          </button>
        </div>
      </div>

      {/* Filter Toolbar */}
      <div className="flex flex-wrap items-center gap-3 rounded-xl border border-line bg-surface p-3">
        {/* Date filter segment */}
        <div className="flex items-center gap-1 rounded-lg border border-line bg-canvas p-1">
          {(
            [
              ["today", "Hoje"],
              ["upcoming", "Próximos"],
              ["all", "Todos"],
            ] as const
          ).map(([val, label]) => (
            <button
              key={val}
              type="button"
              onClick={() => setDateFilter(val)}
              className={cn(
                "rounded-md px-3 py-1.5 text-xs font-bold transition-colors",
                dateFilter === val
                  ? "bg-brand-orange text-white"
                  : "text-ink-muted hover:text-ink"
              )}
            >
              {label}
            </button>
          ))}
        </div>

        {/* Active / History tabs */}
        <div className="flex items-center gap-1 rounded-lg border border-line bg-canvas p-1">
          <button
            type="button"
            onClick={() => setStatusTab("active")}
            className={cn(
              "rounded-md px-3 py-1.5 text-xs font-bold transition-colors",
              statusTab === "active"
                ? "bg-brand-purple text-white"
                : "text-ink-muted hover:text-ink"
            )}
          >
            Ativos ({activeCount})
          </button>
          <button
            type="button"
            onClick={() => setStatusTab("history")}
            className={cn(
              "rounded-md px-3 py-1.5 text-xs font-bold transition-colors",
              statusTab === "history"
                ? "bg-brand-purple text-white"
                : "text-ink-muted hover:text-ink"
            )}
          >
            Histórico ({historyCount})
          </button>
        </div>

        {!profile.isSoloBarber && teamNames.length > 0 && (
          <select
            value={profFilter}
            onChange={(e) => setProfFilter(e.target.value)}
            className="h-9 rounded-lg border border-line bg-canvas px-3 text-xs font-semibold text-ink focus:border-brand-orange focus:outline-none"
          >
            <option value="all">Todos profissionais</option>
            {teamNames.map((n) => (
              <option key={n} value={n}>
                {n}
              </option>
            ))}
          </select>
        )}

        <div className="relative ml-auto min-w-[220px] flex-1 sm:max-w-xs">
          <MagnifyingGlass
            size={15}
            className="pointer-events-none absolute left-3 top-1/2 -translate-y-1/2 text-ink-subtle"
          />
          <input
            type="search"
            value={search}
            onChange={(e) => setSearch(e.target.value)}
            placeholder="Buscar cliente ou serviço..."
            className="h-9 w-full rounded-lg border border-line bg-canvas pl-9 pr-3 text-xs text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
          />
        </div>
      </div>

      {/* Appointments Grid (2 columns on desktop) */}
      {filtered.length === 0 ? (
        <div className="rounded-xl border border-dashed border-line bg-surface p-14 text-center">
          <p className="font-display text-base font-bold text-ink">
            Nenhum agendamento neste filtro
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            Quando um cliente agendar pelo app ou você lançar um encaixe, ele
            aparecerá aqui instantaneamente.
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 xl:grid-cols-2">
          {filtered.map((appt) => {
            const waUrl = buildWhatsAppUrl(
              appt.clientPhone,
              `Olá ${appt.clientName}! Sobre seu agendamento na ${profile.name} em ${formatDateBR(appt.scheduledDate)} às ${appt.scheduledTime}.`
            );
            const isBusy = busyId === appt.id;

            return (
              <article
                key={appt.id}
                className={cn(
                  "flex flex-col justify-between overflow-hidden rounded-xl border border-line border-l-4 bg-surface p-5",
                  appt.status === "pending" && "border-l-brand-orange",
                  appt.status === "confirmed" && "border-l-brand-purple",
                  appt.status === "inProgress" && "border-l-brand-purple-soft",
                  appt.status === "completed" && "border-l-emerald-600",
                  (appt.status === "cancelled" || appt.status === "noShow") &&
                    "border-l-red-500"
                )}
              >
                <div>
                  <div className="flex items-center justify-between gap-2">
                    <div className="flex items-center gap-2.5">
                      <span className="rounded bg-brand-purple px-2.5 py-1 font-display text-xs font-bold tracking-tight text-white">
                        {appt.scheduledTime}
                      </span>
                      <span className="text-xs font-semibold text-ink-muted">
                        {formatDateBR(appt.scheduledDate)}
                      </span>
                    </div>

                    <span
                      className={cn(
                        "rounded border px-2 py-0.5 text-[11px] font-bold",
                        appt.status === "pending" &&
                          "border-brand-orange/35 bg-brand-orange/10 text-brand-orange",
                        appt.status === "confirmed" &&
                          "border-line bg-canvas text-ink",
                        appt.status === "inProgress" &&
                          "border-brand-purple/30 bg-brand-purple/10 text-brand-purple dark:border-brand-purple-soft dark:bg-brand-purple-soft/40 dark:text-white",
                        appt.status === "completed" &&
                          "border-emerald-600/30 bg-emerald-600/10 text-emerald-700 dark:text-emerald-400",
                        (appt.status === "cancelled" ||
                          appt.status === "noShow") &&
                          "border-red-500/30 bg-red-500/10 text-red-600 dark:text-red-400"
                      )}
                    >
                      {STATUS_LABELS[appt.status]}
                    </span>
                  </div>

                  <div className="mt-3.5 flex items-start justify-between gap-3">
                    <div>
                      <h3 className="font-display text-lg font-bold tracking-tight text-ink">
                        {appt.clientName}
                      </h3>
                      <p className="mt-0.5 text-sm font-medium text-ink-muted">
                        {appt.servicesSummary}
                      </p>
                      <p className="mt-1.5 text-xs text-ink-subtle">
                        <strong className="font-semibold text-brand-orange">
                          {formatCurrency(appt.totalPrice)}
                        </strong>{" "}
                        · {formatDuration(appt.totalDurationMinutes)}
                        {appt.professionalName
                          ? ` · ${appt.professionalName}`
                          : ""}
                      </p>
                    </div>

                    {waUrl && (
                      <button
                        type="button"
                        onClick={() => openExternalUrl(waUrl)}
                        title="Chamar no WhatsApp"
                        className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border border-emerald-600/30 bg-emerald-600/10 text-emerald-700 transition-colors hover:bg-emerald-600 hover:text-white dark:text-emerald-400"
                      >
                        <WhatsappLogo size={17} weight="fill" />
                      </button>
                    )}
                  </div>

                  {appt.notes && (
                    <p className="mt-3 rounded-lg border border-line bg-canvas px-3 py-2 text-xs text-ink-muted">
                      Obs.: {appt.notes}
                    </p>
                  )}
                </div>

                {ACTIVE_STATUSES.has(appt.status) && (
                  <div className="mt-4 flex flex-wrap items-center gap-2 border-t border-line pt-4">
                    {appt.status === "pending" && (
                      <button
                        type="button"
                        disabled={isBusy}
                        onClick={() => handleStatus(appt, "confirmed")}
                        className="h-9 flex-1 rounded-lg bg-brand-orange px-3 text-xs font-bold text-white transition-colors hover:bg-brand-orange-hover disabled:opacity-50"
                      >
                        Confirmar
                      </button>
                    )}
                    {appt.status === "confirmed" && (
                      <button
                        type="button"
                        disabled={isBusy}
                        onClick={() => handleStatus(appt, "inProgress")}
                        className="h-9 flex-1 rounded-lg bg-brand-purple px-3 text-xs font-bold text-white transition-colors hover:bg-brand-purple-soft disabled:opacity-50"
                      >
                        Iniciar
                      </button>
                    )}
                    {(appt.status === "confirmed" ||
                      appt.status === "inProgress") && (
                      <button
                        type="button"
                        disabled={isBusy}
                        onClick={() => handleStatus(appt, "completed")}
                        className="inline-flex h-9 flex-1 items-center justify-center gap-1.5 rounded-lg bg-emerald-600 px-3 text-xs font-bold text-white transition-colors hover:bg-emerald-700 disabled:opacity-50"
                      >
                        <CheckCircle size={15} weight="fill" />
                        Concluir
                      </button>
                    )}
                    <button
                      type="button"
                      disabled={isBusy}
                      onClick={() => handleStatus(appt, "noShow")}
                      title="Marcar Não compareceu (No-show)"
                      className="inline-flex h-9 items-center gap-1 rounded-lg border border-line px-3 text-xs font-semibold text-ink-muted transition-colors hover:border-brand-orange/50 hover:text-brand-orange"
                    >
                      <UserMinus size={14} weight="bold" />
                      No-show
                    </button>
                    <button
                      type="button"
                      disabled={isBusy}
                      onClick={() => handleStatus(appt, "cancelled")}
                      title="Cancelar agendamento"
                      className="inline-flex h-9 items-center gap-1 rounded-lg border border-red-500/35 px-3 text-xs font-semibold text-red-600 transition-colors hover:bg-red-500/10 dark:text-red-400"
                    >
                      <Prohibit size={14} weight="bold" />
                      Cancelar
                    </button>
                  </div>
                )}
              </article>
            );
          })}
        </div>
      )}
    </div>
  );
}
