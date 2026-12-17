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
      <div className="flex flex-wrap items-end justify-between gap-4 border-b border-line pb-5">
        <div>
          <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
            Estabelecimento
          </p>
          <h1 className="mt-1 font-display text-2xl font-bold tracking-tight text-ink sm:text-[28px]">
            Configurações da Barbearia
          </h1>
          <div className="mt-2 flex items-center gap-2.5">
            <span className="precision-rule" />
            <p className="text-xs text-ink-muted">
              Qualquer alteração salva aqui atualiza imediatamente o aplicativo
              mobile.
            </p>
          </div>
        </div>

        <button
          type="submit"
          disabled={saving}
          className="inline-flex h-10 items-center gap-2 rounded-lg bg-brand-orange px-5 text-xs font-bold tracking-wide text-white transition-colors hover:bg-brand-orange-hover disabled:opacity-50"
        >
          <FloppyDisk size={16} weight="bold" />
          {saving ? "Salvando..." : "Salvar Alterações"}
        </button>
      </div>

      <div className="grid grid-cols-1 gap-6 xl:grid-cols-12">
        {/* Left column: Business & Address */}
        <div className="space-y-6 xl:col-span-6">
          <div className="space-y-4 rounded-xl border border-line bg-surface p-6">
            <div className="flex items-center gap-2.5">
              <span className="precision-rule" />
              <h2 className="font-display text-base font-bold text-ink">
                Dados da Barbearia
              </h2>
            </div>
            <div>
              <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Nome da Barbearia *
              </label>
              <input
                type="text"
                value={name}
                onChange={(e) => setName(e.target.value)}
                className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Slogan / Subtítulo
              </label>
              <input
                type="text"
                value={subtitle}
                onChange={(e) => setSubtitle(e.target.value)}
                className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Sobre a barbearia
              </label>
              <textarea
                rows={3}
                value={aboutText}
                onChange={(e) => setAboutText(e.target.value)}
                className="mt-1.5 w-full resize-none rounded-lg border border-line bg-canvas p-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                WhatsApp de atendimento
              </label>
              <input
                type="text"
                value={phoneNumber}
                onChange={(e) => setPhoneNumber(e.target.value)}
                className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
          </div>

          <div className="space-y-4 rounded-xl border border-line bg-surface p-6">
            <div className="flex items-center gap-2.5">
              <span className="precision-rule" />
              <h2 className="font-display text-base font-bold text-ink">
                Endereço
              </h2>
            </div>
            <div className="grid grid-cols-1 gap-3 sm:grid-cols-2">
              <div>
                <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                  CEP
                </label>
                <input
                  type="text"
                  value={cep}
                  onChange={(e) => setCep(e.target.value)}
                  className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                />
              </div>
              <div>
                <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                  Bairro
                </label>
                <input
                  type="text"
                  value={neighborhood}
                  onChange={(e) => setNeighborhood(e.target.value)}
                  className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
                />
              </div>
            </div>
            <div>
              <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Rua e número
              </label>
              <input
                type="text"
                value={address}
                onChange={(e) => setAddress(e.target.value)}
                className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
            <div>
              <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Cidade / UF
              </label>
              <input
                type="text"
                value={city}
                onChange={(e) => setCity(e.target.value)}
                className="mt-1.5 h-10 w-full rounded-lg border border-line bg-canvas px-3 text-sm text-ink focus:border-brand-orange focus:outline-none"
              />
            </div>
          </div>
        </div>

        {/* Right column: Working Hours & Rules */}
        <div className="space-y-6 xl:col-span-6">
          <div className="rounded-xl border border-line bg-surface p-6">
            <div className="flex items-center gap-2.5">
              <span className="precision-rule" />
              <h2 className="font-display text-base font-bold text-ink">
                Horários de Funcionamento
              </h2>
            </div>
            <div className="mt-4 divide-y divide-line overflow-hidden rounded-lg border border-line bg-canvas">
              {ORDERED_DAY_KEYS.map((dayKey) => {
                const day = workingHours[dayKey];
                return (
                  <div
                    key={dayKey}
                    className="flex flex-wrap items-center justify-between gap-3 px-4 py-2.5"
                  >
                    <label className="flex min-w-[130px] cursor-pointer items-center gap-2.5 text-xs font-bold text-ink">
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
                          className="h-8 rounded-md border border-line bg-surface px-2 text-xs text-ink focus:border-brand-orange focus:outline-none"
                        />
                        <span className="text-ink-subtle">até</span>
                        <input
                          type="time"
                          value={day.closeTime}
                          onChange={(e) =>
                            updateDay(dayKey, { closeTime: e.target.value })
                          }
                          className="h-8 rounded-md border border-line bg-surface px-2 text-xs text-ink focus:border-brand-orange focus:outline-none"
                        />
                      </div>
                    ) : (
                      <span className="text-[11px] font-bold uppercase tracking-wider text-ink-subtle">
                        Fechado
                      </span>
                    )}
                  </div>
                );
              })}
            </div>
          </div>

          <div className="space-y-5 rounded-xl border border-line bg-surface p-6">
            <div className="flex items-center gap-2.5">
              <span className="precision-rule" />
              <h2 className="font-display text-base font-bold text-ink">
                Regras de Agendamento
              </h2>
            </div>

            <label className="flex cursor-pointer items-start justify-between gap-4 rounded-lg border border-line bg-canvas p-4">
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
              <label className="block text-[10.5px] font-bold uppercase tracking-[0.12em] text-ink-subtle">
                Antecedência mínima para cancelamento / remarcação
              </label>
              <div className="mt-2.5 flex flex-wrap gap-2">
                {[0, 1, 2, 4, 12, 24].map((h) => (
                  <button
                    key={h}
                    type="button"
                    onClick={() => setCancellationHours(h)}
                    className={
                      cancellationHours === h
                        ? "rounded-lg bg-brand-orange px-3.5 py-2 text-xs font-bold text-white"
                        : "rounded-lg border border-line bg-canvas px-3.5 py-2 text-xs font-semibold text-ink-muted transition-colors hover:border-brand-orange/40 hover:text-ink"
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
