import { useMemo, useState, type FormEvent } from "react";
import { Check, Plus, X } from "@phosphor-icons/react";
import { toast } from "sonner";
import { cn } from "@/lib/cn";
import { formatCurrency, formatDateKey, formatDuration } from "@/lib/format";
import { createManualAppointment } from "@/services/barber-data.service";
import type { Appointment, BarberProfile } from "@/types/barber";

interface ManualAppointmentModalProps {
  open: boolean;
  onClose: () => void;
  profile: BarberProfile;
  existingAppointments: Appointment[];
}

export function ManualAppointmentModal({
  open,
  onClose,
  profile,
  existingAppointments,
}: ManualAppointmentModalProps) {
  const activeServices = useMemo(
    () => profile.services.filter((s) => s.isActive),
    [profile.services]
  );
  const activeTeam = useMemo(
    () => profile.team.filter((m) => m.isActive),
    [profile.team]
  );

  const [clientName, setClientName] = useState("");
  const [clientPhone, setClientPhone] = useState("");
  const [selectedIds, setSelectedIds] = useState<string[]>(() =>
    activeServices[0] ? [activeServices[0].id] : []
  );
  const [dateKey, setDateKey] = useState(() => formatDateKey(new Date()));
  const [time, setTime] = useState("10:00");
  const [professionalName, setProfessionalName] = useState(
    activeTeam[0]?.name ?? "Primeiro disponível"
  );
  const [notes, setNotes] = useState("");
  const [saving, setSaving] = useState(false);

  if (!open) return null;

  const chosenServices = activeServices.filter((s) =>
    selectedIds.includes(s.id)
  );
  const totalPrice = chosenServices.reduce((sum, s) => sum + s.price, 0);
  const totalDuration =
    chosenServices.reduce((sum, s) => sum + s.durationMinutes, 0) || 30;

  function toggleService(id: string) {
    setSelectedIds((prev) =>
      prev.includes(id) ? prev.filter((x) => x !== id) : [...prev, id]
    );
  }

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    if (!clientName.trim()) {
      toast.warning("Informe o nome do cliente.");
      return;
    }
    if (chosenServices.length === 0) {
      toast.warning("Selecione pelo menos um serviço.");
      return;
    }

    setSaving(true);
    try {
      await createManualAppointment({
        profile,
        existingAppointments,
        clientName,
        clientPhone,
        servicesSummary: chosenServices.map((s) => s.name).join(" + "),
        totalPrice,
        totalDurationMinutes: totalDuration,
        scheduledDate: dateKey,
        scheduledTime: time,
        professionalName: profile.isSoloBarber ? "" : professionalName,
        notes,
      });
      toast.success("Encaixe adicionado na agenda!");
      setClientName("");
      setClientPhone("");
      setNotes("");
      onClose();
    } catch (err) {
      toast.error(
        err instanceof Error ? err.message : "Erro ao criar encaixe."
      );
    } finally {
      setSaving(false);
    }
  }

  return (
    <div
      role="dialog"
      aria-modal="true"
      className="fixed inset-0 z-50 flex items-center justify-center bg-brand-purple-deep/75 p-4"
      onClick={(e) => {
        if (e.target === e.currentTarget) onClose();
      }}
    >
      <div className="relative max-h-[90vh] w-full max-w-lg overflow-y-auto rounded-xl border border-line bg-surface">
        <div className="h-[3px] w-full bg-brand-orange" />

        <div className="p-6">
          <button
            type="button"
            onClick={onClose}
            aria-label="Fechar"
            className="absolute right-4 top-5 rounded-lg border border-transparent p-1.5 text-ink-muted transition-colors hover:border-line hover:bg-canvas hover:text-ink"
          >
            <X size={17} weight="bold" />
          </button>

          <p className="text-[10.5px] font-bold uppercase tracking-[0.14em] text-brand-orange">
            Agenda manual
          </p>
          <h2 className="mt-1 font-display text-xl font-bold tracking-tight text-ink">
            Novo encaixe
          </h2>
          <p className="mt-1 text-xs text-ink-muted">
            Lance clientes que chegaram no balcão ou agendaram pelo WhatsApp.
          </p>

          <form onSubmit={handleSubmit} className="mt-5 space-y-4">
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
              <div>
                <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                  Nome do cliente *
                </label>
                <input
                  type="text"
                  value={clientName}
                  onChange={(e) => setClientName(e.target.value)}
                  placeholder="Ex.: Carlos Eduardo"
                  className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                />
              </div>
              <div>
                <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                  WhatsApp (opcional)
                </label>
                <input
                  type="text"
                  value={clientPhone}
                  onChange={(e) => setClientPhone(e.target.value)}
                  placeholder="(11) 99999-9999"
                  className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                />
              </div>
            </div>

            <div className="grid grid-cols-2 gap-3">
              <div>
                <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                  Data
                </label>
                <input
                  type="date"
                  value={dateKey}
                  onChange={(e) => setDateKey(e.target.value)}
                  className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                />
              </div>
              <div>
                <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                  Horário
                </label>
                <input
                  type="time"
                  step={1800}
                  value={time}
                  onChange={(e) => setTime(e.target.value)}
                  className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                />
              </div>
            </div>

            {!profile.isSoloBarber && activeTeam.length > 0 && (
              <div>
                <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                  Profissional
                </label>
                <select
                  value={professionalName}
                  onChange={(e) => setProfessionalName(e.target.value)}
                  className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                >
                  <option value="Primeiro disponível">Primeiro disponível</option>
                  {activeTeam.map((m) => (
                    <option key={m.id} value={m.name}>
                      {m.name}
                    </option>
                  ))}
                </select>
              </div>
            )}

            <div>
              <p className="text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Serviços *
              </p>
              <div className="mt-2 grid max-h-40 grid-cols-1 gap-2 overflow-y-auto sm:grid-cols-2">
                {activeServices.map((srv) => {
                  const selected = selectedIds.includes(srv.id);
                  return (
                    <button
                      key={srv.id}
                      type="button"
                      onClick={() => toggleService(srv.id)}
                      className={cn(
                        "flex items-center justify-between gap-2 rounded-lg border px-3 py-2 text-left text-xs transition-colors",
                        selected
                          ? "border-brand-orange bg-brand-orange/10 text-ink"
                          : "border-line bg-canvas text-ink-muted hover:text-ink"
                      )}
                    >
                      <div className="min-w-0">
                        <p className="truncate font-bold">{srv.name}</p>
                        <p className="text-[11px] opacity-80">
                          {formatCurrency(srv.price)} ·{" "}
                          {formatDuration(srv.durationMinutes)}
                        </p>
                      </div>
                      {selected ? (
                        <Check size={15} weight="bold" className="text-brand-orange" />
                      ) : (
                        <Plus size={15} />
                      )}
                    </button>
                  );
                })}
              </div>
            </div>

            <div>
              <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Observações
              </label>
              <input
                type="text"
                value={notes}
                onChange={(e) => setNotes(e.target.value)}
                placeholder="Opcional"
                className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
              />
            </div>

            <div className="flex items-center justify-between border-t border-line pt-4">
              <div>
                <p className="text-[10.5px] font-bold uppercase tracking-[0.1em] text-ink-subtle">
                  Total ({formatDuration(totalDuration)})
                </p>
                <p className="font-display text-xl font-bold text-brand-orange">
                  {formatCurrency(totalPrice)}
                </p>
              </div>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={onClose}
                  className="h-10 rounded-lg border border-line px-4 text-xs font-semibold text-ink-muted transition-colors hover:text-ink"
                >
                  Cancelar
                </button>
                <button
                  type="submit"
                  disabled={saving}
                  className="h-10 rounded-lg bg-brand-orange px-5 text-xs font-bold text-white transition-colors hover:bg-brand-orange-hover disabled:opacity-60"
                >
                  {saving ? "Salvando..." : "Salvar encaixe"}
                </button>
              </div>
            </div>
          </form>
        </div>
      </div>
    </div>
  );
}
