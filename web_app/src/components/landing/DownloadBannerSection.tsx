"use client";

import { AppleLogo, GooglePlayLogo } from "@phosphor-icons/react";
import { useDownloadModal } from "@/contexts/DownloadContext";

interface DownloadBannerSectionProps {
  title?: string;
  subtitle?: string;
}

export function DownloadBannerSection({
  title = "Pronto para deixar seu corte na régua?",
  subtitle = "Baixe o aplicativo gratuitamente no Android ou iPhone e comece a usar em menos de 1 minuto.",
}: DownloadBannerSectionProps) {
  const { openDownload } = useDownloadModal();

  return (
    <section className="mx-auto max-w-7xl px-4 py-16 sm:px-6 lg:px-8">
      <div className="relative overflow-hidden rounded-xl border border-white/10 bg-brand-purple text-white">
        <div className="h-[3px] w-full bg-brand-orange" />

        {/* Minimal architectural precision vertical hairlines */}
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-y-0 right-10 hidden w-px bg-white/[0.06] lg:block"
        />
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-y-0 right-20 hidden w-px bg-white/[0.06] lg:block"
        />

        <div className="flex flex-col items-start justify-between gap-8 p-8 sm:p-12 lg:flex-row lg:items-center">
          <div className="max-w-xl">
            <div className="flex items-center gap-2.5">
              <span className="h-[2px] w-4 bg-brand-orange" />
              <p className="text-[11px] font-bold uppercase tracking-[0.18em] text-brand-orange-light">
                Comece agora
              </p>
            </div>
            <h2 className="mt-3 font-display text-2xl font-bold leading-[1.12] tracking-[-0.03em] sm:text-3xl">
              {title}
            </h2>
            <p className="mt-3 text-sm leading-relaxed text-white/75 sm:text-base">
              {subtitle}
            </p>
          </div>

          <div className="relative z-10 flex flex-wrap items-center gap-3">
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
              className="inline-flex h-12 items-center gap-2.5 whitespace-nowrap rounded-lg border border-white/20 bg-white/5 px-5 text-sm font-bold text-white transition-colors hover:bg-white/15 active:scale-[0.98]"
            >
              <AppleLogo size={19} weight="fill" />
              App Store
            </button>
          </div>
        </div>
      </div>
    </section>
  );
}
