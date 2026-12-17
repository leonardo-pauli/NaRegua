import { useState } from "react";
import { SignOut } from "@phosphor-icons/react";
import { Toaster } from "sonner";
import {
  BarberSessionProvider,
  useBarberSession,
} from "@/contexts/BarberSessionContext";
import { ThemeProvider, useTheme } from "@/contexts/ThemeContext";
import { BarberLoginScreen } from "@/components/auth/BarberLoginScreen";
import {
  DesktopSidebar,
  type DesktopTab,
} from "@/components/layout/DesktopSidebar";
import { DashboardView } from "@/components/dashboard/DashboardView";
import { AgendaView } from "@/components/agenda/AgendaView";
import { ManualAppointmentModal } from "@/components/agenda/ManualAppointmentModal";
import { FinancialView } from "@/components/financial/FinancialView";
import { ClientsView } from "@/components/clients/ClientsView";
import { ServicesView } from "@/components/management/ServicesView";
import { TeamView } from "@/components/management/TeamView";
import { TimeBlocksView } from "@/components/management/TimeBlocksView";
import { ReviewsView } from "@/components/management/ReviewsView";
import { SettingsView } from "@/components/management/SettingsView";

function DesktopWorkspace() {
  const { user, profile, appointments, authLoading, dataLoading, signOut } =
    useBarberSession();
  const [activeTab, setActiveTab] = useState<DesktopTab>("dashboard");
  const [manualModalOpen, setManualModalOpen] = useState(false);

  if (authLoading || (user && dataLoading)) {
    return (
      <div className="flex h-full flex-col items-center justify-center bg-canvas text-ink">
        <img
          src="/brand/na_regua_icon.png"
          alt="Na Régua Pro"
          className="h-14 w-14 rounded-xl border border-line object-cover"
        />
        <span className="mt-3.5 h-[2px] w-7 bg-brand-orange" />
        <p className="mt-3 font-display text-sm font-semibold tracking-tight text-ink-muted">
          Conectando ao Na Régua Pro...
        </p>
      </div>
    );
  }

  if (!user) {
    return <BarberLoginScreen />;
  }

  if (!profile) {
    return (
      <div className="flex h-full items-center justify-center bg-canvas p-8">
        <div className="max-w-md overflow-hidden rounded-xl border border-line bg-surface">
          <div className="h-[3px] w-full bg-brand-orange" />
          <div className="p-8 text-center">
            <img
              src="/brand/na_regua_icon.png"
              alt="Na Régua Pro"
              className="mx-auto h-14 w-14 rounded-xl border border-line object-cover"
            />
            <h1 className="mt-5 font-display text-xl font-bold tracking-[-0.02em] text-ink">
              Finalize o cadastro da barbearia no app
            </h1>
            <p className="mt-2 text-sm leading-relaxed text-ink-muted">
              Olá, {user.name}. Sua conta de barbeiro ainda não completou a
              configuração inicial da barbearia. Conclua o cadastro inicial pelo
              app mobile e o painel desktop abrirá automaticamente.
            </p>
            <button
              type="button"
              onClick={signOut}
              className="mt-6 inline-flex h-10 items-center gap-2 rounded-lg bg-brand-purple px-5 text-xs font-bold text-white transition-colors hover:bg-brand-purple-soft"
            >
              <SignOut size={15} weight="bold" />
              Sair da conta
            </button>
          </div>
        </div>
      </div>
    );
  }

  const pendingCount = appointments.filter(
    (a) => a.status === "pending"
  ).length;

  return (
    <div className="flex h-full overflow-hidden bg-canvas">
      <DesktopSidebar
        activeTab={activeTab}
        onSelectTab={setActiveTab}
        profile={profile}
        pendingCount={pendingCount}
        onSignOut={signOut}
      />

      <main className="flex-1 overflow-y-auto px-8 py-7">
        <div className="mx-auto max-w-6xl">
          {activeTab === "dashboard" && (
            <DashboardView
              profile={profile}
              appointments={appointments}
              onNavigate={setActiveTab}
              onOpenManualModal={() => setManualModalOpen(true)}
            />
          )}
          {activeTab === "agenda" && (
            <AgendaView
              profile={profile}
              appointments={appointments}
              onOpenManualModal={() => setManualModalOpen(true)}
              onGoToTimeBlocks={() => setActiveTab("timeBlocks")}
            />
          )}
          {activeTab === "financial" && (
            <FinancialView profile={profile} appointments={appointments} />
          )}
          {activeTab === "clients" && (
            <ClientsView profile={profile} appointments={appointments} />
          )}
          {activeTab === "services" && <ServicesView profile={profile} />}
          {activeTab === "team" && <TeamView profile={profile} />}
          {activeTab === "timeBlocks" && <TimeBlocksView profile={profile} />}
          {activeTab === "reviews" && <ReviewsView profile={profile} />}
          {activeTab === "settings" && <SettingsView profile={profile} />}
        </div>
      </main>

      <ManualAppointmentModal
        open={manualModalOpen}
        onClose={() => setManualModalOpen(false)}
        profile={profile}
        existingAppointments={appointments}
      />
    </div>
  );
}

function ThemedToaster() {
  const { theme } = useTheme();
  return (
    <Toaster
      theme={theme}
      position="top-right"
      richColors
      closeButton
      toastOptions={{ style: { borderRadius: "10px" } }}
    />
  );
}

export function App() {
  return (
    <ThemeProvider>
      <BarberSessionProvider>
        <DesktopWorkspace />
        <ThemedToaster />
      </BarberSessionProvider>
    </ThemeProvider>
  );
}
