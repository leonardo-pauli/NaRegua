import Link from "next/link";
import { ArrowRight, ArrowUpRight } from "@phosphor-icons/react/dist/ssr";
import { BARBER_FEATURES } from "@/data/barber-features";
import { BarberFeatureIcon } from "@/components/landing/FeatureIcon";

export function BarberPreviewSection() {
  return (
    <section
      id="para-barbeiros-previa"
      className="border-t border-line bg-surface py-20"
    >
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col items-start justify-between gap-6 sm:flex-row sm:items-end">
          <div className="max-w-xl">
            <div className="flex items-center gap-2.5">
              <span className="h-[2px] w-4 bg-brand-orange" />
              <p className="text-[11px] font-bold uppercase tracking-[0.18em] text-brand-orange">
                Gestão profissional
              </p>
            </div>
            <h2 className="mt-3 font-display text-3xl font-bold leading-[1.12] tracking-[-0.03em] text-ink sm:text-4xl">
              O que o Na Régua entrega para o barbeiro
            </h2>
            <p className="mt-3 text-sm leading-relaxed text-ink-muted">
              Clique em qualquer função abaixo para ver em detalhes como o app
              organiza sua barbearia no dia a dia.
            </p>
          </div>

          <Link
            href="/para-barbeiros"
            className="inline-flex h-11 shrink-0 items-center gap-2 whitespace-nowrap rounded-lg bg-brand-purple px-5 text-sm font-bold text-white transition-colors hover:bg-brand-purple-soft active:scale-[0.98]"
          >
            Ver todos os detalhes
            <ArrowRight size={15} weight="bold" />
          </Link>
        </div>

        <div className="precision-rule mt-8" />

        <div className="mt-10 grid grid-cols-1 border-l border-t border-line sm:grid-cols-2 lg:grid-cols-3">
          {BARBER_FEATURES.map((feature, index) => (
            <Link
              key={feature.slug}
              href={`/para-barbeiros#${feature.slug}`}
              className="group relative flex flex-col justify-between border-b border-r border-line bg-canvas p-6 transition-colors duration-200 hover:bg-surface sm:p-7"
            >
              <span className="absolute bottom-0 left-0 top-0 w-[3px] bg-brand-orange opacity-0 transition-opacity duration-200 group-hover:opacity-100" />

              <div>
                <div className="flex items-center justify-between gap-3">
                  <div className="flex items-center gap-2.5">
                    <span className="font-display text-xs font-bold tracking-[0.14em] text-ink-subtle">
                      {String(index + 1).padStart(2, "0")}
                    </span>
                    <span className="text-brand-orange">
                      <BarberFeatureIcon name={feature.icon} size={18} />
                    </span>
                  </div>
                  <ArrowUpRight
                    size={17}
                    weight="bold"
                    className="text-ink-subtle transition-transform duration-200 group-hover:translate-x-0.5 group-hover:-translate-y-0.5 group-hover:text-brand-orange"
                  />
                </div>

                <h3 className="mt-5 font-display text-lg font-bold tracking-[-0.02em] text-ink transition-colors group-hover:text-brand-orange">
                  {feature.shortTitle}
                </h3>
                <p className="mt-2 text-sm leading-relaxed text-ink-muted">
                  {feature.previewLine}
                </p>
              </div>

              <span className="mt-6 inline-flex items-center gap-1.5 text-xs font-bold text-ink transition-colors group-hover:text-brand-orange">
                Ver detalhes da função
                <ArrowRight
                  size={13}
                  weight="bold"
                  className="transition-transform group-hover:translate-x-0.5"
                />
              </span>
            </Link>
          ))}
        </div>
      </div>
    </section>
  );
}
