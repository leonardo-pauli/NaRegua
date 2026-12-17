"use client";

import {
  createContext,
  useCallback,
  useContext,
  useMemo,
  useState,
  type ReactNode,
} from "react";
import { APP_LINKS } from "@/data/app-links";

export type StorePlatform = "all" | "android" | "ios";

interface DownloadContextValue {
  open: boolean;
  platform: StorePlatform;
  openDownload: (platform?: StorePlatform) => void;
  closeDownload: () => void;
}

const DownloadContext = createContext<DownloadContextValue | null>(null);

export function DownloadProvider({ children }: { children: ReactNode }) {
  const [open, setOpen] = useState(false);
  const [platform, setPlatform] = useState<StorePlatform>("all");

  const openDownload = useCallback((target: StorePlatform = "all") => {
    if (target === "android" && APP_LINKS.playStoreUrl) {
      window.open(APP_LINKS.playStoreUrl, "_blank", "noopener,noreferrer");
      return;
    }
    if (target === "ios" && APP_LINKS.appStoreUrl) {
      window.open(APP_LINKS.appStoreUrl, "_blank", "noopener,noreferrer");
      return;
    }
    setPlatform(target);
    setOpen(true);
  }, []);

  const closeDownload = useCallback(() => setOpen(false), []);

  const value = useMemo(
    () => ({ open, platform, openDownload, closeDownload }),
    [open, platform, openDownload, closeDownload]
  );

  return (
    <DownloadContext.Provider value={value}>
      {children}
    </DownloadContext.Provider>
  );
}

export function useDownloadModal(): DownloadContextValue {
  const ctx = useContext(DownloadContext);
  if (!ctx) {
    throw new Error("useDownloadModal deve ser usado dentro de DownloadProvider");
  }
  return ctx;
}
