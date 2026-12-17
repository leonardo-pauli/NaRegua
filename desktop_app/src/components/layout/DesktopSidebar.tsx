import {
  CalendarBlank,
  CalendarX,
  ChartLineUp,
  GearSix,
  Moon,
  Scissors,
  SignOut,
  SquaresFour,
  Star,
  Sun,
  UserList,
  UsersThree,
} from "@phosphor-icons/react";
import { useTheme } from "@/contexts/ThemeContext";
import { resolveEffectiveOpenStatus } from "@/domain/working-hours";
import { cn } from "@/lib/cn";
import type { BarberProfile } from "@/types/barber";

export type DesktopTab =
  | "dashboard"
  | "agenda"
  | "financial"
  | "clients"
  | "services"
  | "team"
  | "timeBlocks"
  | "reviews"
  | "settings";

interface DesktopSidebarProps {
  activeTab: DesktopTab;
  onSelectTab: (tab: DesktopTab) => void;
  profile: BarberProfile;
  pendingCount: number;
  onSignOut: () => void;
}

const NAV_ITEMS: Array<{
  id: DesktopTab;
  label: string;
  section: "main" | "manage";
  icon: typeof SquaresFour;
}> = [
  { id: "dashboard", label: "Painel ao Vivo", section: "main", icon: SquaresFour },
  { id: "agenda", label: "Agenda", section: "main", icon: CalendarBlank },
  { id: "financial", label: "Financeiro", section: "main", icon: ChartLineUp },
  { id: "clients", label: "Clientes (CRM)", section: "main", icon: UserList },
  { id: "services", label: "Serviços", section: "manage", icon: Scissors },
  { id: "team", label: "Equipe", section: "manage", icon: UsersThree },
  { id: "timeBlocks", label: "Folgas", section: "manage", icon: CalendarX },
  { id: "reviews", label: "Avaliações", section: "manage", icon: Star },
  { id: "settings", label: "Configurações", section: "manage", icon: GearSix },
];

export function DesktopSidebar({
  activeTab,
  onSelectTab,
  profile,
  pendingCount,
  onSignOut,
}: DesktopSidebarProps) {
  const { theme, toggleTheme } = useTheme();
  const openStatus = resolveEffectiveOpenStatus(profile);

  const mainItems = NAV_ITEMS.filter((i) => i.section === "main");
  const manageItems = NAV_ITEMS.filter((i) => i.section === "manage");

  return (
    <aside className="flex h-full w-64 shrink-0 select-none flex-col border-r border-white/10 bg-brand-purple-deep text-white">
      {/* Brand + Shop info */}
      <div className="border-b border-white/10 p-5">
        <div className="flex items-center gap-3">
          <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg border border-brand-orange/50 bg-brand-purple text-brand-orange-light">
            <Scissors size={18} weight="bold" />
          </span>
          <div className="min-w-0">
            <div className="flex items-center gap-1.5">
              <span className="font-display text-base font-bold tracking-[-0.02em]">
                Na Régua
              </span>
              <span className="rounded border border-brand-orange/40 bg-brand-orange/15 px-1.5 py-0.5 text-[9.5px] font-bold tracking-[0.12em] text-brand-orange-light">
                PRO
              </span>
            </div>
            <p className="truncate text-xs text-white/60">{profile.name}</p>
          </div>
        </div>

        <div className="mt-4 flex items-center gap-2 rounded-lg border border-white/10 bg-white/[0.04] px-3 py-2 text-xs">
          <span
            className={cn(
              "h-2 w-2 shrink-0 rounded-full",
              openStatus.isOpen ? "bg-emerald-400" : "bg-red-400"
            )}
          />
          <span className="font-semibold text-white/90">
            {openStatus.isOpen ? "Barbearia Aberta" : "Barbearia Fechada"}
          </span>
          <span className="ml-auto text-[10px] font-semibold uppercase tracking-wider text-white/45">
            {openStatus.isManual ? "Manual" : "Auto"}
          </span>
        </div>
      </div>

      {/* Navigation */}
      <nav className="flex-1 overflow-y-auto px-3 py-4">
        <p className="px-3 text-[10px] font-bold uppercase tracking-[0.16em] text-white/40">
          Operação
        </p>
        <div className="mt-2 space-y-0.5">
          {mainItems.map((item) => {
            const Icon = item.icon;
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => onSelectTab(item.id)}
                className={cn(
                  "relative flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-semibold transition-colors",
                  active
                    ? "bg-white/[0.09] text-white"
                    : "text-white/65 hover:bg-white/[0.05] hover:text-white"
                )}
              >
                {active && (
                  <span className="absolute bottom-1.5 left-0 top-1.5 w-[3px] rounded-r bg-brand-orange" />
                )}
                <Icon
                  size={18}
                  weight={active ? "fill" : "regular"}
                  className={active ? "text-brand-orange-light" : undefined}
                />
                <span className="flex-1 text-left">{item.label}</span>
                {item.id === "agenda" && pendingCount > 0 && (
                  <span className="rounded bg-brand-orange px-1.5 py-0.5 font-display text-[11px] font-bold text-white">
                    {pendingCount}
                  </span>
                )}
              </button>
            );
          })}
        </div>

        <p className="mt-6 px-3 text-[10px] font-bold uppercase tracking-[0.16em] text-white/40">
          Gestão da Barbearia
        </p>
        <div className="mt-2 space-y-0.5">
          {manageItems.map((item) => {
            const Icon = item.icon;
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => onSelectTab(item.id)}
                className={cn(
                  "relative flex w-full items-center gap-3 rounded-lg px-3 py-2.5 text-sm font-semibold transition-colors",
                  active
                    ? "bg-white/[0.09] text-white"
                    : "text-white/65 hover:bg-white/[0.05] hover:text-white"
                )}
              >
                {active && (
                  <span className="absolute bottom-1.5 left-0 top-1.5 w-[3px] rounded-r bg-brand-orange" />
                )}
                <Icon
                  size={18}
                  weight={active ? "fill" : "regular"}
                  className={active ? "text-brand-orange-light" : undefined}
                />
                <span className="flex-1 text-left">{item.label}</span>
              </button>
            );
          })}
        </div>
      </nav>

      {/* Footer Controls */}
      <div className="flex items-center gap-2 border-t border-white/10 p-3">
        <button
          type="button"
          onClick={toggleTheme}
          className="flex flex-1 items-center justify-center gap-2 rounded-lg border border-white/10 bg-white/[0.04] px-3 py-2 text-xs font-semibold text-white/85 transition-colors hover:bg-white/10"
        >
          {theme === "dark" ? (
            <>
              <Sun size={15} weight="bold" className="text-brand-orange-light" />
              Tema Claro
            </>
          ) : (
            <>
              <Moon size={15} weight="bold" className="text-brand-orange-light" />
              Tema Escuro
            </>
          )}
        </button>

        <button
          type="button"
          onClick={onSignOut}
          title="Sair da conta"
          aria-label="Sair da conta"
          className="flex h-9 w-9 items-center justify-center rounded-lg border border-white/10 bg-white/[0.04] text-white/70 transition-colors hover:border-red-400/40 hover:bg-red-500/15 hover:text-red-300"
        >
          <SignOut size={16} weight="bold" />
        </button>
      </div>
    </aside>
  );
}
