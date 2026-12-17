import { useMemo, useState } from "react";
import {
  ArrowRight,
  CheckCircle,
  Clock,
  Plus,
  Star,
} from "@phosphor-icons/react";
import {
  Bar,
  BarChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import { toast } from "sonner";
import { calculateFinancialSummary } from "@/domain/financial";
import {
  formatDayRange,
  keyForDate,
  resolveEffectiveOpenStatus,
} from "@/domain/working-hours";
import { cn } from "@/lib/cn";
import { formatCurrency, formatDateKey, formatDuration } from "@/lib/format";
import {
  resetManualShopStatus,
  toggleManualShopOpenStatus,
  updateAppointmentStatus,
} from "@/services/barber-data.service";
import {
  ACTIVE_STATUSES,
  STATUS_LABELS,
  type Appointment,
  type BarberProfile,
  type BookingStatus,
} from "@/types/barber";
import type { DesktopTab } from "@/components/layout/DesktopSidebar";

interface DashboardViewProps {
  profile: BarberProfile;
  appointments: Appointment[];
  onNavigate: (tab: DesktopTab) => void;
  onOpenManualModal: () => void;
}

export function DashboardView({
  profile,
  appointments,
  onNavigate,
  onOpenManualModal,
}: DashboardViewProps) {
  const [togglingStatus, setTogglingStatus] = useState(false);
  const [updatingApptId, setUpdatingApptId] = useState<string | null>(null);

  const now = new Date();
  const todayKey = formatDateKey(now);
  const todayHours = profile.workingHours[keyForDate(now)];
  const openStatus = resolveEffectiveOpenStatus(profile, now);

  const financialToday = useMemo(
    () =>
      calculateFinancialSummary({
        appointments,
        period: "today",
        team: profile.team,
        now,
      }),
    [appointments, profile.team]
  );

  const todayAppointments = useMemo(
    () =>
      appointments
        .filter((a) => a.scheduledDate === todayKey)
        .sort((a, b) => a.scheduledTime.localeCompare(b.scheduledTime)),
    [appointments, todayKey]
  );

  const activeToday = useMemo(
    () => todayAppointments.filter((a) => ACTIVE_STATUSES.has(a.status)),
    [todayAppointments]
  );

  const nextInChair = activeToday[0] ?? null;

  const counts = useMemo(() => {
    let pending = 0;
    let confirmed = 0;
    let inProgress = 0;
    let completed = 0;
    for (const a of todayAppointments) {
      if (a.status === "pending") pending++;
      else if (a.status === "confirmed") confirmed++;
      else if (a.status === "inProgress") inProgress++;
      else if (a.status === "completed") completed++;
    }
    return { pending, confirmed, inProgress, completed };
  }, [todayAppointments]);

  async function handleToggleOpen() {
    setTogglingStatus(true);
    try {
      await toggleManualShopOpenStatus(profile, !openStatus.isOpen);
      toast.success(
        !openStatus.isOpen
          ? "Barbearia marcada como ABERTA manualmente."
          : "Barbearia marcada como FECHADA manualmente."
      );
    } catch {
      toast.error("Não foi possível alterar o status agora.");
    } finally {
      setTogglingStatus(false);
    }
  }

  async function handleResetAuto() {
    setTogglingStatus(true);
    try {
      await resetManualShopStatus(profile);
      toast.success("Abertura voltou ao modo automático pelo horário.");
    } catch {
      toast.error("Não foi possível restaurar o modo automático.");
    } finally {
      setTogglingStatus(false);
    }
  }

  async function handleQuickStatus(appt: Appointment, nextStatus: BookingStatus) {
    setUpdatingApptId(appt.id);
    try {
      await updateAppointmentStatus({
        appointment: appt,
        nextStatus,
        isSoloBarber: profile.isSoloBarber,
      });
      toast.success(`Status atualizado: ${STATUS_LABELS[nextStatus]}.`);
    } catch {
      toast.error("Erro ao atualizar o agendamento.");
    } finally {
      setUpdatingApptId(null);
    }
  }

  const formattedDateHeading = new Intl.DateTimeFormat("pt-BR", {
    weekday: "long",
    day: "2-digit",
    month: "long",
  }).format(now);

  return (
    <div className="space-y-6">
      {/* Header Row */}
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-line pb-5">
        <div>
          <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
            {formattedDateHeading}
          </p>
          <h1 className="mt-1 font-display text-2xl font-bold tracking-tight text-ink sm:text-[28px]">
            {profile.name}
          </h1>
          <div className="mt-2.5 flex items-center gap-2.5">
            <span className="precision-rule" />
            <span className="text-xs text-ink-muted">
              Painel operacional em tempo real
            </span>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <button
            type="button"
            onClick={onOpenManualModal}
            className="inline-flex h-10 items-center gap-2 rounded-lg bg-brand-orange px-4 text-xs font-bold tracking-wide text-white transition-colors hover:bg-brand-orange-hover active:scale-[0.99]"
          >
            <Plus size={16} weight="bold" />
            Novo encaixe
          </button>
        </div>
      </div>

      {/* Unified Architectural KPI Bar */}
      <div className="grid grid-cols-1 divide-y divide-line rounded-xl border border-line bg-surface sm:grid-cols-2 sm:divide-y-0 xl:grid-cols-4 xl:divide-x">
        <div className="p-5 sm:border-b sm:border-r sm:border-line xl:border-b-0 xl:border-r-0">
          <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
            Faturamento hoje
          </p>
          <p className="mt-2 font-display text-2xl font-bold tracking-tight text-ink">
            {formatCurrency(financialToday.completedRevenue)}
          </p>
          <p className="mt-1.5 text-xs text-ink-muted">
            Previsto:{" "}
            <strong className="font-semibold text-brand-orange">
              {formatCurrency(financialToday.projectedRevenue)}
            </strong>
          </p>
        </div>

        <div className="p-5 sm:border-b sm:border-line xl:border-b-0">
          <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
            Atendimentos hoje
          </p>
          <p className="mt-2 font-display text-2xl font-bold tracking-tight text-ink">
            {todayAppointments.length}
          </p>
          <p className="mt-1.5 text-xs text-ink-muted">
            {activeToday.length} ativos · {counts.completed} concluídos
          </p>
        </div>

        <div className="p-5 sm:border-r sm:border-line xl:border-r-0">
          <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
            Ticket médio hoje
          </p>
          <p className="mt-2 font-display text-2xl font-bold tracking-tight text-ink">
            {formatCurrency(financialToday.averageTicket)}
          </p>
          <p className="mt-1.5 text-xs text-ink-muted">
            {profile.isSoloBarber
              ? "Barbeiro Autônomo"
              : `${profile.team.filter((m) => m.isActive).length} profissionais ativos`}
          </p>
        </div>

        <div className="p-5">
          <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
            Avaliação média
          </p>
          <div className="mt-2 flex items-baseline gap-2">
            <p className="font-display text-2xl font-bold tracking-tight text-ink">
              {profile.rating > 0 ? profile.rating.toFixed(1) : "—"}
            </p>
            {profile.rating > 0 && (
              <Star size={16} weight="fill" className="text-brand-orange" />
            )}
          </div>
          <p className="mt-1.5 text-xs text-ink-muted">
            {profile.reviewsCount}{" "}
            {profile.reviewsCount === 1 ? "avaliação" : "avaliações"}
          </p>
        </div>
      </div>

      {/* Main 2-column Desktop Grid */}
      <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
        {/* Left 8 cols */}
        <div className="space-y-6 xl:col-span-8">
          {/* Next in chair highlight */}
          {nextInChair && (
            <div className="flex flex-wrap items-center justify-between gap-4 rounded-xl bg-brand-orange p-5 text-white">
              <div className="flex items-center gap-4">
                <div className="flex h-14 w-[70px] flex-col items-center justify-center rounded-lg bg-brand-purple text-white">
                  <Clock size={14} weight="bold" className="text-brand-orange-light" />
                  <span className="mt-0.5 font-display text-base font-bold tracking-tight">
                    {nextInChair.scheduledTime}
                  </span>
                </div>
                <div>
                  <span className="inline-block rounded border border-white/30 bg-white/10 px-2 py-0.5 text-[10px] font-bold uppercase tracking-[0.12em]">
                    Próximo da cadeira
                  </span>
                  <h2 className="mt-1.5 font-display text-xl font-bold tracking-tight">
                    {nextInChair.clientName}
                  </h2>
                  <p className="mt-0.5 text-xs text-white/90">
                    {nextInChair.servicesSummary} ·{" "}
                    {formatDuration(nextInChair.totalDurationMinutes)} ·{" "}
                    <strong className="font-semibold">
                      {formatCurrency(nextInChair.totalPrice)}
                    </strong>
                  </p>
                </div>
              </div>

              <div className="flex items-center gap-2">
                {nextInChair.status === "pending" && (
                  <button
                    type="button"
                    disabled={updatingApptId === nextInChair.id}
                    onClick={() => handleQuickStatus(nextInChair, "confirmed")}
                    className="h-10 rounded-lg bg-white px-4 text-xs font-bold text-brand-purple transition-colors hover:bg-canvas disabled:opacity-60"
                  >
                    Confirmar
                  </button>
                )}
                {nextInChair.status === "confirmed" && (
                  <button
                    type="button"
                    disabled={updatingApptId === nextInChair.id}
                    onClick={() => handleQuickStatus(nextInChair, "inProgress")}
                    className="h-10 rounded-lg bg-white px-4 text-xs font-bold text-brand-purple transition-colors hover:bg-canvas disabled:opacity-60"
                  >
                    Iniciar atendimento
                  </button>
                )}
                {nextInChair.status === "inProgress" && (
                  <button
                    type="button"
                    disabled={updatingApptId === nextInChair.id}
                    onClick={() => handleQuickStatus(nextInChair, "completed")}
                    className="inline-flex h-10 items-center gap-1.5 rounded-lg bg-brand-purple px-4 text-xs font-bold text-white transition-colors hover:bg-brand-purple-deep disabled:opacity-60"
                  >
                    <CheckCircle size={15} weight="fill" />
                    Concluir agora
                  </button>
                )}
              </div>
            </div>
          )}

          {/* 7-day Revenue Chart */}
          <div className="rounded-xl border border-line bg-surface p-6">
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <div className="flex items-center gap-2.5">
                  <span className="precision-rule" />
                  <h2 className="font-display text-base font-bold text-ink">
                    Faturamento dos últimos 7 dias
                  </h2>
                </div>
                <p className="mt-1 text-xs text-ink-muted">
                  Acumulado no período:{" "}
                  <strong className="font-semibold text-brand-orange">
                    {formatCurrency(
                      financialToday.lastSevenDays.reduce(
                        (s, p) => s + p.amount,
                        0
                      )
                    )}
                  </strong>
                </p>
              </div>
              <button
                type="button"
                onClick={() => onNavigate("financial")}
                className="inline-flex items-center gap-1.5 rounded-lg border border-line px-3 py-1.5 text-xs font-bold text-ink transition-colors hover:border-brand-orange/50 hover:text-brand-orange"
              >
                Abrir financeiro
                <ArrowRight size={13} weight="bold" />
              </button>
            </div>

            <div className="mt-5 h-56 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={financialToday.lastSevenDays}>
                  <XAxis
                    dataKey="label"
                    axisLine={false}
                    tickLine={false}
                    tick={{ fill: "#8B879C", fontSize: 12 }}
                  />
                  <YAxis
                    axisLine={false}
                    tickLine={false}
                    tick={{ fill: "#8B879C", fontSize: 11 }}
                    tickFormatter={(v) => `R$${v}`}
                    width={54}
                  />
                  <Tooltip
                    cursor={{ fill: "rgba(217, 95, 24, 0.08)" }}
                    formatter={(val) => [
                      formatCurrency(Number(val ?? 0)),
                      "Faturamento",
                    ]}
                    contentStyle={{
                      backgroundColor: "#161028",
                      border: "1px solid #2C283D",
                      borderRadius: "8px",
                      color: "#F5F3EF",
                      fontSize: "12px",
                    }}
                  />
                  <Bar
                    dataKey="amount"
                    fill="#D95F18"
                    radius={[4, 4, 0, 0]}
                    maxBarSize={38}
                  />
                </BarChart>
              </ResponsiveContainer>
            </div>
          </div>

          {/* Today's Agenda Preview */}
          <div className="rounded-xl border border-line bg-surface p-6">
            <div className="flex items-center justify-between gap-3">
              <div className="flex items-center gap-2.5">
                <span className="precision-rule" />
                <h2 className="font-display text-base font-bold text-ink">
                  Próximos clientes de hoje
                </h2>
              </div>
              <button
                type="button"
                onClick={() => onNavigate("agenda")}
                className="inline-flex items-center gap-1.5 text-xs font-bold text-brand-orange hover:underline"
              >
                Ver agenda completa
                <ArrowRight size={13} weight="bold" />
              </button>
            </div>

            {activeToday.length === 0 ? (
              <p className="mt-5 rounded-lg border border-dashed border-line bg-canvas p-6 text-center text-xs text-ink-muted">
                Nenhum agendamento ativo restante para hoje.
              </p>
            ) : (
              <div className="mt-4 divide-y divide-line border-t border-line">
                {activeToday.slice(0, 6).map((appt) => (
                  <div
                    key={appt.id}
                    className="flex flex-wrap items-center justify-between gap-3 py-3.5"
                  >
                    <div className="flex items-center gap-3.5">
                      <span className="rounded bg-brand-purple px-2.5 py-1 font-display text-xs font-bold tracking-tight text-white">
                        {appt.scheduledTime}
                      </span>
                      <div>
                        <p className="text-sm font-bold text-ink">
                          {appt.clientName}
                        </p>
                        <p className="text-xs text-ink-muted">
                          {appt.servicesSummary} ·{" "}
                          {formatCurrency(appt.totalPrice)}
                          {appt.professionalName
                            ? ` · ${appt.professionalName}`
                            : ""}
                        </p>
                      </div>
                    </div>

                    <div className="flex items-center gap-2">
                      <span
                        className={cn(
                          "rounded border px-2 py-0.5 text-[11px] font-bold",
                          appt.status === "pending" &&
                            "border-brand-orange/35 bg-brand-orange/10 text-brand-orange",
                          appt.status === "confirmed" &&
                            "border-line bg-canvas text-ink",
                          appt.status === "inProgress" &&
                            "border-brand-purple/30 bg-brand-purple/10 text-brand-purple dark:border-brand-purple-soft dark:bg-brand-purple-soft/40 dark:text-white"
                        )}
                      >
                        {STATUS_LABELS[appt.status]}
                      </span>
                      {appt.status === "pending" && (
                        <button
                          type="button"
                          disabled={updatingApptId === appt.id}
                          onClick={() => handleQuickStatus(appt, "confirmed")}
                          className="rounded-lg bg-brand-orange px-3 py-1.5 text-xs font-bold text-white transition-colors hover:bg-brand-orange-hover disabled:opacity-50"
                        >
                          Confirmar
                        </button>
                      )}
                      {appt.status !== "pending" && (
                        <button
                          type="button"
                          disabled={updatingApptId === appt.id}
                          onClick={() => handleQuickStatus(appt, "completed")}
                          className="rounded-lg bg-emerald-600 px-3 py-1.5 text-xs font-bold text-white transition-colors hover:bg-emerald-700 disabled:opacity-50"
                        >
                          Concluir
                        </button>
                      )}
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>

        {/* Right 4 cols */}
        <div className="space-y-5 xl:col-span-4">
          {/* Open/Close Status Card */}
          <div className="overflow-hidden rounded-xl border border-line bg-surface">
            <div
              className={cn(
                "h-1 w-full",
                openStatus.isOpen ? "bg-emerald-500" : "bg-red-500"
              )}
            />
            <div className="p-5">
              <div className="flex items-center justify-between gap-3">
                <div>
                  <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                    Operação da casa
                  </p>
                  <h3 className="mt-1 font-display text-base font-bold text-ink">
                    {openStatus.isOpen ? "Barbearia Aberta" : "Barbearia Fechada"}
                  </h3>
                  <p className="mt-0.5 text-xs text-ink-muted">
                    {openStatus.isManual
                      ? "Alterado manualmente hoje"
                      : `Automático (${formatDayRange(todayHours)})`}
                  </p>
                </div>

                <button
                  type="button"
                  disabled={togglingStatus}
                  onClick={handleToggleOpen}
                  aria-label="Alternar status aberta ou fechada"
                  className={cn(
                    "relative h-7 w-12 shrink-0 rounded-full transition-colors",
                    openStatus.isOpen ? "bg-emerald-600" : "bg-ink-subtle/40"
                  )}
                >
                  <span
                    className={cn(
                      "absolute top-1 h-5 w-5 rounded-full bg-white transition-transform",
                      openStatus.isOpen ? "left-6" : "left-1"
                    )}
                  />
                </button>
              </div>

              {openStatus.isManual && (
                <button
                  type="button"
                  disabled={togglingStatus}
                  onClick={handleResetAuto}
                  className="mt-4 w-full rounded-lg border border-line bg-canvas py-2 text-xs font-semibold text-ink-muted transition-colors hover:border-brand-orange/40 hover:text-ink"
                >
                  Voltar ao horário automático
                </button>
              )}
            </div>
          </div>

          {/* Today Status Breakdown — Hairline 2x2 Matrix */}
          <div className="rounded-xl border border-line bg-surface">
            <div className="flex items-center gap-2.5 border-b border-line px-5 py-3.5">
              <span className="precision-rule" />
              <h3 className="font-display text-sm font-bold text-ink">
                Resumo de hoje
              </h3>
            </div>
            <div className="grid grid-cols-2 divide-x divide-line">
              <div className="border-b border-line p-4">
                <span className="text-[10.5px] font-bold uppercase tracking-[0.1em] text-ink-subtle">
                  Pendentes
                </span>
                <p className="mt-1 font-display text-2xl font-bold text-brand-orange">
                  {counts.pending}
                </p>
              </div>
              <div className="border-b border-line p-4">
                <span className="text-[10.5px] font-bold uppercase tracking-[0.1em] text-ink-subtle">
                  Confirmados
                </span>
                <p className="mt-1 font-display text-2xl font-bold text-ink">
                  {counts.confirmed}
                </p>
              </div>
              <div className="p-4">
                <span className="text-[10.5px] font-bold uppercase tracking-[0.1em] text-ink-subtle">
                  Na cadeira
                </span>
                <p className="mt-1 font-display text-2xl font-bold text-brand-purple dark:text-brand-orange-light">
                  {counts.inProgress}
                </p>
              </div>
              <div className="p-4">
                <span className="text-[10.5px] font-bold uppercase tracking-[0.1em] text-ink-subtle">
                  Concluídos
                </span>
                <p className="mt-1 font-display text-2xl font-bold text-emerald-600 dark:text-emerald-400">
                  {counts.completed}
                </p>
              </div>
            </div>
          </div>

          {/* Shop Quick Specs */}
          <div className="rounded-xl border border-line bg-surface">
            <div className="flex items-center gap-2.5 border-b border-line px-5 py-3.5">
              <span className="precision-rule" />
              <h3 className="font-display text-sm font-bold text-ink">
                Configuração ativa
              </h3>
            </div>
            <div className="divide-y divide-line px-5 text-xs">
              <div className="flex justify-between gap-2 py-3">
                <span className="text-ink-muted">Horário de hoje</span>
                <span className="font-semibold text-ink">
                  {formatDayRange(todayHours)}
                </span>
              </div>
              <div className="flex justify-between gap-2 py-3">
                <span className="text-ink-muted">Agendamento</span>
                <span className="font-semibold text-ink">
                  {profile.requireConfirmation
                    ? "Confirmação manual"
                    : "Direto (automático)"}
                </span>
              </div>
              <div className="flex justify-between gap-2 py-3">
                <span className="text-ink-muted">Cancelamento</span>
                <span className="font-semibold text-ink">
                  {profile.cancellationPolicyHours > 0
                    ? `${profile.cancellationPolicyHours}h de antecedência`
                    : "Livre"}
                </span>
              </div>
              <div className="flex justify-between gap-2 py-3">
                <span className="text-ink-muted">Serviços ativos</span>
                <span className="font-semibold text-ink">
                  {profile.services.filter((s) => s.isActive).length}
                </span>
              </div>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
