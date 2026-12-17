import { useMemo, useState } from "react";
import {
  ArrowRight,
  CalendarCheck,
  CheckCircle,
  Clock,
  CurrencyDollar,
  Plus,
  Star,
  Storefront,
  Users,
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
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <p className="text-xs font-bold uppercase tracking-wider text-brand-orange">
            {formattedDateHeading}
          </p>
          <h1 className="mt-1 font-display text-2xl font-extrabold text-ink">
            Painel de Gestão — {profile.name}
          </h1>
        </div>

        <div className="flex flex-wrap items-center gap-3">
          <button
            type="button"
            onClick={onOpenManualModal}
            className="inline-flex h-10 items-center gap-2 rounded-xl bg-brand-orange px-4 text-sm font-bold text-white shadow-sm transition-all hover:bg-brand-orange-hover active:scale-[0.98]"
          >
            <Plus size={17} weight="bold" />
            Novo encaixe
          </button>
        </div>
      </div>

      {/* Top KPI Row */}
      <div className="grid grid-cols-1 gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <div className="rounded-2xl border border-line bg-surface p-5">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-ink-muted">
              Faturamento de hoje
            </span>
            <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-emerald-500/15 text-emerald-500">
              <CurrencyDollar size={18} weight="bold" />
            </span>
          </div>
          <p className="mt-2 font-display text-2xl font-extrabold text-ink">
            {formatCurrency(financialToday.completedRevenue)}
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            Previsto ativos:{" "}
            <strong className="text-brand-orange">
              {formatCurrency(financialToday.projectedRevenue)}
            </strong>
          </p>
        </div>

        <div className="rounded-2xl border border-line bg-surface p-5">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-ink-muted">
              Atendimentos hoje
            </span>
            <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-brand-orange/15 text-brand-orange">
              <CalendarCheck size={18} weight="bold" />
            </span>
          </div>
          <p className="mt-2 font-display text-2xl font-extrabold text-ink">
            {todayAppointments.length}
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            {activeToday.length} ativos · {counts.completed} concluídos
          </p>
        </div>

        <div className="rounded-2xl border border-line bg-surface p-5">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-ink-muted">
              Ticket médio hoje
            </span>
            <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-brand-purple/15 text-brand-purple dark:bg-brand-purple-soft/30 dark:text-white">
              <Users size={18} weight="bold" />
            </span>
          </div>
          <p className="mt-2 font-display text-2xl font-extrabold text-ink">
            {formatCurrency(financialToday.averageTicket)}
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            {profile.isSoloBarber
              ? "Barbeiro Autônomo"
              : `${profile.team.filter((m) => m.isActive).length} profissionais ativos`}
          </p>
        </div>

        <div className="rounded-2xl border border-line bg-surface p-5">
          <div className="flex items-center justify-between">
            <span className="text-xs font-semibold text-ink-muted">
              Avaliação da Barbearia
            </span>
            <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-amber-500/15 text-amber-500">
              <Star size={18} weight="fill" />
            </span>
          </div>
          <p className="mt-2 font-display text-2xl font-extrabold text-ink">
            {profile.rating > 0 ? profile.rating.toFixed(1) : "—"}
          </p>
          <p className="mt-1 text-xs text-ink-muted">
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
            <div className="flex flex-wrap items-center justify-between gap-4 rounded-2xl bg-gradient-to-r from-brand-orange to-[#e37300] p-5 text-white shadow-md">
              <div className="flex items-center gap-4">
                <div className="flex h-14 w-16 flex-col items-center justify-center rounded-xl bg-white/18 backdrop-blur-sm">
                  <Clock size={15} weight="bold" />
                  <span className="font-display text-base font-extrabold">
                    {nextInChair.scheduledTime}
                  </span>
                </div>
                <div>
                  <span className="rounded-full bg-white/20 px-2.5 py-0.5 text-[10px] font-extrabold uppercase tracking-wider">
                    Próximo da cadeira
                  </span>
                  <h2 className="mt-1 font-display text-xl font-bold">
                    {nextInChair.clientName}
                  </h2>
                  <p className="text-xs text-white/90">
                    {nextInChair.servicesSummary} ·{" "}
                    {formatDuration(nextInChair.totalDurationMinutes)} ·{" "}
                    {formatCurrency(nextInChair.totalPrice)}
                  </p>
                </div>
              </div>

              <div className="flex items-center gap-2">
                {nextInChair.status === "pending" && (
                  <button
                    type="button"
                    disabled={updatingApptId === nextInChair.id}
                    onClick={() => handleQuickStatus(nextInChair, "confirmed")}
                    className="h-10 rounded-xl bg-white px-4 text-xs font-extrabold text-brand-purple transition-transform hover:scale-[1.02]"
                  >
                    Confirmar
                  </button>
                )}
                {nextInChair.status === "confirmed" && (
                  <button
                    type="button"
                    disabled={updatingApptId === nextInChair.id}
                    onClick={() => handleQuickStatus(nextInChair, "inProgress")}
                    className="h-10 rounded-xl bg-white px-4 text-xs font-extrabold text-brand-purple transition-transform hover:scale-[1.02]"
                  >
                    Iniciar atendimento
                  </button>
                )}
                {nextInChair.status === "inProgress" && (
                  <button
                    type="button"
                    disabled={updatingApptId === nextInChair.id}
                    onClick={() => handleQuickStatus(nextInChair, "completed")}
                    className="inline-flex h-10 items-center gap-1.5 rounded-xl bg-white px-4 text-xs font-extrabold text-emerald-700 transition-transform hover:scale-[1.02]"
                  >
                    <CheckCircle size={16} weight="fill" />
                    Concluir agora
                  </button>
                )}
              </div>
            </div>
          )}

          {/* 7-day Revenue Chart */}
          <div className="rounded-2xl border border-line bg-surface p-6">
            <div className="flex items-center justify-between">
              <div>
                <h2 className="font-display text-base font-bold text-ink">
                  Faturamento dos últimos 7 dias
                </h2>
                <p className="text-xs text-ink-muted">
                  Total acumulado:{" "}
                  <strong className="text-brand-orange">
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
                className="inline-flex items-center gap-1 text-xs font-bold text-brand-orange hover:underline"
              >
                Abrir financeiro
                <ArrowRight size={14} weight="bold" />
              </button>
            </div>

            <div className="mt-5 h-56 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={financialToday.lastSevenDays}>
                  <XAxis
                    dataKey="label"
                    axisLine={false}
                    tickLine={false}
                    tick={{ fill: "#8885a6", fontSize: 12 }}
                  />
                  <YAxis
                    axisLine={false}
                    tickLine={false}
                    tick={{ fill: "#8885a6", fontSize: 11 }}
                    tickFormatter={(v) => `R$${v}`}
                    width={54}
                  />
                  <Tooltip
                    cursor={{ fill: "rgba(255, 138, 0, 0.08)" }}
                    formatter={(val) => [
                      formatCurrency(Number(val ?? 0)),
                      "Faturamento",
                    ]}
                    contentStyle={{
                      backgroundColor: "#1b1936",
                      border: "1px solid #2d2b4e",
                      borderRadius: "12px",
                      color: "#fff",
                      fontSize: "12px",
                    }}
                  />
                  <Bar
                    dataKey="amount"
                    fill="#FF8A00"
                    radius={[8, 8, 2, 2]}
                    maxBarSize={42}
                  />
                </BarChart>
              </ResponsiveContainer>
            </div>
          </div>

          {/* Today's Agenda Preview */}
          <div className="rounded-2xl border border-line bg-surface p-6">
            <div className="flex items-center justify-between">
              <h2 className="font-display text-base font-bold text-ink">
                Próximos clientes de hoje
              </h2>
              <button
                type="button"
                onClick={() => onNavigate("agenda")}
                className="inline-flex items-center gap-1 text-xs font-bold text-brand-orange hover:underline"
              >
                Ver agenda completa
                <ArrowRight size={14} weight="bold" />
              </button>
            </div>

            {activeToday.length === 0 ? (
              <p className="mt-5 rounded-xl border border-dashed border-line bg-canvas p-6 text-center text-sm text-ink-muted">
                Nenhum agendamento ativo restante para hoje.
              </p>
            ) : (
              <div className="mt-4 divide-y divide-line">
                {activeToday.slice(0, 6).map((appt) => (
                  <div
                    key={appt.id}
                    className="flex flex-wrap items-center justify-between gap-3 py-3.5"
                  >
                    <div className="flex items-center gap-3.5">
                      <span className="rounded-xl bg-brand-purple px-3 py-1.5 font-display text-xs font-bold text-white">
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
                          "rounded-full px-2.5 py-1 text-[11px] font-bold",
                          appt.status === "pending" &&
                            "bg-amber-500/15 text-amber-600 dark:text-amber-400",
                          appt.status === "confirmed" &&
                            "bg-sky-500/15 text-sky-600 dark:text-sky-400",
                          appt.status === "inProgress" &&
                            "bg-purple-500/15 text-purple-600 dark:text-purple-300"
                        )}
                      >
                        {STATUS_LABELS[appt.status]}
                      </span>
                      {appt.status === "pending" && (
                        <button
                          type="button"
                          disabled={updatingApptId === appt.id}
                          onClick={() => handleQuickStatus(appt, "confirmed")}
                          className="rounded-lg bg-brand-orange px-3 py-1.5 text-xs font-bold text-white hover:bg-brand-orange-hover"
                        >
                          Confirmar
                        </button>
                      )}
                      {appt.status !== "pending" && (
                        <button
                          type="button"
                          disabled={updatingApptId === appt.id}
                          onClick={() => handleQuickStatus(appt, "completed")}
                          className="rounded-lg bg-emerald-600 px-3 py-1.5 text-xs font-bold text-white hover:bg-emerald-700"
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
          <div className="rounded-2xl border border-line bg-surface p-5">
            <div className="flex items-center justify-between gap-3">
              <div className="flex items-center gap-3">
                <span
                  className={cn(
                    "flex h-11 w-11 items-center justify-center rounded-xl",
                    openStatus.isOpen
                      ? "bg-emerald-500/15 text-emerald-500"
                      : "bg-red-500/15 text-red-500"
                  )}
                >
                  <Storefront size={22} weight="duotone" />
                </span>
                <div>
                  <h3 className="font-display text-base font-bold text-ink">
                    {openStatus.isOpen ? "Barbearia Aberta" : "Barbearia Fechada"}
                  </h3>
                  <p className="text-xs text-ink-muted">
                    {openStatus.isManual
                      ? "Alterado manualmente hoje"
                      : `Automático (${formatDayRange(todayHours)})`}
                  </p>
                </div>
              </div>

              <button
                type="button"
                disabled={togglingStatus}
                onClick={handleToggleOpen}
                aria-label="Alternar status aberta ou fechada"
                className={cn(
                  "relative h-7 w-12 shrink-0 rounded-full transition-colors",
                  openStatus.isOpen ? "bg-emerald-500" : "bg-ink-subtle/40"
                )}
              >
                <span
                  className={cn(
                    "absolute top-1 h-5 w-5 rounded-full bg-white shadow transition-transform",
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
                className="mt-3.5 w-full rounded-xl border border-line bg-canvas py-2 text-xs font-semibold text-ink-muted transition-colors hover:text-ink"
              >
                Voltar ao horário automático
              </button>
            )}
          </div>

          {/* Today Status Breakdown */}
          <div className="rounded-2xl border border-line bg-surface p-5">
            <h3 className="font-display text-sm font-bold text-ink">
              Resumo de hoje
            </h3>
            <div className="mt-4 grid grid-cols-2 gap-3">
              <div className="rounded-xl bg-canvas p-3.5">
                <span className="text-xs text-ink-muted">Pendentes</span>
                <p className="mt-1 font-display text-xl font-extrabold text-amber-500">
                  {counts.pending}
                </p>
              </div>
              <div className="rounded-xl bg-canvas p-3.5">
                <span className="text-xs text-ink-muted">Confirmados</span>
                <p className="mt-1 font-display text-xl font-extrabold text-sky-500">
                  {counts.confirmed}
                </p>
              </div>
              <div className="rounded-xl bg-canvas p-3.5">
                <span className="text-xs text-ink-muted">Em atendimento</span>
                <p className="mt-1 font-display text-xl font-extrabold text-purple-500">
                  {counts.inProgress}
                </p>
              </div>
              <div className="rounded-xl bg-canvas p-3.5">
                <span className="text-xs text-ink-muted">Concluídos</span>
                <p className="mt-1 font-display text-xl font-extrabold text-emerald-500">
                  {counts.completed}
                </p>
              </div>
            </div>
          </div>

          {/* Shop Quick Specs */}
          <div className="rounded-2xl border border-line bg-surface p-5 space-y-3 text-sm">
            <h3 className="font-display text-sm font-bold text-ink">
              Configuração ativa
            </h3>
            <div className="flex justify-between gap-2 text-xs">
              <span className="text-ink-muted">Horário de hoje</span>
              <span className="font-semibold text-ink">
                {formatDayRange(todayHours)}
              </span>
            </div>
            <div className="flex justify-between gap-2 text-xs">
              <span className="text-ink-muted">Agendamento</span>
              <span className="font-semibold text-ink">
                {profile.requireConfirmation
                  ? "Confirmação manual"
                  : "Direto (automático)"}
              </span>
            </div>
            <div className="flex justify-between gap-2 text-xs">
              <span className="text-ink-muted">Cancelamento</span>
              <span className="font-semibold text-ink">
                {profile.cancellationPolicyHours > 0
                  ? `${profile.cancellationPolicyHours}h de antecedência`
                  : "Livre"}
              </span>
            </div>
            <div className="flex justify-between gap-2 text-xs">
              <span className="text-ink-muted">Serviços ativos</span>
              <span className="font-semibold text-ink">
                {profile.services.filter((s) => s.isActive).length}
              </span>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
}
