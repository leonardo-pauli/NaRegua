import { useState } from "react";
import { Scissors, SignOut } from "@phosphor-icons/react";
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
        <span className="flex h-14 w-14 animate-pulse items-center justify-center rounded-2xl bg-brand-purple text-white shadow-lg">
          <Scissors size={28} weight="bold" className="text-brand-orange" />
        </span>
        <p className="mt-4 font-display text-sm font-semibold text-ink-muted">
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
        <div className="max-w-md rounded-2xl border border-line bg-surface p-8 text-center shadow-lg">
          <span className="mx-auto flex h-14 w-14 items-center justify-center rounded-2xl bg-brand-orange/15 text-brand-orange">
            <Scissors size={28} weight="duotone" />
          </span>
          <h1 className="mt-4 font-display text-xl font-bold text-ink">
            Finalize o cadastro da barbearia no app
          </h1>
          <p className="mt-2 text-sm text-ink-muted">
            Olá, {user.name}. Sua conta de barbeiro ainda não completou a
            configuração inicial da barbearia. Conclua o cadastro inicial pelo
            app mobile e o painel desktop abrirá automaticamente.
          </p>
          <button
            type="button"
            onClick={signOut}
            className="mt-6 inline-flex h-10 items-center gap-2 rounded-xl bg-brand-purple px-5 text-xs font-bold text-white"
          >
            <SignOut size={16} weight="bold" />
            Sair da conta
          </button>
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
      toastOptions={{ style: { borderRadius: "14px" } }}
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
