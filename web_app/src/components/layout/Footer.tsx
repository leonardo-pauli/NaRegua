import Link from "next/link";
import { Scissors } from "@phosphor-icons/react/dist/ssr";

export function Footer() {
  return (
    <footer className="border-t border-line bg-surface">
      <div className="mx-auto flex max-w-7xl flex-col items-start justify-between gap-6 px-4 py-10 sm:flex-row sm:items-center sm:px-6 lg:px-8">
        <div className="flex items-center gap-2.5">
          <span className="flex h-8 w-8 items-center justify-center rounded-xl bg-brand-purple text-white">
            <Scissors size={18} weight="bold" className="text-brand-orange" />
          </span>
          <div>
            <p className="font-display text-base font-bold text-ink">
              Na Régua
            </p>
            <p className="text-xs text-ink-muted">
              Agendamento de barbearias no celular, sem fila e com pagamento no local.
            </p>
          </div>
        </div>

        <div className="flex flex-wrap items-center gap-6 text-sm text-ink-muted">
          <Link href="/" className="transition-colors hover:text-ink">
            Início
          </Link>
          <Link
            href="/para-barbeiros"
            className="transition-colors hover:text-ink"
          >
            Para barbeiros
          </Link>
          <span className="text-xs text-ink-subtle">
            © {new Date().getFullYear()} Na Régua
          </span>
        </div>
      </div>
    </footer>
  );
}
