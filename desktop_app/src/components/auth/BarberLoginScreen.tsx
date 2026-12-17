import { useState, type FormEvent } from "react";
import {
  Check,
  EnvelopeSimple,
  LockSimple,
  Scissors,
  ShieldWarning,
} from "@phosphor-icons/react";
import { toast } from "sonner";
import { useBarberSession } from "@/contexts/BarberSessionContext";
import {
  mapAuthError,
  sendBarberPasswordReset,
} from "@/services/barber-auth.service";

const HIGHLIGHTS = [
  "Agenda sincronizada ao vivo com o aplicativo mobile do cliente",
  "Faturamento diário, gráfico de 7 dias e comissões da equipe",
  "CRM completo com clientes VIP e anotações técnicas de corte",
];

export function BarberLoginScreen() {
  const { signIn, roleError, clearRoleError } = useBarberSession();
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState<string | null>(null);
  const [loading, setLoading] = useState(false);

  const displayedError = roleError ?? error;

  async function handleSubmit(e: FormEvent) {
    e.preventDefault();
    clearRoleError();
    setError(null);

    if (!email.trim() || !password) {
      setError("Informe seu e-mail e sua senha de barbeiro.");
      return;
    }

    setLoading(true);
    try {
      await signIn(email, password);
      toast.success("Bem-vindo ao Na Régua Pro Desktop!");
    } catch (err) {
      const msg = mapAuthError(err);
      setError(msg);
      toast.error(msg);
    } finally {
      setLoading(false);
    }
  }

  async function handleResetPassword() {
    if (!email.trim()) {
      setError("Digite seu e-mail acima para enviarmos o link de recuperação.");
      return;
    }
    try {
      await sendBarberPasswordReset(email);
      toast.success("Link de recuperação enviado para seu e-mail.");
    } catch (err) {
      toast.error(mapAuthError(err));
    }
  }

  return (
    <div className="grid h-full grid-cols-1 lg:grid-cols-12">
      {/* Left Brand Showcase — solid deep plum + burnt-orange precision border */}
      <div className="relative hidden flex-col justify-between overflow-hidden border-r-[3px] border-brand-orange bg-brand-purple p-12 text-white lg:col-span-6 lg:flex">
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-y-0 right-10 w-px bg-white/[0.06]"
        />
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-y-0 right-20 w-px bg-white/[0.06]"
        />

        <div className="flex items-center gap-3">
          <span className="flex h-10 w-10 items-center justify-center rounded-lg border border-brand-orange/50 bg-white/5 text-brand-orange-light">
            <Scissors size={20} weight="bold" />
          </span>
          <div>
            <div className="flex items-center gap-2">
              <span className="font-display text-lg font-bold tracking-[-0.02em]">
                Na Régua
              </span>
              <span className="rounded border border-brand-orange/40 bg-brand-orange/15 px-1.5 py-0.5 text-[10px] font-bold uppercase tracking-[0.12em] text-brand-orange-light">
                PRO DESKTOP
              </span>
            </div>
            <p className="text-xs text-white/60">
              Console operacional para barbearias
            </p>
          </div>
        </div>

        <div className="max-w-lg">
          <div className="flex items-center gap-2.5">
            <span className="h-[2px] w-5 bg-brand-orange" />
            <span className="text-[11px] font-bold uppercase tracking-[0.18em] text-brand-orange-light">
              Exclusivo para barbeiros
            </span>
          </div>

          <h1 className="mt-4 font-display text-4xl font-bold leading-[1.08] tracking-[-0.035em]">
            Sua barbearia em tela cheia, conectada em tempo real.
          </h1>
          <p className="mt-4 text-sm leading-relaxed text-white/75 sm:text-base">
            Acompanhe a agenda da recepção, controle o caixa e consulte o
            histórico dos seus clientes sem sair da bancada.
          </p>

          <ul className="mt-8 space-y-3.5 border-t border-white/10 pt-7">
            {HIGHLIGHTS.map((item) => (
              <li
                key={item}
                className="flex items-start gap-3 text-sm text-white/90"
              >
                <span className="mt-0.5 flex h-5 w-5 shrink-0 items-center justify-center rounded bg-brand-orange/20 text-brand-orange-light">
                  <Check size={12} weight="bold" />
                </span>
                <span>{item}</span>
              </li>
            ))}
          </ul>
        </div>

        <p className="text-xs text-white/45">
          Use a mesma conta de barbeiro cadastrada no aplicativo Na Régua.
        </p>
      </div>

      {/* Right Login Form */}
      <div className="flex items-center justify-center bg-canvas p-8 lg:col-span-6">
        <div className="w-full max-w-md overflow-hidden rounded-xl border border-line bg-surface">
          <div className="h-[3px] w-full bg-brand-orange lg:hidden" />

          <div className="p-8">
            <div className="flex items-center gap-2.5 lg:hidden">
              <span className="flex h-9 w-9 items-center justify-center rounded-lg border border-brand-orange/40 bg-brand-purple text-brand-orange-light">
                <Scissors size={18} weight="bold" />
              </span>
              <span className="font-display text-lg font-bold tracking-tight text-ink">
                Na Régua Pro
              </span>
            </div>

            <h2 className="mt-4 font-display text-2xl font-bold tracking-[-0.03em] text-ink lg:mt-0">
              Entrar no painel do barbeiro
            </h2>
            <p className="mt-1.5 text-sm text-ink-muted">
              Acesso restrito a contas de barbeiro e donos de barbearia.
            </p>

            {displayedError && (
              <div
                role="alert"
                className="mt-5 flex items-start gap-2.5 rounded-lg border border-red-500/35 bg-red-500/10 p-3.5 text-xs font-medium text-red-600 dark:text-red-400"
              >
                <ShieldWarning size={17} weight="fill" className="shrink-0" />
                <span>{displayedError}</span>
              </div>
            )}

            <form onSubmit={handleSubmit} className="mt-6 space-y-4">
              <div className="space-y-1.5">
                <label
                  htmlFor="barber-email"
                  className="block text-[11px] font-bold uppercase tracking-[0.1em] text-ink-muted"
                >
                  E-mail da conta barbeiro
                </label>
                <div className="relative">
                  <EnvelopeSimple
                    size={16}
                    className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-ink-subtle"
                  />
                  <input
                    id="barber-email"
                    type="email"
                    autoComplete="email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="barbearia@email.com"
                    className="h-11 w-full rounded-lg border border-line bg-canvas pl-10 pr-3.5 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                  />
                </div>
              </div>

              <div className="space-y-1.5">
                <div className="flex items-center justify-between">
                  <label
                    htmlFor="barber-password"
                    className="block text-[11px] font-bold uppercase tracking-[0.1em] text-ink-muted"
                  >
                    Senha
                  </label>
                  <button
                    type="button"
                    onClick={handleResetPassword}
                    className="text-xs font-semibold text-brand-orange hover:underline"
                  >
                    Esqueci minha senha
                  </button>
                </div>
                <div className="relative">
                  <LockSimple
                    size={16}
                    className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-ink-subtle"
                  />
                  <input
                    id="barber-password"
                    type="password"
                    autoComplete="current-password"
                    value={password}
                    onChange={(e) => setPassword(e.target.value)}
                    placeholder="••••••••"
                    className="h-11 w-full rounded-lg border border-line bg-canvas pl-10 pr-3.5 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                  />
                </div>
              </div>

              <button
                type="submit"
                disabled={loading}
                className="mt-2 h-11 w-full rounded-lg bg-brand-orange text-sm font-bold text-white transition-colors hover:bg-brand-orange-hover active:scale-[0.99] disabled:opacity-60"
              >
                {loading ? "Verificando conta..." : "Acessar Painel"}
              </button>
            </form>

            <p className="mt-6 border-t border-line pt-4 text-center text-xs text-ink-muted">
              Ainda não cadastrou sua barbearia? Crie sua conta de barbeiro pelo
              aplicativo mobile Na Régua.
            </p>
          </div>
        </div>
      </div>
    </div>
  );
}
