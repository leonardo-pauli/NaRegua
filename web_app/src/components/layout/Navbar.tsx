"use client";

import { useState } from "react";
import Link from "next/link";
import { usePathname } from "next/navigation";
import {
  DownloadSimple,
  List,
  Moon,
  Scissors,
  Sun,
  X,
} from "@phosphor-icons/react";
import { useDownloadModal } from "@/contexts/DownloadContext";
import { useTheme } from "@/contexts/ThemeContext";
import { cn } from "@/lib/cn";

export function Navbar() {
  const pathname = usePathname();
  const { theme, toggleTheme } = useTheme();
  const { openDownload } = useDownloadModal();
  const [mobileOpen, setMobileOpen] = useState(false);

  const isBarbersPage = pathname === "/para-barbeiros";

  return (
    <header className="sticky top-0 z-40 border-b border-line bg-surface">
      <div className="mx-auto flex h-16 max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        <Link
          href="/"
          className="group flex items-center gap-3 text-ink transition-opacity hover:opacity-90"
        >
          <span className="flex h-9 w-9 items-center justify-center rounded-lg border border-brand-orange/40 bg-brand-purple text-brand-orange-light">
            <Scissors size={18} weight="bold" />
          </span>
          <div className="flex flex-col">
            <span className="font-display text-base font-bold leading-none tracking-[-0.03em]">
              Na Régua
            </span>
            <span className="mt-1 h-[2px] w-5 bg-brand-orange transition-all duration-200 group-hover:w-8" />
          </div>
        </Link>

        <nav className="hidden h-full items-center gap-8 md:flex">
          <Link
            href="/"
            className={cn(
              "relative flex h-full items-center text-sm font-semibold transition-colors",
              !isBarbersPage
                ? "text-ink after:absolute after:bottom-0 after:left-0 after:right-0 after:h-[2px] after:bg-brand-orange"
                : "text-ink-muted hover:text-ink"
            )}
          >
            Início
          </Link>
          <Link
            href="/#para-clientes"
            className="flex h-full items-center text-sm font-medium text-ink-muted transition-colors hover:text-ink"
          >
            Para clientes
          </Link>
          <Link
            href="/para-barbeiros"
            className={cn(
              "relative flex h-full items-center text-sm font-semibold transition-colors",
              isBarbersPage
                ? "text-ink after:absolute after:bottom-0 after:left-0 after:right-0 after:h-[2px] after:bg-brand-orange"
                : "text-ink-muted hover:text-ink"
            )}
          >
            Para barbeiros
          </Link>
        </nav>

        <div className="hidden items-center gap-2.5 md:flex">
          <button
            type="button"
            onClick={toggleTheme}
            aria-label="Alternar tema claro e escuro"
            className="flex h-10 w-10 items-center justify-center rounded-lg border border-line bg-canvas text-ink-muted transition-colors hover:border-brand-orange/50 hover:text-ink active:scale-[0.98]"
          >
            {theme === "dark" ? (
              <Sun size={17} weight="bold" />
            ) : (
              <Moon size={17} weight="bold" />
            )}
          </button>

          <button
            type="button"
            onClick={() => openDownload("all")}
            className="inline-flex h-10 items-center gap-2 whitespace-nowrap rounded-lg bg-brand-orange px-4 text-sm font-bold text-white transition-colors hover:bg-brand-orange-hover active:scale-[0.98]"
          >
            <DownloadSimple size={16} weight="bold" />
            Baixar o app
          </button>
        </div>

        <div className="flex items-center gap-2 md:hidden">
          <button
            type="button"
            onClick={toggleTheme}
            aria-label="Alternar tema"
            className="flex h-9 w-9 items-center justify-center rounded-lg border border-line bg-canvas text-ink-muted"
          >
            {theme === "dark" ? (
              <Sun size={17} weight="bold" />
            ) : (
              <Moon size={17} weight="bold" />
            )}
          </button>
          <button
            type="button"
            onClick={() => setMobileOpen((prev) => !prev)}
            aria-label="Abrir menu"
            className="flex h-9 w-9 items-center justify-center rounded-lg border border-line bg-canvas text-ink"
          >
            {mobileOpen ? (
              <X size={18} weight="bold" />
            ) : (
              <List size={18} weight="bold" />
            )}
          </button>
        </div>
      </div>

      {mobileOpen && (
        <div className="border-t border-line bg-surface px-4 pb-5 pt-3 md:hidden">
          <div className="flex flex-col divide-y divide-line">
            <Link
              href="/"
              onClick={() => setMobileOpen(false)}
              className="py-3 text-sm font-semibold text-ink"
            >
              Início
            </Link>
            <Link
              href="/#para-clientes"
              onClick={() => setMobileOpen(false)}
              className="py-3 text-sm font-medium text-ink-muted hover:text-ink"
            >
              Para clientes
            </Link>
            <Link
              href="/para-barbeiros"
              onClick={() => setMobileOpen(false)}
              className="py-3 text-sm font-semibold text-brand-orange"
            >
              Para barbeiros
            </Link>
          </div>
          <button
            type="button"
            onClick={() => {
              setMobileOpen(false);
              openDownload("all");
            }}
            className="mt-4 inline-flex h-11 w-full items-center justify-center gap-2 rounded-lg bg-brand-orange text-sm font-bold text-white transition-colors hover:bg-brand-orange-hover"
          >
            <DownloadSimple size={16} weight="bold" />
            Baixar o app
          </button>
        </div>
      )}
    </header>
  );
}
