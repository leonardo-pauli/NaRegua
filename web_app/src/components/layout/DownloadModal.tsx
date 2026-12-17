"use client";

import { useEffect } from "react";
import {
  AppleLogo,
  Copy,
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
      className="fixed inset-0 z-50 flex items-center justify-center bg-brand-purple-deep/75 p-4"
      onClick={(e) => {
        if (e.target === e.currentTarget) closeDownload();
      }}
    >
      <div className="relative w-full max-w-md overflow-hidden rounded-xl border border-line bg-surface">
        <div className="h-[3px] w-full bg-brand-orange" />

        <div className="p-6 sm:p-7">
          <button
            type="button"
            onClick={closeDownload}
            aria-label="Fechar janela de download"
            className="absolute right-4 top-5 flex h-8 w-8 items-center justify-center rounded-lg border border-line text-ink-muted transition-colors hover:border-brand-orange/40 hover:text-ink"
          >
            <X size={16} weight="bold" />
          </button>

          <div className="flex items-center gap-2">
            <span className="h-[2px] w-4 bg-brand-orange" />
            <span className="text-[11px] font-bold uppercase tracking-[0.14em] text-brand-orange">
              Download oficial
            </span>
          </div>

          <h2
            id="download-modal-title"
            className="mt-3 font-display text-2xl font-bold tracking-[-0.03em] text-ink"
          >
            Baixe o aplicativo Na Régua
          </h2>
          <p className="mt-2 text-sm leading-relaxed text-ink-muted">
            {platform === "android"
              ? "O aplicativo para Android estará disponível em breve na Google Play Store."
              : platform === "ios"
                ? "O aplicativo para iPhone estará disponível em breve na Apple App Store."
                : "Agende seu corte ou gerencie sua barbearia direto pelo celular no Android e no iOS."}
          </p>

          <div className="mt-6 space-y-2.5">
            {APP_LINKS.playStoreUrl ? (
              <a
                href={APP_LINKS.playStoreUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="flex h-12 w-full items-center justify-center gap-2.5 rounded-lg bg-brand-purple text-sm font-bold text-white transition-colors hover:bg-brand-purple-soft"
              >
                <GooglePlayLogo
                  size={19}
                  weight="fill"
                  className="text-brand-orange-light"
                />
                Abrir na Google Play
              </a>
            ) : (
              <div className="flex items-center justify-between rounded-lg border border-line bg-canvas px-4 py-3.5">
                <div className="flex items-center gap-3">
                  <GooglePlayLogo
                    size={21}
                    weight="fill"
                    className="text-brand-orange"
                  />
                  <div>
                    <p className="font-display text-sm font-bold text-ink">
                      Google Play (Android)
                    </p>
                    <p className="text-xs text-ink-muted">
                      Em preparação para publicação
                    </p>
                  </div>
                </div>
                <span className="rounded border border-brand-orange/30 bg-brand-orange/10 px-2 py-0.5 text-[11px] font-bold uppercase tracking-wider text-brand-orange">
                  Em breve
                </span>
              </div>
            )}

            {APP_LINKS.appStoreUrl ? (
              <a
                href={APP_LINKS.appStoreUrl}
                target="_blank"
                rel="noopener noreferrer"
                className="flex h-12 w-full items-center justify-center gap-2.5 rounded-lg bg-brand-purple text-sm font-bold text-white transition-colors hover:bg-brand-purple-soft"
              >
                <AppleLogo size={19} weight="fill" />
                Abrir na App Store
              </a>
            ) : (
              <div className="flex items-center justify-between rounded-lg border border-line bg-canvas px-4 py-3.5">
                <div className="flex items-center gap-3">
                  <AppleLogo size={21} weight="fill" className="text-ink" />
                  <div>
                    <p className="font-display text-sm font-bold text-ink">
                      App Store (iPhone)
                    </p>
                    <p className="text-xs text-ink-muted">
                      Em preparação para publicação
                    </p>
                  </div>
                </div>
                <span className="rounded border border-line bg-surface-elevated px-2 py-0.5 text-[11px] font-bold uppercase tracking-wider text-ink-muted">
                  Em breve
                </span>
              </div>
            )}
          </div>

          <button
            type="button"
            onClick={handleCopySite}
            className="mt-5 inline-flex h-11 w-full items-center justify-center gap-2 rounded-lg border border-line bg-surface-elevated text-xs font-bold text-ink transition-colors hover:border-brand-orange/50 active:scale-[0.98]"
          >
            <Copy size={15} weight="bold" className="text-brand-orange" />
            Copiar link do site para compartilhar
          </button>
        </div>
      </div>
    </div>
  );
}
