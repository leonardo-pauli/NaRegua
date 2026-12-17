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
    <header className="sticky top-0 z-40 h-16 border-b border-line bg-surface/90 backdrop-blur-md">
      <div className="mx-auto flex h-full max-w-7xl items-center justify-between px-4 sm:px-6 lg:px-8">
        <Link
          href="/"
          className="flex items-center gap-2.5 text-ink transition-opacity hover:opacity-90"
        >
          <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-brand-purple text-white shadow-sm">
            <Scissors size={20} weight="bold" className="text-brand-orange" />
          </span>
          <span className="font-display text-lg font-bold tracking-tight">
            Na Régua
          </span>
        </Link>

        <nav className="hidden items-center gap-7 md:flex">
          <Link
            href="/"
            className={cn(
              "text-sm font-semibold transition-colors",
              !isBarbersPage
                ? "text-ink"
                : "text-ink-muted hover:text-ink"
            )}
          >
            Início
          </Link>
          <Link
            href="/#para-clientes"
            className="text-sm font-medium text-ink-muted transition-colors hover:text-ink"
          >
            Para clientes
          </Link>
          <Link
            href="/para-barbeiros"
            className={cn(
              "text-sm font-semibold transition-colors",
              isBarbersPage
                ? "text-brand-orange"
                : "text-ink-muted hover:text-ink"
            )}
          >
            Para barbeiros
          </Link>
        </nav>

        <div className="hidden items-center gap-3 md:flex">
          <button
            type="button"
            onClick={toggleTheme}
            aria-label="Alternar tema claro e escuro"
            className="flex h-9 w-9 items-center justify-center rounded-xl border border-line bg-surface-elevated text-ink-muted transition-colors hover:text-ink active:scale-[0.97]"
          >
            {theme === "dark" ? (
              <Sun size={18} weight="bold" />
            ) : (
              <Moon size={18} weight="bold" />
            )}
          </button>

          <button
            type="button"
            onClick={() => openDownload("all")}
            className="inline-flex h-10 items-center gap-2 whitespace-nowrap rounded-xl bg-brand-orange px-4 text-sm font-bold text-white shadow-sm transition-all hover:bg-brand-orange-hover active:scale-[0.98]"
          >
            <DownloadSimple size={17} weight="bold" />
            Baixar o app
          </button>
        </div>

        <div className="flex items-center gap-2 md:hidden">
          <button
            type="button"
            onClick={toggleTheme}
            aria-label="Alternar tema"
            className="flex h-9 w-9 items-center justify-center rounded-xl border border-line bg-surface-elevated text-ink-muted"
          >
            {theme === "dark" ? (
              <Sun size={18} weight="bold" />
            ) : (
              <Moon size={18} weight="bold" />
            )}
          </button>
          <button
            type="button"
            onClick={() => setMobileOpen((prev) => !prev)}
            aria-label="Abrir menu"
            className="flex h-9 w-9 items-center justify-center rounded-xl border border-line bg-surface-elevated text-ink"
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
        <div className="border-b border-line bg-surface px-4 pb-5 pt-3 shadow-lg md:hidden">
          <div className="flex flex-col gap-2">
            <Link
              href="/"
              onClick={() => setMobileOpen(false)}
              className="rounded-xl px-3 py-2.5 text-sm font-semibold text-ink hover:bg-surface-elevated"
            >
              Início
            </Link>
            <Link
              href="/#para-clientes"
              onClick={() => setMobileOpen(false)}
              className="rounded-xl px-3 py-2.5 text-sm font-medium text-ink-muted hover:bg-surface-elevated hover:text-ink"
            >
              Para clientes
            </Link>
            <Link
              href="/para-barbeiros"
              onClick={() => setMobileOpen(false)}
              className="rounded-xl px-3 py-2.5 text-sm font-semibold text-brand-orange hover:bg-surface-elevated"
            >
              Para barbeiros
            </Link>
            <button
              type="button"
              onClick={() => {
                setMobileOpen(false);
                openDownload("all");
              }}
              className="mt-2 inline-flex h-11 w-full items-center justify-center gap-2 rounded-xl bg-brand-orange text-sm font-bold text-white"
            >
              <DownloadSimple size={17} weight="bold" />
              Baixar o app
            </button>
          </div>
        </div>
      )}
    </header>
  );
}
