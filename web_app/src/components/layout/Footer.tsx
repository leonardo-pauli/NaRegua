import Link from "next/link";

export function Footer() {
  return (
    <footer className="border-t border-line bg-surface">
      <div className="mx-auto max-w-7xl px-4 py-10 sm:px-6 lg:px-8">
        <div className="flex flex-col items-start justify-between gap-6 sm:flex-row sm:items-center">
          <div className="flex flex-col items-start gap-2.5">
            <Link
              href="/"
              aria-label="Na Régua — Início"
              className="inline-flex items-center transition-opacity hover:opacity-85"
            >
              <img
                src="/brand/na_regua_logo_dark.png"
                alt="Na Régua"
                className="h-6 w-auto dark:hidden"
              />
              <img
                src="/brand/na_regua_logo.png"
                alt="Na Régua"
                className="hidden h-6 w-auto dark:block"
              />
            </Link>
            <p className="text-xs text-ink-muted">
              Agendamento de barbearias no celular, sem fila e com pagamento no local.
            </p>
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
