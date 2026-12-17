import { useEffect, useMemo, useState } from "react";
import {
  Crown,
  FloppyDisk,
  MagnifyingGlass,
  WhatsappLogo,
} from "@phosphor-icons/react";
import { toast } from "sonner";
import { buildBarberClients, type ClientsSort } from "@/domain/crm";
import { cn } from "@/lib/cn";
import { openExternalUrl } from "@/lib/electron-bridge";
import { buildWhatsAppUrl, formatCurrency, formatDateBR } from "@/lib/format";
import { saveClientNote } from "@/services/barber-data.service";
import {
  STATUS_LABELS,
  type Appointment,
  type BarberProfile,
} from "@/types/barber";

interface ClientsViewProps {
  profile: BarberProfile;
  appointments: Appointment[];
}

export function ClientsView({ profile, appointments }: ClientsViewProps) {
  const [query, setQuery] = useState("");
  const [sort, setSort] = useState<ClientsSort>("recent");
  const [selectedKey, setSelectedKey] = useState<string | null>(null);
  const [noteDraft, setNoteDraft] = useState("");
  const [savingNote, setSavingNote] = useState(false);

  const clients = useMemo(
    () =>
      buildBarberClients({
        appointments,
        clientNotes: profile.clientNotes,
        query,
        sort,
      }),
    [appointments, profile.clientNotes, query, sort]
  );

  const selectedClient = useMemo(
    () => clients.find((c) => c.key === selectedKey) ?? clients[0] ?? null,
    [clients, selectedKey]
  );

  useEffect(() => {
    setNoteDraft(selectedClient?.note ?? "");
  }, [selectedClient?.key, selectedClient?.note]);

  const totalRevenue = clients.reduce((sum, c) => sum + c.totalSpent, 0);
  const vipCount = clients.filter((c) => c.isVip).length;

  async function handleSaveNote() {
    if (!selectedClient) return;
    setSavingNote(true);
    try {
      await saveClientNote(profile, selectedClient.key, noteDraft);
      toast.success("Anotação do cliente salva!");
    } catch {
      toast.error("Erro ao salvar anotação.");
    } finally {
      setSavingNote(false);
    }
  }

  return (
    <div className="space-y-6">
      <div className="border-b border-line pb-5">
        <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
          Relacionamento
        </p>
        <h1 className="mt-1 font-display text-2xl font-bold tracking-tight text-ink sm:text-[28px]">
          Clientes (CRM)
        </h1>
        <div className="mt-2 flex items-center gap-2.5">
          <span className="precision-rule" />
          <p className="text-xs text-ink-muted">
            Histórico de visitas, selo VIP automático e anotações internas de
            cada cliente.
          </p>
        </div>
      </div>

      {/* Unified Architectural KPI Strip */}
      <div className="grid grid-cols-1 divide-y divide-line rounded-xl border border-line bg-surface sm:grid-cols-3 sm:divide-x sm:divide-y-0">
        <div className="p-4 sm:p-5">
          <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
            Total de clientes
          </p>
          <p className="mt-1.5 font-display text-2xl font-bold text-ink">
            {clients.length}
          </p>
        </div>
        <div className="p-4 sm:p-5">
          <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
            Clientes VIP (3+ visitas)
          </p>
          <p className="mt-1.5 font-display text-2xl font-bold text-brand-orange">
            {vipCount}
          </p>
        </div>
        <div className="p-4 sm:p-5">
          <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
            Total movimentado
          </p>
          <p className="mt-1.5 font-display text-2xl font-bold text-emerald-600 dark:text-emerald-400">
            {formatCurrency(totalRevenue)}
          </p>
        </div>
      </div>

      {/* Search + Sort */}
      <div className="flex flex-wrap items-center gap-3 rounded-xl border border-line bg-surface p-3">
        <div className="relative min-w-[240px] flex-1">
          <MagnifyingGlass
            size={15}
            className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-ink-subtle"
          />
          <input
            type="search"
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            placeholder="Buscar por nome, telefone, serviço ou anotação..."
            className="h-9 w-full rounded-lg border border-line bg-canvas pl-9 pr-3 text-xs text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
          />
        </div>

        <div className="flex items-center gap-1 rounded-lg border border-line bg-canvas p-1">
          {(
            [
              ["recent", "Recentes"],
              ["mostVisits", "Mais visitas"],
              ["highestSpent", "Maior gasto"],
            ] as const
          ).map(([val, label]) => (
            <button
              key={val}
              type="button"
              onClick={() => setSort(val)}
              className={cn(
                "rounded-md px-3 py-1.5 text-xs font-bold transition-colors",
                sort === val
                  ? "bg-brand-orange text-white"
                  : "text-ink-muted hover:text-ink"
              )}
            >
              {label}
            </button>
          ))}
        </div>
      </div>

      {/* Master-Detail Desktop Grid */}
      {clients.length === 0 ? (
        <div className="rounded-xl border border-dashed border-line bg-surface p-14 text-center">
          <p className="font-display text-base font-bold text-ink">
            Nenhum cliente encontrado
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            Os clientes entram automaticamente no CRM assim que fazem o primeiro
            agendamento.
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
          {/* Left Client List — Hairline Divided Container */}
          <div className="overflow-hidden rounded-xl border border-line bg-surface divide-y divide-line xl:col-span-7">
            {clients.map((client) => {
              const active = selectedClient?.key === client.key;
              return (
                <button
                  key={client.key}
                  type="button"
                  onClick={() => setSelectedKey(client.key)}
                  className={cn(
                    "relative flex w-full items-center gap-3.5 px-5 py-4 text-left transition-colors",
                    active
                      ? "bg-brand-orange/[0.06]"
                      : "hover:bg-canvas/70"
                  )}
                >
                  {active && (
                    <span className="absolute inset-y-0 left-0 w-[3px] bg-brand-orange" />
                  )}
                  <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg bg-brand-purple font-display text-xs font-bold tracking-tight text-white">
                    {client.initials}
                  </span>
                  <div className="min-w-0 flex-1">
                    <div className="flex items-center gap-2">
                      <span className="truncate font-display text-sm font-bold text-ink">
                        {client.name}
                      </span>
                      {client.isVip && (
                        <span className="inline-flex items-center gap-1 rounded border border-brand-orange/35 bg-brand-orange/10 px-1.5 py-0.5 text-[10px] font-bold uppercase tracking-wider text-brand-orange">
                          <Crown size={10} weight="fill" />
                          VIP
                        </span>
                      )}
                    </div>
                    <p className="mt-0.5 text-xs text-ink-muted">
                      {client.totalVisits}{" "}
                      {client.totalVisits === 1 ? "visita" : "visitas"} ·{" "}
                      <strong className="font-semibold text-ink">
                        {formatCurrency(client.totalSpent)}
                      </strong>
                    </p>
                    <p className="mt-0.5 truncate text-[11px] text-ink-subtle">
                      Último: {client.lastServiceSummary}
                      {client.lastVisitDateKey
                        ? ` (${formatDateBR(client.lastVisitDateKey)})`
                        : ""}
                    </p>
                  </div>
                </button>
              );
            })}
          </div>

          {/* Right Detail Panel */}
          {selectedClient && (
            <div className="xl:col-span-5">
              <div className="overflow-hidden rounded-xl border border-line bg-surface">
                <div className="h-[3px] w-full bg-brand-purple" />
                <div className="p-6">
                  <div className="flex items-start justify-between gap-3">
                    <div className="flex items-center gap-3">
                      <span className="flex h-11 w-11 items-center justify-center rounded-lg bg-brand-purple font-display text-sm font-bold text-white">
                        {selectedClient.initials}
                      </span>
                      <div>
                        <h2 className="font-display text-lg font-bold tracking-tight text-ink">
                          {selectedClient.name}
                        </h2>
                        <p className="text-xs text-ink-muted">
                          {selectedClient.phone || "Sem telefone informado"}
                        </p>
                      </div>
                    </div>

                    {selectedClient.phone && (
                      <button
                        type="button"
                        onClick={() => {
                          const url = buildWhatsAppUrl(
                            selectedClient.phone,
                            `Olá ${selectedClient.name}! Aqui é da ${profile.name}.`
                          );
                          if (url) openExternalUrl(url);
                        }}
                        className="inline-flex h-9 items-center gap-1.5 rounded-lg bg-emerald-600 px-3 text-xs font-bold text-white transition-colors hover:bg-emerald-700"
                      >
                        <WhatsappLogo size={15} weight="fill" />
                        WhatsApp
                      </button>
                    )}
                  </div>

                  {/* Private Note Editor */}
                  <div className="mt-5 border-t border-line pt-5">
                    <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                      Anotação privada do barbeiro
                    </label>
                    <textarea
                      rows={3}
                      value={noteDraft}
                      onChange={(e) => setNoteDraft(e.target.value)}
                      placeholder="Ex.: Prefere degradê navalhado na zero, barba baixa..."
                      className="mt-2 w-full resize-none rounded-lg border border-line bg-canvas p-3 text-xs text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                    />
                    <button
                      type="button"
                      disabled={savingNote}
                      onClick={handleSaveNote}
                      className="mt-2.5 inline-flex h-9 items-center gap-1.5 rounded-lg bg-brand-orange px-4 text-xs font-bold text-white transition-colors hover:bg-brand-orange-hover disabled:opacity-50"
                    >
                      <FloppyDisk size={14} weight="bold" />
                      {savingNote ? "Salvando..." : "Salvar anotação"}
                    </button>
                  </div>

                  {/* Visit History */}
                  <div className="mt-6 border-t border-line pt-5">
                    <div className="flex items-center gap-2.5">
                      <span className="precision-rule" />
                      <h3 className="text-[11px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                        Histórico ({selectedClient.appointments.length})
                      </h3>
                    </div>
                    <div className="mt-3 max-h-72 divide-y divide-line overflow-y-auto pr-1">
                      {selectedClient.appointments.map((appt) => (
                        <div
                          key={appt.id}
                          className="flex items-center justify-between gap-2 py-2.5 text-xs"
                        >
                          <div className="min-w-0">
                            <p className="truncate font-bold text-ink">
                              {appt.servicesSummary}
                            </p>
                            <p className="text-[11px] text-ink-muted">
                              {formatDateBR(appt.scheduledDate)} às{" "}
                              {appt.scheduledTime} · {STATUS_LABELS[appt.status]}
                            </p>
                          </div>
                          <span className="shrink-0 font-display font-bold text-brand-orange">
                            {formatCurrency(appt.totalPrice)}
                          </span>
                        </div>
                      ))}
                    </div>
                  </div>
                </div>
              </div>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
