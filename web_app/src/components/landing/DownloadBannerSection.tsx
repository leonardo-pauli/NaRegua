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
      <div className="flex flex-col items-start justify-between gap-8 rounded-2xl bg-brand-purple p-8 text-white shadow-xl sm:p-12 lg:flex-row lg:items-center">
        <div className="max-w-xl">
          <h2 className="font-display text-2xl font-extrabold tracking-tight sm:text-3xl">
            {title}
          </h2>
          <p className="mt-2.5 text-sm leading-relaxed text-white/80 sm:text-base">
            {subtitle}
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-3">
          <button
            type="button"
            onClick={() => openDownload("android")}
            className="inline-flex h-12 items-center gap-2.5 whitespace-nowrap rounded-xl bg-brand-orange px-5 text-sm font-bold text-white transition-all hover:bg-brand-orange-hover active:scale-[0.98]"
          >
            <GooglePlayLogo size={20} weight="fill" />
            Google Play
          </button>

          <button
            type="button"
            onClick={() => openDownload("ios")}
            className="inline-flex h-12 items-center gap-2.5 whitespace-nowrap rounded-xl border border-white/20 bg-white/10 px-5 text-sm font-bold text-white transition-all hover:bg-white/20 active:scale-[0.98]"
          >
            <AppleLogo size={20} weight="fill" />
            App Store
          </button>
        </div>
      </div>
    </section>
  );
}
