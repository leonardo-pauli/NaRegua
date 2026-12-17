import { CLIENT_HIGHLIGHTS } from "@/data/barber-features";
import { ClientHighlightIcon } from "@/components/landing/FeatureIcon";

export function ClientHighlightsSection() {
  return (
    <section id="para-clientes" className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8">
      <div className="max-w-xl">
        <h2 className="font-display text-2xl font-bold tracking-tight text-ink sm:text-3xl">
          Tudo o que você precisa para marcar seu corte
        </h2>
        <p className="mt-2 text-sm leading-relaxed text-ink-muted">
          Sem mandar mensagem esperando resposta e sem surpresas na hora de
          pagar. Baixe o app e agende no horário exato.
        </p>
      </div>

      <div className="mt-10 grid grid-cols-1 gap-5 sm:grid-cols-2">
        {CLIENT_HIGHLIGHTS.map((item) => (
          <div
            key={item.title}
            className="flex items-start gap-4 rounded-2xl border border-line bg-surface p-6 transition-colors hover:border-brand-purple/30"
          >
            <span className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl bg-brand-orange/15 text-brand-orange">
              <ClientHighlightIcon name={item.icon} size={22} />
            </span>
            <div>
              <h3 className="font-display text-lg font-bold text-ink">
                {item.title}
              </h3>
              <p className="mt-1.5 text-sm leading-relaxed text-ink-muted">
                {item.description}
              </p>
            </div>
          </div>
        ))}
      </div>
    </section>
  );
}
