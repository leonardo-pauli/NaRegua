import { useState, type FormEvent } from "react";
import { PencilSimple, Plus, Scissors, Trash, X } from "@phosphor-icons/react";
import { toast } from "sonner";
import { formatCurrency, formatDuration } from "@/lib/format";
import { saveBarberProfilePatch } from "@/services/barber-data.service";
import type { BarberProfile, ShopService } from "@/types/barber";

interface ServicesViewProps {
  profile: BarberProfile;
}

export function ServicesView({ profile }: ServicesViewProps) {
  const [modalOpen, setModalOpen] = useState(false);
  const [editing, setEditing] = useState<ShopService | null>(null);
  const [name, setName] = useState("");
  const [description, setDescription] = useState("");
  const [price, setPrice] = useState("45");
  const [duration, setDuration] = useState("30");
  const [saving, setSaving] = useState(false);

  function openNew() {
    setEditing(null);
    setName("");
    setDescription("");
    setPrice("45");
    setDuration("30");
    setModalOpen(true);
  }

  function openEdit(service: ShopService) {
    setEditing(service);
    setName(service.name);
    setDescription(service.description);
    setPrice(String(service.price));
    setDuration(String(service.durationMinutes));
    setModalOpen(true);
  }

  async function handleSave(e: FormEvent) {
    e.preventDefault();
    if (!name.trim()) {
      toast.warning("Informe o nome do serviço.");
      return;
    }
    const parsedPrice = Number(price.replace(",", "."));
    const parsedDuration = Math.max(10, Math.round(Number(duration)));
    if (!Number.isFinite(parsedPrice) || parsedPrice < 0) {
      toast.warning("Informe um valor válido.");
      return;
    }

    const updated = [...profile.services];
    if (editing) {
      const idx = updated.findIndex((s) => s.id === editing.id);
      if (idx >= 0) {
        updated[idx] = {
          ...editing,
          name: name.trim(),
          description: description.trim(),
          price: parsedPrice,
          durationMinutes: parsedDuration,
        };
      }
    } else {
      updated.push({
        id: `srv_${Date.now()}`,
        name: name.trim(),
        description: description.trim(),
        price: parsedPrice,
        durationMinutes: parsedDuration,
        imageUrl: "",
        isActive: true,
      });
    }

    setSaving(true);
    try {
      await saveBarberProfilePatch({ ...profile, services: updated });
      toast.success(editing ? "Serviço atualizado!" : "Serviço adicionado!");
      setModalOpen(false);
    } catch {
      toast.error("Não foi possível salvar o serviço.");
    } finally {
      setSaving(false);
    }
  }

  async function handleDelete(service: ShopService) {
    const remaining = profile.services.filter((s) => s.id !== service.id);
    if (remaining.filter((s) => s.isActive).length === 0) {
      toast.warning("Mantenha pelo menos 1 serviço ativo na barbearia.");
      return;
    }
    setSaving(true);
    try {
      await saveBarberProfilePatch({ ...profile, services: remaining });
      toast.success("Serviço removido.");
    } catch {
      toast.error("Erro ao remover serviço.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <div className="space-y-6">
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-line pb-5">
        <div>
          <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
            Catálogo
          </p>
          <h1 className="mt-1 font-display text-2xl font-bold tracking-tight text-ink sm:text-[28px]">
            Gestão de Serviços
          </h1>
          <div className="mt-2 flex items-center gap-2.5">
            <span className="precision-rule" />
            <p className="text-xs text-ink-muted">
              Catálogo exibido para seus clientes no aplicativo Na Régua.
            </p>
          </div>
        </div>

        <button
          type="button"
          onClick={openNew}
          className="inline-flex h-10 items-center gap-2 rounded-lg bg-brand-orange px-4 text-xs font-bold tracking-wide text-white transition-colors hover:bg-brand-orange-hover"
        >
          <Plus size={16} weight="bold" />
          Novo Serviço
        </button>
      </div>

      {profile.services.length === 0 ? (
        <div className="rounded-xl border border-dashed border-line bg-surface p-14 text-center">
          <p className="font-display text-base font-bold text-ink">
            Nenhum serviço cadastrado
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
          {profile.services.map((srv) => (
            <div
              key={srv.id}
              className="flex items-center gap-4 rounded-xl border border-line bg-surface p-4 transition-colors hover:border-brand-orange/40"
            >
              <div className="flex h-14 w-14 shrink-0 items-center justify-center overflow-hidden rounded-lg border border-line bg-canvas text-brand-orange">
                {srv.imageUrl ? (
                  <img
                    src={srv.imageUrl}
                    alt={srv.name}
                    className="h-full w-full object-cover"
                  />
                ) : (
                  <Scissors size={22} weight="duotone" />
                )}
              </div>

              <div className="min-w-0 flex-1">
                <h3 className="truncate font-display text-base font-bold tracking-tight text-ink">
                  {srv.name}
                </h3>
                {srv.description && (
                  <p className="truncate text-xs text-ink-muted">
                    {srv.description}
                  </p>
                )}
                <p className="mt-1.5 text-xs">
                  <strong className="font-display font-bold text-brand-orange">
                    {formatCurrency(srv.price)}
                  </strong>{" "}
                  <span className="text-ink-subtle">
                    · {formatDuration(srv.durationMinutes)}
                  </span>
                </p>
              </div>

              <div className="flex items-center gap-1">
                <button
                  type="button"
                  disabled={saving}
                  onClick={() => openEdit(srv)}
                  title="Editar"
                  className="rounded-lg border border-transparent p-2 text-ink-muted transition-colors hover:border-line hover:bg-canvas hover:text-ink"
                >
                  <PencilSimple size={16} weight="bold" />
                </button>
                <button
                  type="button"
                  disabled={saving}
                  onClick={() => handleDelete(srv)}
                  title="Excluir"
                  className="rounded-lg border border-transparent p-2 text-red-600 transition-colors hover:border-red-500/30 hover:bg-red-500/10 dark:text-red-400"
                >
                  <Trash size={16} weight="bold" />
                </button>
              </div>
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
                Catálogo
              </p>
              <h2 className="mt-1 font-display text-lg font-bold tracking-tight text-ink">
                {editing ? "Editar Serviço" : "Novo Serviço"}
              </h2>
              <form onSubmit={handleSave} className="mt-5 space-y-4">
                <div>
                  <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                    Nome do serviço *
                  </label>
                  <input
                    type="text"
                    value={name}
                    onChange={(e) => setName(e.target.value)}
                    placeholder="Ex.: Corte Degradê"
                    className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                  />
                </div>
                <div>
                  <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                    Descrição
                  </label>
                  <input
                    type="text"
                    value={description}
                    onChange={(e) => setDescription(e.target.value)}
                    placeholder="Ex.: Acabamento na navalha"
                    className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                  />
                </div>
                <div className="grid grid-cols-2 gap-3">
                  <div>
                    <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                      Valor (R$)
                    </label>
                    <input
                      type="text"
                      value={price}
                      onChange={(e) => setPrice(e.target.value)}
                      className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                    />
                  </div>
                  <div>
                    <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                      Duração (min)
                    </label>
                    <input
                      type="number"
                      min={10}
                      step={5}
                      value={duration}
                      onChange={(e) => setDuration(e.target.value)}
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
