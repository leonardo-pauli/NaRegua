"use client";

import { useEffect } from "react";
import {
  AppleLogo,
  Copy,
  DeviceMobile,
  GooglePlayLogo,
  X,
} from "@phosphor-icons/react";
import { toast } from "sonner";
import { useDownloadModal } from "@/contexts/DownloadContext";
import { APP_LINKS } from "@/data/app-links";

export function DownloadModal() {
  const { open, platform, closeDownload } = useDownloadModal();

  useEffect(() => {
    if (!open) return;
    function onKeyDown(e: KeyboardEvent) {
      if (e.key === "Escape") closeDownload();
    }
    window.addEventListener("keydown", onKeyDown);
    return () => window.removeEventListener("keydown", onKeyDown);
  }, [open, closeDownload]);

  if (!open) return null;

  async function handleCopySite() {
    try {
      await navigator.clipboard.writeText(window.location.origin);
      toast.success("Link do Na Régua copiado!");
    } catch {
      toast.info("Copie o endereço diretamente da barra do navegador.");
    }
  }

  return (
    <div
      role="dialog"
      aria-modal="true"
      aria-labelledby="download-modal-title"
      className="fixed inset-0 z-50 flex items-center justify-center bg-black/60 p-4 backdrop-blur-sm"
      onClick={(e) => {
        if (e.target === e.currentTarget) closeDownload();
      }}
    >
      <div className="relative w-full max-w-md rounded-2xl border border-line bg-surface p-6 shadow-2xl sm:p-7">
        <button
          type="button"
          onClick={closeDownload}
          aria-label="Fechar janela de download"
          className="absolute right-4 top-4 flex h-8 w-8 items-center justify-center rounded-xl text-ink-muted transition-colors hover:bg-surface-elevated hover:text-ink"
        >
          <X size={18} weight="bold" />
        </button>

        <span className="flex h-12 w-12 items-center justify-center rounded-2xl bg-brand-orange/15 text-brand-orange">
          <DeviceMobile size={26} weight="duotone" />
        </span>

        <h2
          id="download-modal-title"
          className="mt-4 font-display text-2xl font-bold text-ink"
        >
          Baixe o aplicativo Na Régua
        </h2>
        <p className="mt-1.5 text-sm leading-relaxed text-ink-muted">
          {platform === "android"
            ? "O aplicativo para Android estará disponível em breve na Google Play Store."
            : platform === "ios"
              ? "O aplicativo para iPhone estará disponível em breve na Apple App Store."
              : "Agende seu corte ou gerencie sua barbearia direto pelo celular no Android e no iOS."}
        </p>

        <div className="mt-5 space-y-3">
          {APP_LINKS.playStoreUrl ? (
            <a
              href={APP_LINKS.playStoreUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="flex h-12 w-full items-center justify-center gap-2.5 rounded-xl bg-brand-purple text-sm font-bold text-white transition-colors hover:bg-brand-purple-soft"
            >
              <GooglePlayLogo size={20} weight="fill" className="text-brand-orange" />
              Abrir na Google Play
            </a>
          ) : (
            <div className="flex items-center justify-between rounded-xl border border-line bg-canvas px-4 py-3">
              <div className="flex items-center gap-3">
                <GooglePlayLogo size={22} weight="fill" className="text-brand-orange" />
                <div>
                  <p className="text-sm font-bold text-ink">Google Play (Android)</p>
                  <p className="text-xs text-ink-muted">Em preparação para publicação</p>
                </div>
              </div>
              <span className="rounded-full bg-brand-orange/15 px-2.5 py-0.5 text-[11px] font-bold text-brand-orange">
                Em breve
              </span>
            </div>
          )}

          {APP_LINKS.appStoreUrl ? (
            <a
              href={APP_LINKS.appStoreUrl}
              target="_blank"
              rel="noopener noreferrer"
              className="flex h-12 w-full items-center justify-center gap-2.5 rounded-xl bg-brand-purple text-sm font-bold text-white transition-colors hover:bg-brand-purple-soft"
            >
              <AppleLogo size={20} weight="fill" />
              Abrir na App Store
            </a>
          ) : (
            <div className="flex items-center justify-between rounded-xl border border-line bg-canvas px-4 py-3">
              <div className="flex items-center gap-3">
                <AppleLogo size={22} weight="fill" className="text-ink" />
                <div>
                  <p className="text-sm font-bold text-ink">App Store (iPhone)</p>
                  <p className="text-xs text-ink-muted">Em preparação para publicação</p>
                </div>
              </div>
              <span className="rounded-full bg-brand-purple/10 px-2.5 py-0.5 text-[11px] font-bold text-brand-purple dark:bg-brand-purple-soft/30 dark:text-white">
                Em breve
              </span>
            </div>
          )}
        </div>

        <button
          type="button"
          onClick={handleCopySite}
          className="mt-5 inline-flex h-11 w-full items-center justify-center gap-2 rounded-xl border border-line bg-surface-elevated text-xs font-bold text-ink transition-colors hover:border-brand-orange/40 active:scale-[0.98]"
        >
          <Copy size={15} weight="bold" className="text-brand-orange" />
          Copiar link do site para compartilhar
        </button>
      </div>
    </div>
  );
}
