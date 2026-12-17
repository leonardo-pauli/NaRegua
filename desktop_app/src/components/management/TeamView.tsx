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
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="font-display text-2xl font-extrabold text-ink">
            Gestão de Equipe
          </h1>
          <p className="text-xs text-ink-muted">
            Configure barbeiros da equipe e o percentual individual de comissão.
          </p>
        </div>

        {!profile.isSoloBarber && (
          <button
            type="button"
            onClick={openNew}
            className="inline-flex h-10 items-center gap-2 rounded-xl bg-brand-orange px-4 text-xs font-bold text-white shadow-sm hover:bg-brand-orange-hover"
          >
            <Plus size={16} weight="bold" />
            Adicionar Profissional
          </button>
        )}
      </div>

      {profile.isSoloBarber ? (
        <div className="max-w-lg rounded-2xl border border-line bg-surface p-8 text-center">
          <span className="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-brand-orange/15 text-brand-orange">
            <User size={28} weight="duotone" />
          </span>
          <h2 className="mt-4 font-display text-lg font-bold text-ink">
            Modo Barbeiro Autônomo ativo
          </h2>
          <p className="mt-1.5 text-sm text-ink-muted">
            Sua conta está configurada para atendimento individual. Ative o modo
            Com Equipe para cadastrar profissionais e controlar comissões.
          </p>
          <button
            type="button"
            disabled={saving}
            onClick={() => toggleSoloMode(false)}
            className="mt-5 h-10 rounded-xl bg-brand-orange px-5 text-xs font-bold text-white hover:bg-brand-orange-hover"
          >
            Ativar modo Com Equipe
          </button>
        </div>
      ) : (
        <>
          <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
            {profile.team.map((member) => (
              <div
                key={member.id}
                className="flex items-center justify-between gap-3 rounded-2xl border border-line bg-surface p-4"
              >
                <div className="flex items-center gap-3">
                  <span className="flex h-11 w-11 items-center justify-center rounded-full bg-brand-purple font-display text-sm font-bold text-white">
                    {member.name.slice(0, 2).toUpperCase()}
                  </span>
                  <div>
                    <h3 className="font-display text-sm font-bold text-ink">
                      {member.name}
                    </h3>
                    <p className="text-xs text-ink-muted">
                      {member.role} · Comissão:{" "}
                      <strong className="text-brand-orange">
                        {member.commissionPercent}%
                      </strong>
                    </p>
                  </div>
                </div>
                <div className="flex items-center gap-1">
                  <button
                    type="button"
                    onClick={() => openEdit(member)}
                    className="rounded-lg p-2 text-ink-muted hover:bg-surface-elevated hover:text-ink"
                  >
                    <PencilSimple size={16} weight="bold" />
                  </button>
                  <button
                    type="button"
                    onClick={() => handleDelete(member)}
                    className="rounded-lg p-2 text-red-500 hover:bg-red-500/10"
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
            className="text-xs font-semibold text-ink-muted hover:text-ink hover:underline"
          >
            Voltar para o modo Barbeiro Autônomo
          </button>
        </>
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
              {editing ? "Editar Profissional" : "Adicionar Profissional"}
            </h2>
            <form onSubmit={handleSave} className="mt-4 space-y-4">
              <div>
                <label className="block text-xs font-semibold text-ink">
                  Nome *
                </label>
                <input
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-semibold text-ink">
                    Cargo / Especialidade
                  </label>
                  <input
                    type="text"
                    value={role}
                    onChange={(e) => setRole(e.target.value)}
                    className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-ink">
                    Comissão (%)
                  </label>
                  <input
                    type="number"
                    min={0}
                    max={100}
                    value={commission}
                    onChange={(e) => setCommission(e.target.value)}
                    className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                  />
                </div>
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
                  {saving ? "Salvando..." : "Salvar"}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </div>
  );
}
