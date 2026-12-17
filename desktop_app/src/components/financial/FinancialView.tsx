import { useMemo, useState } from "react";
import { CheckCircle } from "@phosphor-icons/react";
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
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-line pb-5">
        <div>
          <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
            Caixa & Comissões
          </p>
          <h1 className="mt-1 font-display text-2xl font-bold tracking-tight text-ink sm:text-[28px]">
            Painel Financeiro
          </h1>
          <div className="mt-2 flex items-center gap-2.5">
            <span className="precision-rule" />
            <p className="text-xs text-ink-muted">
              Receita realizada, previsto em agenda, ticket médio e repasses.
            </p>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-2.5">
          <div className="flex items-center gap-1 rounded-lg border border-line bg-surface p-1">
            {(["today", "week", "month", "all"] as FinancialPeriod[]).map(
              (p) => (
                <button
                  key={p}
                  type="button"
                  onClick={() => setPeriod(p)}
                  className={cn(
                    "rounded-md px-3 py-1.5 text-xs font-bold transition-colors",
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
              className="h-9 rounded-lg border border-line bg-surface px-3 text-xs font-semibold text-ink focus:border-brand-orange focus:outline-none"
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
          {/* Hero Revenue Card — Solid Deep Plum + 3px Burnt Orange Precision Bar */}
          <div className="overflow-hidden rounded-xl bg-brand-purple text-white">
            <div className="h-[3px] w-full bg-brand-orange" />
            <div className="p-6">
              <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-white/65">
                Faturamento Realizado · {FINANCIAL_PERIOD_LABELS[period]}
              </p>
              <p className="mt-2 font-display text-4xl font-bold tracking-tight">
                {formatCurrency(summary.completedRevenue)}
              </p>
              <div className="mt-6 grid grid-cols-3 divide-x divide-white/15 border-t border-white/15 pt-4">
                <div className="pr-3">
                  <p className="text-[10.5px] font-semibold uppercase tracking-[0.1em] text-white/60">
                    Previsto
                  </p>
                  <p className="mt-1 font-display text-base font-bold text-brand-orange-light">
                    {formatCurrency(summary.projectedRevenue)}
                  </p>
                </div>
                <div className="px-4">
                  <p className="text-[10.5px] font-semibold uppercase tracking-[0.1em] text-white/60">
                    Ticket Médio
                  </p>
                  <p className="mt-1 font-display text-base font-bold">
                    {formatCurrency(summary.averageTicket)}
                  </p>
                </div>
                <div className="pl-4">
                  <p className="text-[10.5px] font-semibold uppercase tracking-[0.1em] text-white/60">
                    Conclusão
                  </p>
                  <p className="mt-1 font-display text-base font-bold text-emerald-300">
                    {summary.completionRate.toFixed(0)}%
                  </p>
                </div>
              </div>
            </div>
          </div>

          {/* Unified Hairline KPI Strip */}
          <div className="grid grid-cols-3 divide-x divide-line rounded-xl border border-line bg-surface">
            <div className="p-4">
              <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Concluídos
              </p>
              <p className="mt-1.5 font-display text-2xl font-bold text-emerald-600 dark:text-emerald-400">
                {summary.completedCount}
              </p>
            </div>
            <div className="p-4">
              <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Ativos
              </p>
              <p className="mt-1.5 font-display text-2xl font-bold text-ink">
                {summary.activeCount}
              </p>
            </div>
            <div className="p-4">
              <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Cancel. / No-show
              </p>
              <p className="mt-1.5 font-display text-2xl font-bold text-red-600 dark:text-red-400">
                {summary.cancelledCount}
              </p>
            </div>
          </div>

          {/* 7-day chart */}
          <div className="rounded-xl border border-line bg-surface p-6">
            <div className="flex items-center gap-2.5">
              <span className="precision-rule" />
              <h2 className="font-display text-base font-bold text-ink">
                Últimos 7 dias
              </h2>
            </div>
            <div className="mt-4 h-56 w-full">
              <ResponsiveContainer width="100%" height="100%">
                <BarChart data={summary.lastSevenDays}>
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
                      "Receita",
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

          {/* Team Commissions */}
          {showCommissions && (
            <div className="rounded-xl border border-line bg-surface">
              <div className="flex items-center gap-2.5 border-b border-line px-6 py-4">
                <span className="precision-rule" />
                <h2 className="font-display text-base font-bold text-ink">
                  Comissões por Profissional
                </h2>
              </div>

              <div className="grid grid-cols-2 divide-x divide-line border-b border-line bg-canvas/60">
                <div className="px-6 py-4">
                  <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                    Total repasses
                  </p>
                  <p className="mt-1 font-display text-xl font-bold text-brand-orange">
                    {formatCurrency(summary.totalCommissionPayout)}
                  </p>
                </div>
                <div className="px-6 py-4">
                  <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                    Líquido da barbearia
                  </p>
                  <p className="mt-1 font-display text-xl font-bold text-emerald-600 dark:text-emerald-400">
                    {formatCurrency(summary.shopNetRevenue)}
                  </p>
                </div>
              </div>

              <div className="divide-y divide-line px-6">
                {summary.professionalCommissions.map((item) => (
                  <div
                    key={item.professionalName}
                    className="flex items-center justify-between py-3.5"
                  >
                    <div>
                      <div className="flex items-center gap-2">
                        <span className="text-sm font-bold text-ink">
                          {item.professionalName}
                        </span>
                        <span className="rounded border border-line bg-canvas px-1.5 py-0.5 text-[10.5px] font-bold text-ink-muted">
                          {item.commissionPercent}%
                        </span>
                      </div>
                      <p className="mt-0.5 text-xs text-ink-muted">
                        {item.completedCount}{" "}
                        {item.completedCount === 1
                          ? "atendimento"
                          : "atendimentos"}{" "}
                        · Bruto: {formatCurrency(item.grossRevenue)}
                      </p>
                    </div>
                    <div className="text-right">
                      <p className="font-display text-sm font-bold text-brand-orange">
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
          <div className="rounded-xl border border-line bg-surface">
            <div className="flex items-center justify-between border-b border-line px-6 py-4">
              <div className="flex items-center gap-2.5">
                <span className="precision-rule" />
                <h2 className="font-display text-base font-bold text-ink">
                  Extrato de Concluídos
                </h2>
              </div>
              <span className="rounded border border-line bg-canvas px-2 py-0.5 font-display text-xs font-bold text-ink-muted">
                {summary.completedAppointments.length}
              </span>
            </div>

            {summary.completedAppointments.length === 0 ? (
              <div className="p-6">
                <p className="rounded-lg border border-dashed border-line bg-canvas p-8 text-center text-xs text-ink-muted">
                  Nenhum atendimento concluído neste período.
                </p>
              </div>
            ) : (
              <div className="max-h-[600px] divide-y divide-line overflow-y-auto px-6">
                {summary.completedAppointments.map((appt) => (
                  <div
                    key={appt.id}
                    className="flex items-center justify-between gap-3 py-3.5"
                  >
                    <div className="flex min-w-0 items-center gap-3">
                      <CheckCircle
                        size={16}
                        weight="fill"
                        className="shrink-0 text-emerald-600 dark:text-emerald-400"
                      />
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
                    <span className="shrink-0 font-display text-sm font-bold text-emerald-600 dark:text-emerald-400">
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
