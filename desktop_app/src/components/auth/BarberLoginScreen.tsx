import { useState, type FormEvent } from "react";
import {
  CalendarCheck,
  ChartLineUp,
  EnvelopeSimple,
  LockSimple,
  Scissors,
  ShieldWarning,
  UsersThree,
} from "@phosphor-icons/react";
import { toast } from "sonner";
import { useBarberSession } from "@/contexts/BarberSessionContext";
import {
  mapAuthError,
  sendBarberPasswordReset,
} from "@/services/barber-auth.service";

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
      {/* Left Brand Panel */}
      <div className="relative hidden flex-col justify-between overflow-hidden bg-gradient-to-br from-brand-purple via-brand-purple-deep to-[#121024] p-12 text-white lg:col-span-6 lg:flex">
        <div className="flex items-center gap-3">
          <span className="flex h-11 w-11 items-center justify-center rounded-xl bg-brand-orange text-white shadow-lg">
            <Scissors size={24} weight="bold" />
          </span>
          <div>
            <div className="flex items-center gap-2">
              <span className="font-display text-xl font-bold">Na Régua</span>
              <span className="rounded-md bg-brand-orange/20 px-2 py-0.5 text-[11px] font-extrabold tracking-wider text-brand-orange">
                PRO DESKTOP
              </span>
            </div>
            <p className="text-xs text-white/65">
              Console exclusivo para barbearias
            </p>
          </div>
        </div>

        <div className="max-w-lg">
          <h1 className="font-display text-4xl font-extrabold leading-[1.1] tracking-tight">
            Sua barbearia em tela cheia, conectada em tempo real.
          </h1>
          <p className="mt-4 text-base leading-relaxed text-white/75">
            Acompanhe a agenda da recepção, receba notificações no computador,
            controle o caixa e consulte o histórico dos seus clientes sem sair
            da bancada.
          </p>

          <div className="mt-8 space-y-4">
            <div className="flex items-center gap-3.5 text-sm text-white/90">
              <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-white/10 text-brand-orange">
                <CalendarCheck size={18} weight="duotone" />
              </span>
              Agenda sincronizada ao vivo com o app mobile do cliente
            </div>
            <div className="flex items-center gap-3.5 text-sm text-white/90">
              <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-white/10 text-brand-orange">
                <ChartLineUp size={18} weight="duotone" />
              </span>
              Faturamento diário, gráfico de 7 dias e comissões da equipe
            </div>
            <div className="flex items-center gap-3.5 text-sm text-white/90">
              <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-white/10 text-brand-orange">
                <UsersThree size={18} weight="duotone" />
              </span>
              CRM completo com clientes VIP e anotações de corte
            </div>
          </div>
        </div>

        <p className="text-xs text-white/45">
          Use a mesma conta de barbeiro cadastrada no aplicativo Na Régua.
        </p>
      </div>

      {/* Right Login Form */}
      <div className="flex items-center justify-center bg-canvas p-8 lg:col-span-6">
        <div className="w-full max-w-md rounded-2xl border border-line bg-surface p-8 shadow-xl">
          <div className="flex items-center gap-2.5 lg:hidden">
            <span className="flex h-9 w-9 items-center justify-center rounded-xl bg-brand-purple text-white">
              <Scissors size={19} weight="bold" className="text-brand-orange" />
            </span>
            <span className="font-display text-lg font-bold text-ink">
              Na Régua Pro
            </span>
          </div>

          <h2 className="mt-4 font-display text-2xl font-bold text-ink lg:mt-0">
            Entrar no painel do barbeiro
          </h2>
          <p className="mt-1.5 text-sm text-ink-muted">
            Acesso restrito a contas de barbeiro e donos de barbearia.
          </p>

          {displayedError && (
            <div
              role="alert"
              className="mt-5 flex items-start gap-2.5 rounded-xl border border-red-500/30 bg-red-500/10 p-3.5 text-xs font-medium text-red-600 dark:text-red-400"
            >
              <ShieldWarning size={18} weight="fill" className="shrink-0" />
              <span>{displayedError}</span>
            </div>
          )}

          <form onSubmit={handleSubmit} className="mt-6 space-y-4">
            <div className="space-y-1.5">
              <label
                htmlFor="barber-email"
                className="block text-xs font-semibold text-ink"
              >
                E-mail da conta barbeiro
              </label>
              <div className="relative">
                <EnvelopeSimple
                  size={17}
                  className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-ink-subtle"
                />
                <input
                  id="barber-email"
                  type="email"
                  autoComplete="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="barbearia@email.com"
                  className="h-11 w-full rounded-xl border border-line bg-canvas pl-10 pr-3.5 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                />
              </div>
            </div>

            <div className="space-y-1.5">
              <div className="flex items-center justify-between">
                <label
                  htmlFor="barber-password"
                  className="block text-xs font-semibold text-ink"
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
                  size={17}
                  className="pointer-events-none absolute left-3.5 top-1/2 -translate-y-1/2 text-ink-subtle"
                />
                <input
                  id="barber-password"
                  type="password"
                  autoComplete="current-password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  className="h-11 w-full rounded-xl border border-line bg-canvas pl-10 pr-3.5 text-sm text-ink placeholder:text-ink-subtle focus:border-brand-orange focus:outline-none"
                />
              </div>
            </div>

            <button
              type="submit"
              disabled={loading}
              className="mt-2 h-11 w-full rounded-xl bg-brand-orange text-sm font-bold text-white shadow-sm transition-all hover:bg-brand-orange-hover active:scale-[0.98] disabled:opacity-60"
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
  );
}
