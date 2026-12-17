import Link from "next/link";
import { Scissors } from "@phosphor-icons/react/dist/ssr";

export function Footer() {
  return (
    <footer className="border-t border-line bg-surface">
      <div className="mx-auto max-w-7xl px-4 py-10 sm:px-6 lg:px-8">
        <div className="flex flex-col items-start justify-between gap-6 sm:flex-row sm:items-center">
          <div className="flex items-center gap-3">
            <span className="flex h-8 w-8 items-center justify-center rounded-md border border-brand-orange/40 bg-brand-purple text-brand-orange-light">
              <Scissors size={16} weight="bold" />
            </span>
            <div>
              <p className="font-display text-base font-bold tracking-[-0.02em] text-ink">
                Na Régua
              </p>
              <p className="text-xs text-ink-muted">
                Agendamento de barbearias no celular, sem fila e com pagamento no local.
              </p>
            </div>
          </div>

          <div className="flex flex-wrap items-center gap-6 text-sm text-ink-muted">
            <Link
              href="/"
              className="font-medium transition-colors hover:text-ink"
            >
              Início
            </Link>
            <Link
              href="/para-barbeiros"
              className="font-medium transition-colors hover:text-brand-orange"
            >
              Para barbeiros
            </Link>
            <span className="font-display text-xs tracking-wide text-ink-subtle">
              © {new Date().getFullYear()} NA RÉGUA
            </span>
          </div>
        </div>
      </div>
    </footer>
  );
}
