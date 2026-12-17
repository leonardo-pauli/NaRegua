"use client";

import type { ReactNode } from "react";
import { Toaster } from "sonner";
import { DownloadProvider } from "@/contexts/DownloadContext";
import { ThemeProvider, useTheme } from "@/contexts/ThemeContext";
import { DownloadModal } from "@/components/layout/DownloadModal";

function ThemedToaster() {
  const { theme } = useTheme();
  return (
    <Toaster
      theme={theme}
      position="top-right"
      richColors
      closeButton
      toastOptions={{
        style: {
          borderRadius: "10px",
        },
      }}
    />
  );
}

export function Providers({ children }: { children: ReactNode }) {
  return (
    <ThemeProvider>
      <DownloadProvider>
        {children}
        <DownloadModal />
        <ThemedToaster />
      </DownloadProvider>
    </ThemeProvider>
  );
}
