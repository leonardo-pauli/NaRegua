import { CLIENT_HIGHLIGHTS } from "@/data/barber-features";
import { ClientHighlightIcon } from "@/components/landing/FeatureIcon";

export function ClientHighlightsSection() {
  return (
    <section
      id="para-clientes"
      className="mx-auto max-w-7xl px-4 py-20 sm:px-6 lg:px-8"
    >
      <div className="grid grid-cols-1 gap-12 lg:grid-cols-12 lg:gap-16">
        <div className="lg:col-span-4">
          <div className="flex items-center gap-2.5">
            <span className="h-[2px] w-4 bg-brand-orange" />
            <p className="text-[11px] font-bold uppercase tracking-[0.18em] text-brand-orange">
              Para clientes
            </p>
          </div>
          <h2 className="mt-4 font-display text-3xl font-bold leading-[1.12] tracking-[-0.03em] text-ink">
            Tudo o que você precisa para marcar seu corte
          </h2>
          <div className="precision-rule my-5" />
          <p className="text-sm leading-relaxed text-ink-muted">
            Sem mandar mensagem esperando resposta e sem surpresas na hora de
            pagar. Baixe o app e agende no horário exato.
          </p>
        </div>

        <div className="grid grid-cols-1 border-t border-line sm:grid-cols-2 lg:col-span-8">
          {CLIENT_HIGHLIGHTS.map((item, index) => (
            <div
              key={item.title}
              className="border-b border-line py-7 sm:odd:border-r sm:odd:pr-8 sm:even:pl-8"
            >
              <div className="flex items-center justify-between">
                <span className="font-display text-xs font-bold tracking-[0.14em] text-ink-subtle">
                  {String(index + 1).padStart(2, "0")}
                </span>
                <span className="text-brand-orange">
                  <ClientHighlightIcon name={item.icon} size={20} />
                </span>
              </div>
              <h3 className="mt-4 font-display text-lg font-bold tracking-[-0.02em] text-ink">
                {item.title}
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-ink-muted">
                {item.description}
              </p>
            </div>
          ))}
        </div>
      </div>
    </section>
  );
}
