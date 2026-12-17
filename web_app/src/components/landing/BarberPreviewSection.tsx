import Link from "next/link";
import { ArrowRight, ArrowUpRight } from "@phosphor-icons/react/dist/ssr";
import { BARBER_FEATURES } from "@/data/barber-features";
import { BarberFeatureIcon } from "@/components/landing/FeatureIcon";

export function BarberPreviewSection() {
  return (
    <section
      id="para-barbeiros-previa"
      className="border-t border-line bg-surface py-16"
    >
      <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
        <div className="flex flex-col items-start justify-between gap-4 sm:flex-row sm:items-end">
          <div className="max-w-xl">
            <h2 className="font-display text-2xl font-bold tracking-tight text-ink sm:text-3xl">
              O que o Na Régua entrega para o barbeiro
            </h2>
            <p className="mt-2 text-sm leading-relaxed text-ink-muted">
              Clique em qualquer função abaixo para ver em detalhes como o app
              organiza sua barbearia no dia a dia.
            </p>
          </div>

          <Link
            href="/para-barbeiros"
            className="inline-flex h-11 shrink-0 items-center gap-2 whitespace-nowrap rounded-xl bg-brand-purple px-5 text-sm font-bold text-white transition-all hover:bg-brand-purple-soft active:scale-[0.98]"
          >
            Ver todos os detalhes
            <ArrowRight size={16} weight="bold" />
          </Link>
        </div>

        <div className="mt-10 grid grid-cols-1 gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {BARBER_FEATURES.map((feature) => (
            <Link
              key={feature.slug}
              href={`/para-barbeiros#${feature.slug}`}
              className="group flex flex-col justify-between rounded-2xl border border-line bg-canvas p-5 transition-all duration-200 hover:-translate-y-0.5 hover:border-brand-orange/60 hover:bg-surface hover:shadow-md"
            >
              <div>
                <div className="flex items-center justify-between gap-3">
                  <span className="flex h-10 w-10 items-center justify-center rounded-xl bg-brand-purple/10 text-brand-purple transition-colors group-hover:bg-brand-orange/15 group-hover:text-brand-orange dark:bg-brand-purple-soft/30 dark:text-white">
                    <BarberFeatureIcon name={feature.icon} size={21} />
                  </span>
                  <ArrowUpRight
                    size={18}
                    weight="bold"
                    className="text-ink-subtle transition-transform group-hover:translate-x-0.5 group-hover:-translate-y-0.5 group-hover:text-brand-orange"
                  />
                </div>

                <h3 className="mt-4 font-display text-lg font-bold text-ink transition-colors group-hover:text-brand-orange">
                  {feature.shortTitle}
                </h3>
                <p className="mt-1.5 text-sm leading-relaxed text-ink-muted">
                  {feature.previewLine}
                </p>
              </div>

              <span className="mt-4 inline-flex items-center gap-1 text-xs font-bold text-brand-purple dark:text-brand-orange">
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
