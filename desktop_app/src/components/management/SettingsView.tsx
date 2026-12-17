import { useEffect, useState, type FormEvent } from "react";
import { FloppyDisk } from "@phosphor-icons/react";
import { toast } from "sonner";
import { DAY_LABELS, ORDERED_DAY_KEYS } from "@/domain/working-hours";
import { saveBarberProfilePatch } from "@/services/barber-data.service";
import type { BarberProfile, DayKey, DayWorkingHours } from "@/types/barber";

interface SettingsViewProps {
  profile: BarberProfile;
}

export function SettingsView({ profile }: SettingsViewProps) {
  const [name, setName] = useState(profile.name);
  const [subtitle, setSubtitle] = useState(profile.subtitle);
  const [aboutText, setAboutText] = useState(profile.aboutText);
  const [phoneNumber, setPhoneNumber] = useState(profile.phoneNumber);
  const [address, setAddress] = useState(profile.address);
  const [neighborhood, setNeighborhood] = useState(profile.neighborhood);
  const [city, setCity] = useState(profile.city);
  const [cep, setCep] = useState(profile.cep);
  const [requireConfirmation, setRequireConfirmation] = useState(
    profile.requireConfirmation
  );
  const [cancellationHours, setCancellationHours] = useState(
    profile.cancellationPolicyHours
  );
  const [workingHours, setWorkingHours] = useState<
    Record<DayKey, DayWorkingHours>
  >(profile.workingHours);
  const [saving, setSaving] = useState(false);

  useEffect(() => {
    setName(profile.name);
    setSubtitle(profile.subtitle);
    setAboutText(profile.aboutText);
    setPhoneNumber(profile.phoneNumber);
    setAddress(profile.address);
    setNeighborhood(profile.neighborhood);
    setCity(profile.city);
    setCep(profile.cep);
    setRequireConfirmation(profile.requireConfirmation);
    setCancellationHours(profile.cancellationPolicyHours);
    setWorkingHours(profile.workingHours);
  }, [profile]);

  function updateDay(dayKey: DayKey, patch: Partial<DayWorkingHours>) {
    setWorkingHours((prev) => ({
      ...prev,
      [dayKey]: { ...prev[dayKey], ...patch },
    }));
  }

  async function handleSave(e: FormEvent) {
    e.preventDefault();
    if (name.trim().length < 2) {
      toast.warning("O nome da barbearia precisa ter pelo menos 2 letras.");
      return;
    }

    setSaving(true);
    try {
      await saveBarberProfilePatch({
        ...profile,
        name: name.trim(),
        subtitle: subtitle.trim(),
        aboutText: aboutText.trim(),
        phoneNumber: phoneNumber.trim(),
        address: address.trim(),
        neighborhood: neighborhood.trim(),
        city: city.trim(),
        cep: cep.trim(),
        requireConfirmation,
        cancellationPolicyHours: cancellationHours,
        workingHours,
      });
      toast.success("Configurações da barbearia salvas!");
    } catch {
      toast.error("Não foi possível salvar as configurações.");
    } finally {
      setSaving(false);
    }
  }

  return (
    <form onSubmit={handleSave} className="space-y-6">
      <div className="flex flex-wrap items-center justify-between gap-4">
        <div>
          <h1 className="font-display text-2xl font-extrabold text-ink">
            Configurações da Barbearia
          </h1>
          <p className="text-xs text-ink-muted">
            Qualquer alteração salva aqui atualiza imediatamente o aplicativo
            mobile.
          </p>
        </div>

        <button
          type="submit"
          disabled={saving}
          className="inline-flex h-10 items-center gap-2 rounded-xl bg-brand-orange px-5 text-xs font-bold text-white shadow-sm hover:bg-brand-orange-hover disabled:opacity-50"
        >
          <FloppyDisk size={16} weight="bold" />
          {saving ? "Salvando..." : "Salvar Alterações"}
        </button>
      </div>

      <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
        {/* Left column: Business & Address */}
        <div className="space-y-6 xl:col-span-6">
          <div className="rounded-2xl border border-line bg-surface p-6 space-y-4">
            <h2 className="font-display text-base font-bold text-ink">
              Dados da Barbearia
            </h2>
            <div>
              <label className="block text-xs font-semibold text-ink">
                Nome da Barbearia *
              </label>
              <input
                type="text"
                value={name}
                onChange={(e) => setName(e.target.value)}
                className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold text-ink">
                Slogan / Subtítulo
              </label>
              <input
                type="text"
                value={subtitle}
                onChange={(e) => setSubtitle(e.target.value)}
                className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold text-ink">
                Sobre a barbearia
              </label>
              <textarea
                rows={3}
                value={aboutText}
                onChange={(e) => setAboutText(e.target.value)}
                className="mt-1 w-full resize-none rounded-xl border border-line bg-canvas p-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold text-ink">
                WhatsApp de atendimento
              </label>
              <input
                type="text"
                value={phoneNumber}
                onChange={(e) => setPhoneNumber(e.target.value)}
                className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
          </div>

          <div className="rounded-2xl border border-line bg-surface p-6 space-y-4">
            <h2 className="font-display text-base font-bold text-ink">
              Endereço
            </h2>
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
              <div>
                <label className="block text-xs font-semibold text-ink">
                  CEP
                </label>
                <input
                  type="text"
                  value={cep}
                  onChange={(e) => setCep(e.target.value)}
                  className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink"
                />
              </div>
              <div>
                <label className="block text-xs font-semibold text-ink">
                  Bairro
                </label>
                <input
                  type="text"
                  value={neighborhood}
                  onChange={(e) => setNeighborhood(e.target.value)}
                  className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink"
                />
              </div>
            </div>
            <div>
              <label className="block text-xs font-semibold text-ink">
                Rua e número
              </label>
              <input
                type="text"
                value={address}
                onChange={(e) => setAddress(e.target.value)}
                className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink"
              />
            </div>
            <div>
              <label className="block text-xs font-semibold text-ink">
                Cidade / UF
              </label>
              <input
                type="text"
                value={city}
                onChange={(e) => setCity(e.target.value)}
                className="mt-1 h-10 w-full rounded-xl border border-line bg-canvas px-3 text-sm text-ink"
              />
            </div>
          </div>
        </div>

        {/* Right column: Working Hours & Rules */}
        <div className="space-y-6 xl:col-span-6">
          <div className="rounded-2xl border border-line bg-surface p-6">
            <h2 className="font-display text-base font-bold text-ink">
              Horários de Funcionamento
            </h2>
            <div className="mt-4 space-y-3">
              {ORDERED_DAY_KEYS.map((dayKey) => {
                const day = workingHours[dayKey];
                return (
                  <div
                    key={dayKey}
                    className="flex flex-wrap items-center justify-between gap-3 rounded-xl bg-canvas px-3.5 py-2.5"
                  >
                    <label className="flex min-w-[130px] items-center gap-2.5 text-xs font-bold text-ink">
                      <input
                        type="checkbox"
                        checked={day.isOpen}
                        onChange={(e) =>
                          updateDay(dayKey, { isOpen: e.target.checked })
                        }
                        className="h-4 w-4 accent-brand-orange"
                      />
                      {DAY_LABELS[dayKey]}
                    </label>

                    {day.isOpen ? (
                      <div className="flex items-center gap-2 text-xs">
                        <input
                          type="time"
                          value={day.openTime}
                          onChange={(e) =>
                            updateDay(dayKey, { openTime: e.target.value })
                          }
                          className="h-8 rounded-lg border border-line bg-surface px-2 text-xs text-ink"
                        />
                        <span className="text-ink-subtle">até</span>
                        <input
                          type="time"
                          value={day.closeTime}
                          onChange={(e) =>
                            updateDay(dayKey, { closeTime: e.target.value })
                          }
                          className="h-8 rounded-lg border border-line bg-surface px-2 text-xs text-ink"
                        />
                      </div>
                    ) : (
                      <span className="text-xs font-semibold text-ink-subtle">
                        Fechado
                      </span>
                    )}
                  </div>
                );
              })}
            </div>
          </div>

          <div className="rounded-2xl border border-line bg-surface p-6 space-y-5">
            <h2 className="font-display text-base font-bold text-ink">
              Regras de Agendamento
            </h2>

            <label className="flex cursor-pointer items-start justify-between gap-4 rounded-xl bg-canvas p-4">
              <div>
                <p className="text-sm font-bold text-ink">
                  Exigir confirmação manual
                </p>
                <p className="mt-0.5 text-xs text-ink-muted">
                  {requireConfirmation
                    ? "Novos pedidos ficam pendentes até você aprovar na agenda."
                    : "Agendamento direto ativo: o cliente já reserva confirmado na hora."}
                </p>
              </div>
              <input
                type="checkbox"
                checked={requireConfirmation}
                onChange={(e) => setRequireConfirmation(e.target.checked)}
                className="mt-1 h-4 w-4 accent-brand-orange"
              />
            </label>

            <div>
              <label className="block text-xs font-semibold text-ink">
                Antecedência mínima para cancelamento / remarcação
              </label>
              <div className="mt-2 flex flex-wrap gap-2">
                {[0, 1, 2, 4, 12, 24].map((h) => (
                  <button
                    key={h}
                    type="button"
                    onClick={() => setCancellationHours(h)}
                    className={
                      cancellationHours === h
                        ? "rounded-xl bg-brand-orange px-3.5 py-2 text-xs font-bold text-white"
                        : "rounded-xl border border-line bg-canvas px-3.5 py-2 text-xs font-semibold text-ink-muted hover:text-ink"
                    }
                  >
                    {h === 0 ? "Livre" : `${h}h`}
                  </button>
                ))}
              </div>
            </div>
          </div>
        </div>
      </div>
    </form>
  );
}
