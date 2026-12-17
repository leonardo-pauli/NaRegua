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
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-line pb-5">
        <div>
          <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
            Disponibilidade
          </p>
          <h1 className="mt-1 font-display text-2xl font-bold tracking-tight text-ink sm:text-[28px]">
            Folgas e Bloqueios
          </h1>
          <div className="mt-2 flex items-center gap-2.5">
            <span className="precision-rule" />
            <p className="text-xs text-ink-muted">
              Bloqueie feriados ou horários pontuais sem alterar sua grade
              semanal.
            </p>
          </div>
        </div>

        <button
          type="button"
          onClick={() => setModalOpen(true)}
          className="inline-flex h-10 items-center gap-2 rounded-lg bg-brand-orange px-4 text-xs font-bold tracking-wide text-white transition-colors hover:bg-brand-orange-hover"
        >
          <Plus size={16} weight="bold" />
          Nova Folga
        </button>
      </div>

      {sortedBlocks.length === 0 ? (
        <div className="rounded-xl border border-dashed border-line bg-surface p-14 text-center">
          <p className="font-display text-base font-bold text-ink">
            Nenhuma folga cadastrada
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            Adicione folgas ou compromissos para travar horários
            automaticamente.
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
          {sortedBlocks.map((block) => (
            <div
              key={block.id}
              className="flex items-center justify-between gap-3 rounded-xl border border-line border-l-4 border-l-brand-orange bg-surface p-4"
            >
              <div className="flex items-center gap-3.5">
                <span className="flex h-10 w-10 shrink-0 items-center justify-center rounded-lg border border-line bg-canvas text-brand-orange">
                  {block.isFullDay ? (
                    <CalendarX size={19} weight="duotone" />
                  ) : (
                    <Clock size={19} weight="duotone" />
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
                    <p className="mt-0.5 text-xs text-ink-muted">
                      Profissional: {block.professionalName}
                    </p>
                  )}
                  {block.reason && (
                    <p className="mt-0.5 text-xs text-ink-subtle">
                      {block.reason}
                    </p>
                  )}
                </div>
              </div>

              <button
                type="button"
                disabled={saving}
                onClick={() => handleRemove(block.id)}
                title="Remover folga"
                className="rounded-lg border border-transparent p-2 text-red-600 transition-colors hover:border-red-500/30 hover:bg-red-500/10 dark:text-red-400"
              >
                <Trash size={16} weight="bold" />
              </button>
            </div>
          ))}
        </div>
      )}

      {modalOpen && (
        <div
          role="dialog"
          aria-modal="true"
          className="fixed inset-0 z-50 flex items-center justify-center bg-brand-purple-deep/75 p-4"
          onClick={(e) => {
            if (e.target === e.currentTarget) setModalOpen(false);
          }}
        >
          <div className="relative w-full max-w-md overflow-hidden rounded-xl border border-line bg-surface">
            <div className="h-[3px] w-full bg-brand-orange" />
            <div className="p-6">
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                aria-label="Fechar"
                className="absolute right-4 top-5 rounded-lg border border-transparent p-1.5 text-ink-muted transition-colors hover:border-line hover:bg-canvas hover:text-ink"
              >
                <X size={17} weight="bold" />
              </button>
              <p className="text-[10.5px] font-bold uppercase tracking-[0.14em] text-brand-orange">
                Bloqueio de agenda
              </p>
              <h2 className="mt-1 font-display text-lg font-bold tracking-tight text-ink">
                Cadastrar Folga
              </h2>
              <form onSubmit={handleAdd} className="mt-5 space-y-4">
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

                <label className="flex cursor-pointer items-center gap-2.5 rounded-lg border border-line bg-canvas px-3.5 py-2.5 text-xs font-semibold text-ink">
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
                      <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                        Início
                      </label>
                      <input
                        type="time"
                        value={startTime}
                        onChange={(e) => setStartTime(e.target.value)}
                        className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                      />
                    </div>
                    <div>
                      <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                        Fim
                      </label>
                      <input
                        type="time"
                        value={endTime}
                        onChange={(e) => setEndTime(e.target.value)}
                        className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                      />
                    </div>
                  </div>
                )}

                {!profile.isSoloBarber && profile.team.length > 0 && (
                  <div>
                    <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                      Profissional (vazio = barbearia inteira)
                    </label>
                    <select
                      value={professionalName}
                      onChange={(e) => setProfessionalName(e.target.value)}
                      className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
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
                  <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                    Motivo (opcional)
                  </label>
                  <input
                    type="text"
                    value={reason}
                    onChange={(e) => setReason(e.target.value)}
                    placeholder="Ex.: Feriado, compromisso pessoal..."
                    className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                  />
                </div>

                <div className="flex justify-end gap-2 border-t border-line pt-4">
                  <button
                    type="button"
                    onClick={() => setModalOpen(false)}
                    className="h-10 rounded-lg border border-line px-4 text-xs font-semibold text-ink-muted transition-colors hover:text-ink"
                  >
                    Cancelar
                  </button>
                  <button
                    type="submit"
                    disabled={saving}
                    className="h-10 rounded-lg bg-brand-orange px-5 text-xs font-bold text-white transition-colors hover:bg-brand-orange-hover disabled:opacity-50"
                  >
                    {saving ? "Salvando..." : "Salvar folga"}
                  </button>
                </div>
              </form>
            </div>
          </div>
        </div>
      )}
    </div>
  );
}
