"use client";

import Image from "next/image";
import Link from "next/link";
import {
  AppleLogo,
  ArrowRight,
  GooglePlayLogo,
} from "@phosphor-icons/react";
import { motion } from "motion/react";
import { useDownloadModal } from "@/contexts/DownloadContext";

export function HomeHero() {
  const { openDownload } = useDownloadModal();

  return (
    <section className="border-b border-line bg-surface">
      <div className="mx-auto grid max-w-7xl grid-cols-1 items-center gap-12 px-4 py-14 sm:px-6 lg:grid-cols-12 lg:gap-14 lg:px-8 lg:py-24">
        <motion.div
          initial={{ opacity: 0, y: 12 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.4, ease: [0.22, 1, 0.36, 1] }}
          className="lg:col-span-6"
        >
          <div className="flex items-center gap-2.5">
            <span className="h-[2px] w-5 bg-brand-orange" />
            <p className="text-[11px] font-bold uppercase tracking-[0.18em] text-brand-orange">
              Aplicativo Android e iOS
            </p>
          </div>

          <h1 className="mt-5 font-display text-4xl font-bold leading-[1.04] tracking-[-0.035em] text-ink sm:text-5xl lg:text-[3.55rem]">
            Agende seu corte sem fila direto pelo app.
          </h1>

          <div className="precision-rule my-6 max-w-sm" />

          <p className="max-w-[46ch] text-base leading-relaxed text-ink-muted">
            Baixe o Na Régua, encontre barbearias perto de você e reserve seu
            horário em segundos com pagamento direto no local.
          </p>

          <div className="mt-8 flex flex-wrap items-center gap-3">
            <button
              type="button"
              onClick={() => openDownload("android")}
              className="inline-flex h-12 items-center gap-2.5 whitespace-nowrap rounded-lg bg-brand-orange px-5 text-sm font-bold text-white transition-colors hover:bg-brand-orange-hover active:scale-[0.98]"
            >
              <GooglePlayLogo size={19} weight="fill" />
              Google Play
            </button>

            <button
              type="button"
              onClick={() => openDownload("ios")}
              className="inline-flex h-12 items-center gap-2.5 whitespace-nowrap rounded-lg bg-brand-purple px-5 text-sm font-bold text-white transition-colors hover:bg-brand-purple-soft active:scale-[0.98]"
            >
              <AppleLogo size={19} weight="fill" />
              App Store
            </button>

            <Link
              href="/para-barbeiros"
              className="inline-flex h-12 items-center gap-2 whitespace-nowrap rounded-lg border border-line bg-canvas px-4 text-sm font-semibold text-ink transition-colors hover:border-brand-orange hover:text-brand-orange active:scale-[0.98]"
            >
              Sou barbeiro
              <ArrowRight size={15} weight="bold" />
            </Link>
          </div>

          <div className="mt-9 flex flex-wrap items-center gap-x-6 gap-y-2 border-t border-line pt-5 text-xs font-medium text-ink-muted">
            <span>Horários reais em tempo real</span>
            <span className="h-1 w-1 rounded-full bg-brand-orange" />
            <span>Pagamento direto no local</span>
            <span className="h-1 w-1 rounded-full bg-brand-orange" />
            <span>Grátis para clientes</span>
          </div>
        </motion.div>

        <motion.div
          initial={{ opacity: 0, y: 14 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.45, delay: 0.06, ease: [0.22, 1, 0.36, 1] }}
          className="lg:col-span-6"
        >
          <div className="overflow-hidden rounded-xl border border-line bg-brand-purple">
            <div className="relative aspect-[16/10] w-full">
              <Image
                src="/images/hero-barbershop.jpg"
                alt="Ambiente moderno de barbearia parceira do aplicativo Na Régua"
                fill
                priority
                sizes="(max-width: 1024px) 100vw, 50vw"
                className="object-cover"
              />
            </div>

            <div className="border-t-2 border-brand-orange bg-brand-purple px-5 py-4 text-white">
              <div className="flex items-center justify-between gap-4">
                <div>
                  <p className="text-[10px] font-bold uppercase tracking-[0.16em] text-brand-orange-light">
                    Clientes e barbeiros
                  </p>
                  <p className="mt-0.5 font-display text-sm font-semibold sm:text-base">
                    Um aplicativo completo para agendar e gerenciar barbearias.
                  </p>
                </div>
                <span className="shrink-0 rounded border border-brand-orange/50 bg-brand-orange px-2.5 py-1 text-[11px] font-bold uppercase tracking-wider text-white">
                  Grátis
                </span>
              </div>
            </div>
          </div>
        </motion.div>
      </div>
    </section>
  );
}
