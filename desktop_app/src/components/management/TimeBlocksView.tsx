import { useState, type FormEvent } from "react";
import { CalendarX, Clock, Plus, Trash, X } from "@phosphor-icons/react";
import { toast } from "sonner";
import { formatDateBR, formatDateKey } from "@/lib/format";
import { saveBarberProfilePatch } from "@/services/barber-data.service";
import type { BarberProfile, TimeBlock } from "@/types/barber";

interface TimeBlocksViewProps {
  profile: BarberProfile;
}

export function TimeBlocksView({ profile }: TimeBlocksViewProps) {
  const [modalOpen, setModalOpen] = useState(false);
  const [dateKey, setDateKey] = useState(() => formatDateKey(new Date()));
  const [isFullDay, setIsFullDay] = useState(true);
  const [startTime, setStartTime] = useState("13:00");
  const [endTime, setEndTime] = useState("16:00");
  const [professionalName, setProfessionalName] = useState("");
  const [reason, setReason] = useState("");
  const [saving, setSaving] = useState(false);

  const sortedBlocks = [...profile.timeBlocks].sort(
    (a, b) =>
      a.date.localeCompare(b.date) || a.startTime.localeCompare(b.startTime)
  );

  async function handleAdd(e: FormEvent) {
    e.preventDefault();
    const newBlock: TimeBlock = {
      id: `blk_${Date.now()}`,
      date: dateKey,
      isFullDay,
      startTime: isFullDay ? "00:00" : startTime,
      endTime: isFullDay ? "23:59" : endTime,
      professionalName: profile.isSoloBarber ? "" : professionalName,
      reason: reason.trim(),
    };

    setSaving(true);
    try {
      await saveBarberProfilePatch({
        ...profile,
        timeBlocks: [...profile.timeBlocks, newBlock],
      });
      toast.success("Folga cadastrada com sucesso!");
      setReason("");
      setModalOpen(false);
    } catch {
      toast.error("Erro ao cadastrar folga.");
    } finally {
      setSaving(false);
    }
  }

  async function handleRemove(blockId: string) {
    setSaving(true);
    try {
      await saveBarberProfilePatch({
        ...profile,
        timeBlocks: profile.timeBlocks.filter((b) => b.id !== blockId),
      });
      toast.success("Folga removida.");
    } catch {
      toast.error("Erro ao remover folga.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="font-display text-2xl font-extrabold text-ink">
            Folgas e Bloqueios
          </h1>
          <p className="text-xs text-ink-muted">
            Bloqueie feriados ou horários pontuais sem alterar sua grade semanal.
          </p>
        </div>

        <button
          type="button"
          onClick={() => setModalOpen(true)}
          className="inline-flex h-10 items-center gap-2 rounded-xl bg-brand-orange px-4 text-xs font-bold text-white shadow-sm hover:bg-brand-orange-hover"
        >
          <Plus size={16} weight="bold" />
          Nova Folga
        </button>
      </div>

      {sortedBlocks.length === 0 ? (
        <div className="rounded-2xl border border-dashed border-line bg-surface p-14 text-center">
          <p className="font-display text-base font-bold text-ink">
            Nenhuma folga cadastrada
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            Adicione folgas ou compromissos para travar horários automaticamente.
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
          {sortedBlocks.map((block) => (
            <div
              key={block.id}
              className="flex items-center justify-between gap-3 rounded-2xl border border-line bg-surface p-4"
            >
              <div className="flex items-center gap-3.5">
                <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-brand-orange/15 text-brand-orange">
                  {block.isFullDay ? (
                    <CalendarX size={21} weight="duotone" />
                  ) : (
                    <Clock size={21} weight="duotone" />
                  )}
                </span>
                <div>
                  <p className="font-display text-sm font-bold text-ink">
                    {formatDateBR(block.date)} ·{" "}
                    {block.isFullDay
                      ? "Dia inteiro"
                      : `${block.startTime} - ${block.endTime}`}
                  </p>
                  {block.professionalName && (
                    <p className="text-xs text-ink-muted">
                      Profissional: {block.professionalName}
                    </p>
                  )}
                  {block.reason && (
                    <p className="text-xs text-ink-subtle">{block.reason}</p>
                  )}
                </div>
              </div>

              <button
                type="button"
                disabled={saving}
                onClick={() => handleRemove(block.id)}
                title="Remover folga"
                className="rounded-lg p-2 text-red-500 hover:bg-red-500/10"
              >
                <Trash size={17} weight="bold" />
              </button>
            </div>
          ))}
        </div>
      )}

      {modalOpen && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 p-4 backdrop-blur-sm"
        >
          <div className="relative w-full max-w-md rounded-2xl border border-line bg-surface p-6 shadow-2xl">
            <button
              type="button"
              onClick={() => setModalOpen(false)}
              className="absolute right-4 top-4 rounded-xl p-1.5 text-ink-muted hover:text-ink"
            >
              <X size={18} weight="bold" />
            </button>
            <h2 className="font-display text-lg font-bold text-ink">
              Cadastrar Folga
            </h2>
            <form onSubmit={handleAdd} className="mt-4 space-y-4">
              <div>
                <label className="block text-xs font-semibold text-ink">
                  Data
                </label>
                <input
                  type="date"
                  value={dateKey}
                  onChange={(e) => setDateKey(e.target.value)}
                  className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                />
              </div>

              <label className="flex items-center gap-2.5 text-xs font-semibold text-ink">
                <input
                  type="checkbox"
                  checked={isFullDay}
                  onChange={(e) => setIsFullDay(e.target.checked)}
                  className="h-4 w-4 accent-brand-orange"
                />
                Dia inteiro fechado
              </label>

              {!isFullDay && (
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-xs font-semibold text-ink">
                      Início
                    </label>
                    <input
                      type="time"
                      value={startTime}
                      onChange={(e) => setStartTime(e.target.value)}
                      className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink"
                    />
                  </div>
                  <div>
                    <label className="block text-xs font-semibold text-ink">
                      Fim
                    </label>
                    <input
                      type="time"
                      value={endTime}
                      onChange={(e) => setEndTime(e.target.value)}
                      className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink"
                    />
                  </div>
                </div>
              )}

              {!profile.isSoloBarber && profile.team.length > 0 && (
                <div>
                  <label className="block text-xs font-semibold text-ink">
                    Profissional (deixe em branco para barbearia inteira)
                  </label>
                  <select
                    value={professionalName}
                    onChange={(e) => setProfessionalName(e.target.value)}
                    className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink"
                  >
                    <option value="">Toda a barbearia</option>
                    {profile.team.map((m) => (
                      <option key={m.id} value={m.name}>
                        {m.name}
                      </option>
                    ))}
                  </select>
                </div>
              )}

              <div>
                <label className="block text-xs font-semibold text-ink">
                  Motivo (opcional)
                </label>
                <input
                  type="text"
                  value={reason}
                  onChange={(e) => setReason(e.target.value)}
                  placeholder="Ex.: Feriado, compromisso pessoal..."
                  className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink"
                />
              </div>

              <div className="flex justify-end gap-2 pt-2">
                <button
                  type="button"
                  onClick={() => setModalOpen(false)}
                  className="h-10 rounded-xl border border-line px-4 text-xs font-semibold text-ink-muted"
                >
                  Cancelar
                </button>
                <button
                  type="submit"
                  disabled={saving}
                  className="h-10 rounded-xl bg-brand-orange px-5 text-xs font-bold text-white hover:bg-brand-orange-hover disabled:opacity-50"
                >
                  {saving ? "Salvando..." : "Salvar folga"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
