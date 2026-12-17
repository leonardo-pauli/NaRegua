import type { Metadata } from "next";
import Link from "next/link";
import {
  ArrowLeft,
  Check,
  User,
  UsersThree,
} from "@phosphor-icons/react/dist/ssr";
import { BARBER_FEATURES } from "@/data/barber-features";
import { BarberFeatureIcon } from "@/components/landing/FeatureIcon";
import { DownloadBannerSection } from "@/components/landing/DownloadBannerSection";

export const metadata: Metadata = {
  title: "Para Barbeiros | O que o Na Régua entrega",
  description:
    "Conheça todas as funções do aplicativo Na Régua para barbeiros autônomos e barbearias com equipe: agenda anti-conflito, financeiro, comissões, CRM VIP, folgas e portfólio.",
};

export default function ForBarbersPage() {
  return (
    <>
      <section className="border-b-[3px] border-brand-orange bg-brand-purple text-white">
        <div className="mx-auto max-w-7xl px-4 py-14 sm:px-6 lg:px-8 lg:py-20">
          <Link
            href="/"
            className="inline-flex items-center gap-2 text-xs font-bold uppercase tracking-[0.14em] text-white/70 transition-colors hover:text-white"
          >
            <ArrowLeft size={15} weight="bold" />
            Voltar para o início
          </Link>

          <div className="mt-8 flex items-center gap-2.5">
            <span className="h-[2px] w-5 bg-brand-orange" />
            <p className="text-[11px] font-bold uppercase tracking-[0.18em] text-brand-orange-light">
              Para barbeiros e donos de barbearia
            </p>
          </div>

          <h1 className="mt-4 max-w-3xl font-display text-3xl font-bold leading-[1.06] tracking-[-0.035em] sm:text-5xl">
            O que o Na Régua entrega para a sua barbearia
          </h1>
          <p className="mt-4 max-w-2xl text-base leading-relaxed text-white/75">
            Todas as ferramentas para sair do caderno e do WhatsApp lotado,
            organizar sua agenda, acompanhar o caixa e fidelizar seus clientes —
            tudo direto no aplicativo.
          </p>

          <div className="mt-9 flex flex-wrap gap-2">
            {BARBER_FEATURES.map((feature, index) => (
              <a
                key={feature.slug}
                href={`#${feature.slug}`}
                className="inline-flex items-center gap-2 rounded-md border border-white/15 bg-white/5 px-3.5 py-2 text-xs font-semibold text-white/90 transition-colors hover:border-brand-orange hover:bg-brand-orange hover:text-white"
              >
                <span className="font-display text-[11px] text-brand-orange-light">
                  {String(index + 1).padStart(2, "0")}
                </span>
                {feature.shortTitle}
              </a>
            ))}
          </div>
        </div>
      </section>

      <section className="mx-auto max-w-7xl px-4 py-10 sm:px-6 lg:px-8 lg:py-16">
        <div className="divide-y divide-line">
          {BARBER_FEATURES.map((feature, index) => (
            <article
              key={feature.slug}
              id={feature.slug}
              className="scroll-mt-24 py-12 first:pt-4 last:pb-4"
            >
              <div className="grid grid-cols-1 gap-8 lg:grid-cols-12 lg:gap-12">
                <div className="lg:col-span-6">
                  <div className="flex items-center gap-3">
                    <span className="font-display text-sm font-bold tracking-[0.14em] text-brand-orange">
                      {String(index + 1).padStart(2, "0")}
                    </span>
                    <span className="h-px w-6 bg-line" />
                    <span className="text-ink-muted">
                      <BarberFeatureIcon name={feature.icon} size={18} />
                    </span>
                  </div>

                  <h2 className="mt-4 font-display text-2xl font-bold leading-[1.15] tracking-[-0.025em] text-ink sm:text-3xl">
                    {feature.title}
                  </h2>
                  <p className="mt-3 text-sm leading-relaxed text-ink-muted sm:text-base">
                    {feature.summary}
                  </p>

                  <div className="mt-6 border-l-[3px] border-brand-orange bg-surface px-4 py-3.5">
                    <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
                      Na prática
                    </p>
                    <p className="mt-1 text-sm leading-relaxed text-ink">
                      {feature.practicalExample}
                    </p>
                  </div>
                </div>

                <div className="flex flex-col justify-center rounded-xl border border-line bg-surface p-6 lg:col-span-6 sm:p-7">
                  <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-ink-subtle">
                    O que está incluso no app
                  </p>
                  <div className="precision-rule mt-3" />
                  <ul className="mt-5 divide-y divide-line">
                    {feature.highlights.map((item) => (
                      <li
                        key={item}
                        className="flex items-start gap-3 py-3 first:pt-0 last:pb-0 text-sm text-ink"
                      >
                        <span className="mt-0.5 flex h-5 w-5 shrink-0 items-center justify-center rounded bg-brand-orange/12 text-brand-orange">
                          <Check size={13} weight="bold" />
                        </span>
                        <span className="leading-relaxed">{item}</span>
                      </li>
                    ))}
                  </ul>
                </div>
              </div>
            </article>
          ))}
        </div>
      </section>

      <section className="border-t border-line bg-surface py-16">
        <div className="mx-auto max-w-7xl px-4 sm:px-6 lg:px-8">
          <div className="max-w-xl">
            <div className="flex items-center gap-2.5">
              <span className="h-[2px] w-4 bg-brand-orange" />
              <p className="text-[11px] font-bold uppercase tracking-[0.18em] text-brand-orange">
                Flexível para o seu momento
              </p>
            </div>
            <h2 className="mt-3 font-display text-2xl font-bold tracking-[-0.03em] text-ink sm:text-3xl">
              Funciona para você, sozinho ou com equipe
            </h2>
            <p className="mt-2 text-sm leading-relaxed text-ink-muted">
              Você escolhe o modelo de atendimento na hora de criar a conta e
              pode mudar quando sua barbearia crescer.
            </p>
          </div>

          <div className="mt-8 grid grid-cols-1 divide-y divide-line overflow-hidden rounded-xl border border-line bg-canvas md:grid-cols-2 md:divide-x md:divide-y-0">
            <div className="p-7 sm:p-8">
              <div className="flex items-center justify-between">
                <span className="font-display text-xs font-bold tracking-[0.14em] text-brand-orange">
                  MODO 01
                </span>
                <User size={20} weight="bold" className="text-brand-orange" />
              </div>
              <h3 className="mt-4 font-display text-xl font-bold tracking-[-0.02em] text-ink">
                Barbeiro Autônomo
              </h3>
              <p className="mt-2.5 text-sm leading-relaxed text-ink-muted">
                Ideal para quem atende sozinho. O cliente vai direto para seus
                serviços e horários sem etapas desnecessárias, com controle
                total da sua cadeira e do seu faturamento.
              </p>
            </div>

            <div className="p-7 sm:p-8">
              <div className="flex items-center justify-between">
                <span className="font-display text-xs font-bold tracking-[0.14em] text-brand-orange">
                  MODO 02
                </span>
                <UsersThree
                  size={20}
                  weight="bold"
                  className="text-brand-orange"
                />
              </div>
              <h3 className="mt-4 font-display text-xl font-bold tracking-[-0.02em] text-ink">
                Barbearia com Equipe
              </h3>
              <p className="mt-2.5 text-sm leading-relaxed text-ink-muted">
                Cadastre cada barbeiro com percentual de comissão individual,
                deixe o cliente escolher o profissional preferido e acompanhe
                quanto cada membro produziu no financeiro.
              </p>
            </div>
          </div>
        </div>
      </section>

      <DownloadBannerSection
        title="Leve o Na Régua para a sua barbearia"
        subtitle="Baixe o app, crie sua conta de barbeiro em 4 passos rápidos e comece a receber agendamentos hoje mesmo."
      />
    </>
  );
}
