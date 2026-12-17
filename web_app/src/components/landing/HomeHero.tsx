"use client";

import Image from "next/image";
import Link from "next/link";
import {
  AppleLogo,
  ArrowRight,
  DeviceMobile,
  GooglePlayLogo,
} from "@phosphor-icons/react";
import { motion } from "motion/react";
import { useDownloadModal } from "@/contexts/DownloadContext";

export function HomeHero() {
  const { openDownload } = useDownloadModal();

  return (
    <section className="relative overflow-hidden border-b border-line bg-surface">
      <div className="mx-auto grid max-w-7xl grid-cols-1 items-center gap-10 px-4 py-12 sm:px-6 lg:grid-cols-12 lg:gap-12 lg:px-8 lg:py-20">
        <motion.div
          initial={{ opacity: 0, y: 14 }}
          animate={{ opacity: 1, y: 0 }}
          transition={{ duration: 0.45, ease: [0.22, 1, 0.36, 1] }}
          className="lg:col-span-6"
        >
          <p className="text-xs font-bold uppercase tracking-[0.18em] text-brand-orange">
            Aplicativo Android e iOS
          </p>

          <h1 className="mt-4 font-display text-4xl font-extrabold leading-[1.06] tracking-tight text-ink sm:text-5xl lg:text-[3.45rem]">
            Agende seu corte sem fila direto pelo app.
          </h1>

          <p className="mt-5 max-w-[46ch] text-base leading-relaxed text-ink-muted">
            Baixe o Na Régua, encontre barbearias perto de você e reserve seu
            horário em segundos com pagamento direto no local.
          </p>

          <div className="mt-8 flex flex-wrap items-center gap-3">
            <button
              type="button"
              onClick={() => openDownload("android")}
              className="inline-flex h-12 items-center gap-2.5 whitespace-nowrap rounded-xl bg-brand-orange px-5 text-sm font-bold text-white shadow-sm transition-all hover:bg-brand-orange-hover active:scale-[0.98]"
            >
              <GooglePlayLogo size={20} weight="fill" />
              Google Play
            </button>

            <button
              type="button"
              onClick={() => openDownload("ios")}
              className="inline-flex h-12 items-center gap-2.5 whitespace-nowrap rounded-xl bg-brand-purple px-5 text-sm font-bold text-white shadow-sm transition-all hover:bg-brand-purple-soft active:scale-[0.98]"
            >
              <AppleLogo size={20} weight="fill" />
              App Store
            </button>

            <Link
              href="/para-barbeiros"
              className="inline-flex h-12 items-center gap-1.5 whitespace-nowrap rounded-xl border border-line bg-surface-elevated px-4 text-sm font-semibold text-ink transition-colors hover:border-brand-orange/50 hover:text-brand-orange active:scale-[0.98]"
            >
              Sou barbeiro
              <ArrowRight size={16} weight="bold" />
            </Link>
          </div>
        </motion.div>

        <motion.div
          initial={{ opacity: 0, scale: 0.98 }}
          animate={{ opacity: 1, scale: 1 }}
          transition={{ duration: 0.55, delay: 0.08, ease: [0.22, 1, 0.36, 1] }}
          className="lg:col-span-6"
        >
          <div className="relative aspect-[16/10] w-full overflow-hidden rounded-2xl border border-line bg-brand-purple shadow-xl">
            <Image
              src="/images/hero-barbershop.jpg"
              alt="Ambiente moderno de barbearia parceira do aplicativo Na Régua"
              fill
              priority
              sizes="(max-width: 1024px) 100vw, 50vw"
              className="object-cover"
            />
            <div className="absolute inset-0 bg-gradient-to-t from-brand-purple-deep/85 via-brand-purple-deep/15 to-transparent" />

            <div className="absolute bottom-4 left-4 right-4 flex items-center justify-between gap-3 rounded-xl border border-white/15 bg-brand-purple-deep/85 px-4 py-3 text-white backdrop-blur-md">
              <div className="flex items-center gap-2.5">
                <DeviceMobile
                  size={20}
                  weight="duotone"
                  className="shrink-0 text-brand-orange"
                />
                <span className="text-xs font-semibold sm:text-sm">
                  Disponível no app para clientes e barbeiros
                </span>
              </div>
              <span className="hidden rounded-full bg-brand-orange/20 px-2.5 py-0.5 text-[11px] font-bold text-brand-orange sm:inline-block">
                Grátis
              </span>
            </div>
          </div>
        </motion.div>
      </div>
    </section>
  );
}
