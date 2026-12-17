import { useState, type FormEvent } from "react";
import { PencilSimple, Plus, Trash, User, X } from "@phosphor-icons/react";
import { toast } from "sonner";
import { saveBarberProfilePatch } from "@/services/barber-data.service";
import type { BarberProfile, ShopTeamMember } from "@/types/barber";

interface TeamViewProps {
  profile: BarberProfile;
}

export function TeamView({ profile }: TeamViewProps) {
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<ShopTeamMember | null>(null);
  const [name, setName] = useState("");
  const [role, setRole] = useState("Barbeiro");
  const [commission, setCommission] = useState("50");
  const [saving, setSaving] = useState(false);

  async function toggleSoloMode(isSolo: boolean) {
    setSaving(true);
    try {
      await saveBarberProfilePatch({ ...profile, isSoloBarber: isSolo });
      toast.success(
        isSolo ? "Modo Barbeiro Autônomo ativado." : "Modo Com Equipe ativado!"
      );
    } catch {
      toast.error("Erro ao alterar modelo de atendimento.");
    } finally {
      setSaving(false);
    }
  }

  function openNew() {
    setEditing(null);
    setName("");
    setRole("Barbeiro");
    setCommission("50");
    setModalOpen(true);
  }

  function openEdit(member: ShopTeamMember) {
    setEditing(member);
    setName(member.name);
    setRole(member.role);
    setCommission(String(member.commissionPercent));
    setModalOpen(true);
  }

  async function handleSave(e: FormEvent) {
    e.preventDefault();
    if (!name.trim()) {
      toast.warning("Informe o nome do profissional.");
      return;
    }
    const pct = Math.min(100, Math.max(0, Number(commission) || 0));
    const list = [...profile.team];
    if (editing) {
      const idx = list.findIndex((m) => m.id === editing.id);
      if (idx >= 0) {
        list[idx] = {
          ...editing,
          name: name.trim(),
          role: role.trim() || "Barbeiro",
          commissionPercent: pct,
        };
      }
    } else {
      list.push({
        id: `tm_${Date.now()}`,
        name: name.trim(),
        role: role.trim() || "Barbeiro",
        commissionPercent: pct,
        imageUrl: "",
        isActive: true,
        rating: 5,
      });
    }

    setSaving(true);
    try {
      await saveBarberProfilePatch({ ...profile, team: list });
      toast.success(editing ? "Profissional atualizado!" : "Profissional adicionado!");
      setModalOpen(false);
    } catch {
      toast.error("Erro ao salvar equipe.");
    } finally {
      setSaving(false);
    }
  }

  async function handleDelete(member: ShopTeamMember) {
    setSaving(true);
    try {
      await saveBarberProfilePatch({
        ...profile,
        team: profile.team.filter((m) => m.id !== member.id),
      });
      toast.success("Profissional removido.");
    } catch {
      toast.error("Erro ao remover profissional.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-line pb-5">
        <div>
          <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
            Profissionais
          </p>
          <h1 className="mt-1 font-display text-2xl font-bold tracking-tight text-ink sm:text-[28px]">
            Gestão de Equipe
          </h1>
          <div className="mt-2 flex items-center gap-2.5">
            <span className="precision-rule" />
            <p className="text-xs text-ink-muted">
              Configure barbeiros da equipe e o percentual individual de
              comissão.
            </p>
          </div>
        </div>

        {!profile.isSoloBarber && (
          <button
            type="button"
            onClick={openNew}
            className="inline-flex h-10 items-center gap-2 rounded-lg bg-brand-orange px-4 text-xs font-bold tracking-wide text-white transition-colors hover:bg-brand-orange-hover"
          >
            <Plus size={16} weight="bold" />
            Adicionar Profissional
          </button>
        )}
      </div>

      {profile.isSoloBarber ? (
        <div className="max-w-lg overflow-hidden rounded-xl border border-line bg-surface">
          <div className="h-[3px] w-full bg-brand-purple" />
          <div className="p-8">
            <span className="flex h-11 w-11 items-center justify-center rounded-lg border border-line bg-canvas text-brand-orange">
              <User size={22} weight="duotone" />
            </span>
            <h2 className="mt-4 font-display text-lg font-bold tracking-tight text-ink">
              Modo Barbeiro Autônomo ativo
            </h2>
            <p className="mt-1.5 text-sm leading-relaxed text-ink-muted">
              Sua conta está configurada para atendimento individual. Ative o
              modo Com Equipe para cadastrar profissionais e controlar
              comissões.
            </p>
            <button
              type="button"
              disabled={saving}
              onClick={() => toggleSoloMode(false)}
              className="mt-5 h-10 rounded-lg bg-brand-orange px-5 text-xs font-bold text-white transition-colors hover:bg-brand-orange-hover disabled:opacity-50"
            >
              Ativar modo Com Equipe
            </button>
          </div>
        </div>
      ) : (
        <>
          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            {profile.team.map((member) => (
              <div
                key={member.id}
                className="flex items-center justify-between gap-3 rounded-xl border border-line bg-surface p-4 transition-colors hover:border-brand-orange/40"
              >
                <div className="flex items-center gap-3.5">
                  <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-lg bg-brand-purple font-display text-xs font-bold tracking-tight text-white">
                    {member.name.slice(0, 2).toUpperCase()}
                  </span>
                  <div>
                    <div className="flex items-center gap-2">
                      <h3 className="font-display text-sm font-bold text-ink">
                        {member.name}
                      </h3>
                      <span className="rounded border border-brand-orange/35 bg-brand-orange/10 px-1.5 py-0.5 text-[10.5px] font-bold text-brand-orange">
                        {member.commissionPercent}%
                      </span>
                    </div>
                    <p className="mt-0.5 text-xs text-ink-muted">
                      {member.role}
                    </p>
                  </div>
                </div>
                <div className="flex items-center gap-1">
                  <button
                    type="button"
                    onClick={() => openEdit(member)}
                    title="Editar"
                    className="rounded-lg border border-transparent p-2 text-ink-muted transition-colors hover:border-line hover:bg-canvas hover:text-ink"
                  >
                    <PencilSimple size={16} weight="bold" />
                  </button>
                  <button
                    type="button"
                    onClick={() => handleDelete(member)}
                    title="Remover"
                    className="rounded-lg border border-transparent p-2 text-red-600 transition-colors hover:border-red-500/30 hover:bg-red-500/10 dark:text-red-400"
                  >
                    <Trash size={16} weight="bold" />
                  </button>
                </div>
              </div>
            ))}
          </div>

          <button
            type="button"
            disabled={saving}
            onClick={() => toggleSoloMode(true)}
            className="text-xs font-semibold text-ink-muted transition-colors hover:text-brand-orange hover:underline"
          >
            Voltar para o modo Barbeiro Autônomo
          </button>
        </>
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
                Equipe
              </p>
              <h2 className="mt-1 font-display text-lg font-bold tracking-tight text-ink">
                {editing ? "Editar Profissional" : "Adicionar Profissional"}
              </h2>
              <form onSubmit={handleSave} className="mt-5 space-y-4">
                <div>
                  <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                    Nome *
                  </label>
                  <input
                    type="text"
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                    className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                  />
                </div>
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                      Cargo / Especialidade
                    </label>
                    <input
                      type="text"
                      value={role}
                      onChange={(e) => setRole(e.target.value)}
                      className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                    />
                  </div>
                  <div>
                    <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                      Comissão (%)
                    </label>
                    <input
                      type="number"
                      min={0}
                      max={100}
                      value={commission}
                      onChange={(e) => setCommission(e.target.value)}
                      className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                    />
                  </div>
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
                    {saving ? "Salvando..." : "Salvar"}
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
