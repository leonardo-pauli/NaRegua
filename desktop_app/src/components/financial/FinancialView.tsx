import { useMemo, useState } from "react";
import { CheckCircle, Receipt, UsersThree } from "@phosphor-icons/react";
import {
  Bar,
  BarChart,
  ResponsiveContainer,
  Tooltip,
  XAxis,
  YAxis,
} from "recharts";
import {
  FINANCIAL_PERIOD_LABELS,
  calculateFinancialSummary,
  type FinancialPeriod,
} from "@/domain/financial";
import { cn } from "@/lib/cn";
import { formatCurrency, formatDateBR } from "@/lib/format";
import type { Appointment, BarberProfile } from "@/types/barber";

interface FinancialViewProps {
  profile: BarberProfile;
  appointments: Appointment[];
}

export function FinancialView({ profile, appointments }: FinancialViewProps) {
  const [period, setPeriod] = useState<FinancialPeriod>("month");
  const [profFilter, setProfFilter] = useState<string | null>(null);

  const summary = useMemo(
    () =>
      calculateFinancialSummary({
        appointments,
        period,
        team: profile.team,
        professionalFilter: profFilter,
      }),
    [appointments, period, profile.team, profFilter]
  );

  const teamNames = profile.team.map((m) => m.name).filter(Boolean);
  const showCommissions =
    !profile.isSoloBarber && summary.professionalCommissions.length > 0;

  return (
    <div className="space-y-6">
      {/* Header + Period Filters */}
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="font-display text-2xl font-extrabold text-ink">
            Painel Financeiro
          </h1>
          <p className="text-xs text-ink-muted">
            Receita realizada, previsto em agenda, ticket médio e repasses de
            comissão.
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <div className="flex items-center gap-1 rounded-xl border border-line bg-surface p-1">
            {(["today", "week", "month", "all"] as FinancialPeriod[]).map(
              (p) => (
                <button
                  key={p}
                  type="button"
                  onClick={() => setPeriod(p)}
                  className={cn(
                    "rounded-lg px-3.5 py-1.5 text-xs font-bold transition-colors",
                    period === p
                      ? "bg-brand-orange text-white"
                      : "text-ink-muted hover:text-ink"
                  )}
                >
                  {FINANCIAL_PERIOD_LABELS[p]}
                </button>
              )
            )}
          </div>

          {!profile.isSoloBarber && teamNames.length > 0 && (
            <select
              value={profFilter ?? ""}
              onChange={(e) => setProfFilter(e.target.value || null)}
              className="h-10 rounded-xl border border-line bg-surface px-3 text-xs font-semibold text-ink focus:border-brand-orange focus:outline-none"
            >
              <option value="">Todos os profissionais</option>
              {teamNames.map((name) => (
                <option key={name} value={name}>
                  {name}
                </option>
              ))}
            </select>
          )}
        </div>
      </div>

      {/* 2-Column Financial Layout */}
      <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
        {/* Left 7 cols */}
        <div className="space-y-6 xl:col-span-7">
          {/* Hero Revenue Card */}
          <div className="rounded-2xl bg-gradient-to-br from-brand-purple to-brand-purple-deep p-6 text-white shadow-lg">
            <p className="text-xs font-medium text-white/70">
              Faturamento Realizado ({FINANCIAL_PERIOD_LABELS[period]})
            </p>
            <p className="mt-1.5 font-display text-4xl font-extrabold">
              {formatCurrency(summary.completedRevenue)}
            </p>
            <div className="mt-6 grid grid-cols-3 gap-4 border-t border-white/15 pt-4">
              <div>
                <p className="text-[11px] text-white/60">Previsto (ativos)</p>
                <p className="mt-0.5 font-display text-base font-bold text-brand-orange">
                  {formatCurrency(summary.projectedRevenue)}
                </p>
              </div>
              <div>
                <p className="text-[11px] text-white/60">Ticket Médio</p>
                <p className="mt-0.5 font-display text-base font-bold">
                  {formatCurrency(summary.averageTicket)}
                </p>
              </div>
              <div>
                <p className="text-[11px] text-white/60">Taxa de conclusão</p>
                <p className="mt-0.5 font-display text-base font-bold text-emerald-300">
                  {summary.completionRate.toFixed(0)}%
                </p>
              </div>
            </div>
          </div>

          {/* KPI Strip */}
          <div className="grid grid-cols-3 gap-4">
            <div className="rounded-2xl border border-line bg-surface p-4">
              <p className="text-xs text-ink-muted">Concluídos</p>
              <p className="mt-1 font-display text-2xl font-extrabold text-emerald-500">
                {summary.completedCount}
              </p>
            </div>
            <div className="rounded-2xl border border-line bg-surface p-4">
              <p className="text-xs text-ink-muted">Ativos</p>
              <p className="mt-1 font-display text-2xl font-extrabold text-sky-500">
                {summary.activeCount}
              </p>
            </div>
            <div className="rounded-2xl border border-line bg-surface p-4">
              <p className="text-xs text-ink-muted">Cancelados / No-show</p>
              <p className="mt-1 font-display text-2xl font-extrabold text-red-500">
                {summary.cancelledCount}
              </p>
            </div>
          </div>

          {/* 7-day chart */}
          <div className="rounded-2xl border border-line bg-surface p-6">
            <h2 className="font-display text-base font-bold text-ink">
              Últimos 7 dias
            </h2>
            <div className="mt-4 h-56 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={summary.lastSevenDays}>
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
                      "Receita",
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

          {/* Team Commissions */}
          {showCommissions && (
            <div className="rounded-2xl border border-line bg-surface p-6">
              <div className="flex items-center gap-2">
                <UsersThree
                  size={20}
                  weight="duotone"
                  className="text-brand-orange"
                />
                <h2 className="font-display text-base font-bold text-ink">
                  Comissões por Profissional
                </h2>
              </div>

              <div className="mt-4 grid grid-cols-2 gap-3">
                <div className="rounded-xl bg-brand-orange/10 p-3.5">
                  <p className="text-[11px] text-ink-muted">Total repasses</p>
                  <p className="mt-0.5 font-display text-lg font-extrabold text-brand-orange">
                    {formatCurrency(summary.totalCommissionPayout)}
                  </p>
                </div>
                <div className="rounded-xl bg-emerald-500/10 p-3.5">
                  <p className="text-[11px] text-ink-muted">
                    Líquido da barbearia
                  </p>
                  <p className="mt-0.5 font-display text-lg font-extrabold text-emerald-500">
                    {formatCurrency(summary.shopNetRevenue)}
                  </p>
                </div>
              </div>

              <div className="mt-4 space-y-2.5">
                {summary.professionalCommissions.map((item) => (
                  <div
                    key={item.professionalName}
                    className="flex items-center justify-between rounded-xl bg-canvas px-4 py-3"
                  >
                    <div>
                      <div className="flex items-center gap-2">
                        <span className="text-sm font-bold text-ink">
                          {item.professionalName}
                        </span>
                        <span className="rounded-md bg-brand-purple/15 px-2 py-0.5 text-[11px] font-bold text-brand-purple dark:bg-brand-purple-soft/30 dark:text-white">
                          {item.commissionPercent}%
                        </span>
                      </div>
                      <p className="text-xs text-ink-muted">
                        {item.completedCount}{" "}
                        {item.completedCount === 1
                          ? "atendimento"
                          : "atendimentos"}{" "}
                        · Bruto: {formatCurrency(item.grossRevenue)}
                      </p>
                    </div>
                    <div className="text-right">
                      <p className="font-display text-sm font-extrabold text-brand-orange">
                        {formatCurrency(item.commissionAmount)}
                      </p>
                      <p className="text-[11px] text-ink-subtle">
                        Casa: {formatCurrency(item.shopNetAmount)}
                      </p>
                    </div>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>

        {/* Right 5 cols: Completed Statement */}
        <div className="xl:col-span-5">
          <div className="rounded-2xl border border-line bg-surface p-6">
            <div className="flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Receipt
                  size={20}
                  weight="duotone"
                  className="text-brand-orange"
                />
                <h2 className="font-display text-base font-bold text-ink">
                  Extrato de Concluídos
                </h2>
              </div>
              <span className="rounded-full bg-surface-elevated px-2.5 py-0.5 text-xs font-bold text-ink-muted">
                {summary.completedAppointments.length}
              </span>
            </div>

            {summary.completedAppointments.length === 0 ? (
              <p className="mt-6 rounded-xl border border-dashed border-line bg-canvas p-8 text-center text-xs text-ink-muted">
                Nenhum atendimento concluído neste período.
              </p>
            ) : (
              <div className="mt-4 max-h-[600px] space-y-2.5 overflow-y-auto pr-1">
                {summary.completedAppointments.map((appt) => (
                  <div
                    key={appt.id}
                    className="flex items-center justify-between gap-3 rounded-xl border border-line bg-canvas px-3.5 py-3"
                  >
                    <div className="flex min-w-0 items-center gap-3">
                      <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg bg-emerald-500/15 text-emerald-500">
                        <CheckCircle size={18} weight="fill" />
                      </span>
                      <div className="min-w-0">
                        <p className="truncate text-sm font-bold text-ink">
                          {appt.clientName}
                        </p>
                        <p className="truncate text-xs text-ink-muted">
                          {appt.servicesSummary} ·{" "}
                          {formatDateBR(appt.scheduledDate)} {appt.scheduledTime}
                        </p>
                      </div>
                    </div>
                    <span className="shrink-0 font-display text-sm font-bold text-emerald-500">
                      {formatCurrency(appt.totalPrice)}
                    </span>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      </div>
    </div>
  );
}
