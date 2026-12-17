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
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="font-display text-2xl font-extrabold text-ink">
            Gestão de Serviços
          </h1>
          <p className="text-xs text-ink-muted">
            Catálogo exibido para seus clientes no aplicativo Na Régua.
          </p>
        </div>

        <button
          type="button"
          onClick={openNew}
          className="inline-flex h-10 items-center gap-2 rounded-xl bg-brand-orange px-4 text-xs font-bold text-white shadow-sm hover:bg-brand-orange-hover"
        >
          <Plus size={16} weight="bold" />
          Novo Serviço
        </button>
      </div>

      {profile.services.length === 0 ? (
        <div className="rounded-2xl border border-dashed border-line bg-surface p-14 text-center">
          <p className="font-display text-base font-bold text-ink">
            Nenhum serviço cadastrado
          </p>
        </div>
      ) : (
        <div className="grid grid-cols-1 gap-4 md:grid-cols-2">
          {profile.services.map((srv) => (
            <div
              key={srv.id}
              className="flex items-center gap-4 rounded-2xl border border-line bg-surface p-4 shadow-sm"
            >
              <div className="flex h-14 w-14 shrink-0 items-center justify-center overflow-hidden rounded-xl bg-brand-orange/12 text-brand-orange">
                {srv.imageUrl ? (
                  <img
                    src={srv.imageUrl}
                    alt={srv.name}
                    className="h-full w-full object-cover"
                  />
                ) : (
                  <Scissors size={24} weight="duotone" />
                )}
              </div>

              <div className="min-w-0 flex-1">
                <h3 className="truncate font-display text-base font-bold text-ink">
                  {srv.name}
                </h3>
                {srv.description && (
                  <p className="truncate text-xs text-ink-muted">
                    {srv.description}
                  </p>
                )}
                <p className="mt-1 text-xs">
                  <strong className="font-bold text-brand-orange">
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
                  className="rounded-lg p-2 text-ink-muted hover:bg-surface-elevated hover:text-ink"
                >
                  <PencilSimple size={17} weight="bold" />
                </button>
                <button
                  type="button"
                  disabled={saving}
                  onClick={() => handleDelete(srv)}
                  title="Excluir"
                  className="rounded-lg p-2 text-red-500 hover:bg-red-500/10"
                >
                  <Trash size={17} weight="bold" />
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
              {editing ? "Editar Serviço" : "Novo Serviço"}
            </h2>
            <form onSubmit={handleSave} className="mt-4 space-y-4">
              <div>
                <label className="block text-xs font-semibold text-ink">
                  Nome do serviço *
                </label>
                <input
                  type="text"
                  value={name}
                  onChange={(e) => setName(e.target.value)}
                  placeholder="Ex.: Corte Degradê"
                  className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-ink">
                  Descrição
                </label>
                <input
                  type="text"
                  value={description}
                  onChange={(e) => setDescription(e.target.value)}
                  placeholder="Ex.: Acabamento na navalha"
                  className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                />
              </div>
              <div className="grid grid-cols-2 gap-3">
                <div>
                  <label className="block text-xs font-semibold text-ink">
                    Valor (R$)
                  </label>
                  <input
                    type="text"
                    value={price}
                    onChange={(e) => setPrice(e.target.value)}
                    className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                  />
                </div>
                <div>
                  <label className="block text-xs font-semibold text-ink">
                    Duração (min)
                  </label>
                  <input
                    type="number"
                    min={10}
                    step={5}
                    value={duration}
                    onChange={(e) => setDuration(e.target.value)}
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
