import type { Metadata } from "next";
import Link from "next/link";
import {
  ArrowLeft,
  CheckCircle,
  Lightbulb,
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
      <section className="border-b border-line bg-surface">
        <div className="mx-auto max-w-7xl px-4 py-12 sm:px-6 lg:px-8 lg:py-16">
          <Link
            href="/"
            className="inline-flex items-center gap-2 text-sm font-semibold text-ink-muted transition-colors hover:text-ink"
          >
            <ArrowLeft size={16} weight="bold" />
            Voltar para o início
          </Link>

          <p className="mt-6 text-xs font-bold uppercase tracking-[0.18em] text-brand-orange">
            Para barbeiros e donos de barbearia
          </p>
          <h1 className="mt-3 max-w-3xl font-display text-3xl font-extrabold leading-[1.1] tracking-tight text-ink sm:text-5xl">
            O que o Na Régua entrega para a sua barbearia
          </h1>
          <p className="mt-4 max-w-2xl text-base leading-relaxed text-ink-muted">
            Todas as ferramentas para sair do caderno e do WhatsApp lotado,
            organizar sua agenda, acompanhar o caixa e fidelizar seus clientes —
            tudo direto no aplicativo.
          </p>

          <div className="mt-8 flex flex-wrap gap-2">
            {BARBER_FEATURES.map((feature) => (
              <a
                key={feature.slug}
                href={`#${feature.slug}`}
                className="inline-flex items-center gap-2 rounded-full border border-line bg-canvas px-4 py-2 text-xs font-semibold text-ink transition-colors hover:border-brand-orange hover:text-brand-orange"
              >
                <BarberFeatureIcon
                  name={feature.icon}
                  size={15}
                  className="text-brand-orange"
                />
                {feature.shortTitle}
              </a>
            ))}
          </div>
        </div>
      </section>

      <section className="mx-auto max-w-7xl px-4 py-14 sm:px-6 lg:px-8">
        <div className="space-y-8">
          {BARBER_FEATURES.map((feature, index) => (
            <article
              key={feature.slug}
              id={feature.slug}
              className="scroll-mt-24 rounded-2xl border border-line bg-surface p-6 shadow-sm sm:p-8"
            >
              <div className="grid grid-cols-1 gap-8 lg:grid-cols-12">
                <div className="lg:col-span-6">
                  <div className="flex items-center gap-3">
                    <span className="flex h-12 w-12 items-center justify-center rounded-xl bg-brand-purple text-white">
                      <BarberFeatureIcon
                        name={feature.icon}
                        size={24}
                        className="text-brand-orange"
                      />
                    </span>
                    <span className="font-display text-xs font-bold uppercase tracking-wider text-ink-subtle">
                      Função {String(index + 1).padStart(2, "0")}
                    </span>
                  </div>

                  <h2 className="mt-4 font-display text-2xl font-bold tracking-tight text-ink">
                    {feature.title}
                  </h2>
                  <p className="mt-3 text-sm leading-relaxed text-ink-muted sm:text-base">
                    {feature.summary}
                  </p>

                  <div className="mt-5 flex items-start gap-3 rounded-xl border border-brand-orange/25 bg-brand-orange/5 p-4">
                    <Lightbulb
                      size={19}
                      weight="duotone"
                      className="mt-0.5 shrink-0 text-brand-orange"
                    />
                    <p className="text-xs leading-relaxed text-ink sm:text-sm">
                      <strong className="font-bold">Na prática:</strong>{" "}
                      {feature.practicalExample}
                    </p>
                  </div>
                </div>

                <div className="flex flex-col justify-center rounded-xl border border-line bg-canvas p-5 lg:col-span-6 sm:p-6">
                  <p className="text-xs font-bold uppercase tracking-wider text-ink-subtle">
                    O que está incluso no app
                  </p>
                  <ul className="mt-4 space-y-3.5">
                    {feature.highlights.map((item) => (
                      <li
                        key={item}
                        className="flex items-start gap-3 text-sm text-ink"
                      >
                        <CheckCircle
                          size={19}
                          weight="fill"
                          className="mt-0.5 shrink-0 text-brand-orange"
                        />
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
            <h2 className="font-display text-2xl font-bold tracking-tight text-ink sm:text-3xl">
              Funciona para você, sozinho ou com equipe
            </h2>
            <p className="mt-2 text-sm leading-relaxed text-ink-muted">
              Você escolhe o modelo de atendimento na hora de criar a conta e
              pode mudar quando sua barbearia crescer.
            </p>
          </div>

          <div className="mt-8 grid grid-cols-1 gap-6 md:grid-cols-2">
            <div className="rounded-2xl border border-line bg-canvas p-6 sm:p-7">
              <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-brand-orange/15 text-brand-orange">
                <User size={22} weight="duotone" />
              </span>
              <h3 className="mt-4 font-display text-xl font-bold text-ink">
                Barbeiro Autônomo
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-ink-muted">
                Ideal para quem atende sozinho. O cliente vai direto para seus
                serviços e horários sem etapas desnecessárias, com controle
                total da sua cadeira e do seu faturamento.
              </p>
            </div>

            <div className="rounded-2xl border border-line bg-canvas p-6 sm:p-7">
              <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-brand-purple text-white">
                <UsersThree
                  size={22}
                  weight="duotone"
                  className="text-brand-orange"
                />
              </span>
              <h3 className="mt-4 font-display text-xl font-bold text-ink">
                Barbearia com Equipe
              </h3>
              <p className="mt-2 text-sm leading-relaxed text-ink-muted">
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
