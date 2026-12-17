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
    <aside className="flex h-full w-64 shrink-0 flex-col border-r border-white/10 bg-brand-purple-deep text-white select-none">
      {/* Brand + Shop info */}
      <div className="border-b border-white/10 p-5">
        <div className="flex items-center gap-2.5">
          <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-xl bg-brand-orange text-white shadow-sm">
            <Scissors size={19} weight="bold" />
          </span>
          <div className="min-w-0">
            <div className="flex items-center gap-1.5">
              <span className="font-display text-base font-bold tracking-tight">
                Na Régua
              </span>
              <span className="rounded bg-brand-orange/20 px-1.5 py-0.5 text-[10px] font-extrabold text-brand-orange">
                PRO
              </span>
            </div>
            <p className="truncate text-xs text-white/65">{profile.name}</p>
          </div>
        </div>

        <div className="mt-3.5 flex items-center gap-2 rounded-xl bg-white/5 px-3 py-2 text-xs">
          <span
            className={cn(
              "h-2 w-2 shrink-0 rounded-full",
              openStatus.isOpen ? "bg-emerald-400" : "bg-red-400"
            )}
          />
          <span className="font-semibold text-white/90">
            {openStatus.isOpen ? "Barbearia Aberta" : "Barbearia Fechada"}
          </span>
          <span className="ml-auto text-[10px] text-white/50">
            {openStatus.isManual ? "Manual" : "Auto"}
          </span>
        </div>
      </div>

      {/* Navigation */}
      <nav className="flex-1 overflow-y-auto px-3 py-4">
        <p className="px-3 text-[10px] font-bold uppercase tracking-[0.14em] text-white/40">
          Operação
        </p>
        <div className="mt-2 space-y-1">
          {mainItems.map((item) => {
            const Icon = item.icon;
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => onSelectTab(item.id)}
                className={cn(
                  "flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-semibold transition-all",
                  active
                    ? "bg-brand-orange text-white shadow-sm"
                    : "text-white/75 hover:bg-white/8 hover:text-white"
                )}
              >
                <Icon size={19} weight={active ? "fill" : "duotone"} />
                <span className="flex-1 text-left">{item.label}</span>
                {item.id === "agenda" && pendingCount > 0 && (
                  <span
                    className={cn(
                      "rounded-full px-2 py-0.5 text-[11px] font-bold",
                      active
                        ? "bg-white/25 text-white"
                        : "bg-brand-orange text-white"
                    )}
                  >
                    {pendingCount}
                  </span>
                )}
              </button>
            );
          })}
        </div>

        <p className="mt-6 px-3 text-[10px] font-bold uppercase tracking-[0.14em] text-white/40">
          Gestão da Barbearia
        </p>
        <div className="mt-2 space-y-1">
          {manageItems.map((item) => {
            const Icon = item.icon;
            const active = activeTab === item.id;
            return (
              <button
                key={item.id}
                type="button"
                onClick={() => onSelectTab(item.id)}
                className={cn(
                  "flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-semibold transition-all",
                  active
                    ? "bg-brand-orange text-white shadow-sm"
                    : "text-white/75 hover:bg-white/8 hover:text-white"
                )}
              >
                <Icon size={19} weight={active ? "fill" : "duotone"} />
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
          className="flex flex-1 items-center justify-center gap-2 rounded-xl bg-white/8 px-3 py-2 text-xs font-semibold text-white/85 transition-colors hover:bg-white/15"
        >
          {theme === "dark" ? (
            <>
              <Sun size={15} weight="bold" className="text-brand-orange" />
              Tema Claro
            </>
          ) : (
            <>
              <Moon size={15} weight="bold" className="text-brand-orange" />
              Tema Escuro
            </>
          )}
        </button>

        <button
          type="button"
          onClick={onSignOut}
          title="Sair da conta"
          aria-label="Sair da conta"
          className="flex h-9 w-9 items-center justify-center rounded-xl bg-white/8 text-white/75 transition-colors hover:bg-red-500/20 hover:text-red-300"
        >
          <SignOut size={17} weight="bold" />
        </button>
      </div>
    </aside>
  );
}
