import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useMemo,
  useRef,
  useState,
  type ReactNode,
} from "react";
import { onAuthStateChanged } from "firebase/auth";
import { toast } from "sonner";
import { sendDesktopNotification } from "@/lib/electron-bridge";
import { getFirebaseAuth, hasFirebaseConfig } from "@/lib/firebase";
import {
  NotABarberAccountError,
  signInBarberWithEmail,
  signOutBarber,
  verifyBarberUser,
} from "@/services/barber-auth.service";
import {
  watchBarberAppointments,
  watchMyBarberProfile,
} from "@/services/barber-data.service";
import type { Appointment, BarberProfile, BarberUser } from "@/types/barber";

interface BarberSessionContextValue {
  user: BarberUser | null;
  profile: BarberProfile | null;
  appointments: Appointment[];
  authLoading: boolean;
  dataLoading: boolean;
  roleError: string | null;
  signIn: (email: string, password: string) => Promise<void>;
  signOut: () => Promise<void>;
  clearRoleError: () => void;
}

const BarberSessionContext = createContext<BarberSessionContextValue | null>(
  null
);

export function BarberSessionProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<BarberUser | null>(null);
  const [profile, setProfile] = useState<BarberProfile | null>(null);
  const [appointments, setAppointments] = useState<Appointment[]>([]);
  const [authLoading, setAuthLoading] = useState(true);
  const [dataLoading, setDataLoading] = useState(false);
  const [roleError, setRoleError] = useState<string | null>(null);

  const knownAppointmentIdsRef = useRef<Set<string> | null>(null);

  useEffect(() => {
    if (!hasFirebaseConfig()) {
      setAuthLoading(false);
      return;
    }

    const auth = getFirebaseAuth();
    const unsub = onAuthStateChanged(auth, async (fbUser) => {
      if (!fbUser) {
        setUser(null);
        setProfile(null);
        setAppointments([]);
        knownAppointmentIdsRef.current = null;
        setAuthLoading(false);
        return;
      }

      try {
        const verified = await verifyBarberUser(fbUser);
        setRoleError(null);
        setUser(verified);
      } catch (err) {
        setUser(null);
        if (err instanceof NotABarberAccountError) {
          setRoleError(err.message);
        }
      } finally {
        setAuthLoading(false);
      }
    });

    return () => unsub();
  }, []);

  useEffect(() => {
    if (!user) {
      setProfile(null);
      setAppointments([]);
      setDataLoading(false);
      knownAppointmentIdsRef.current = null;
      return;
    }

    setDataLoading(true);
    let profileReady = false;
    let apptsReady = false;

    const checkReady = () => {
      if (profileReady && apptsReady) setDataLoading(false);
    };

    const unsubProfile = watchMyBarberProfile(
      user.uid,
      (p) => {
        setProfile(p);
        profileReady = true;
        checkReady();
      },
      () => {
        profileReady = true;
        checkReady();
      }
    );

    const unsubAppts = watchBarberAppointments(
      user.uid,
      (liveList) => {
        // Fire native Windows notification when a new live booking arrives
        if (knownAppointmentIdsRef.current !== null) {
          for (const appt of liveList) {
            if (
              !knownAppointmentIdsRef.current.has(appt.id) &&
              (appt.status === "pending" || appt.status === "confirmed") &&
              !appt.clientId.startsWith("manual_")
            ) {
              const title =
                appt.status === "pending"
                  ? "Novo pedido de agendamento!"
                  : "Novo agendamento confirmado!";
              const body = `${appt.clientName} · ${appt.servicesSummary} (${appt.scheduledTime})`;
              sendDesktopNotification(title, body);
              toast.info(title, { description: body });
            }
          }
        }
        knownAppointmentIdsRef.current = new Set(liveList.map((a) => a.id));
        setAppointments(liveList);
        apptsReady = true;
        checkReady();
      },
      () => {
        apptsReady = true;
        checkReady();
      }
    );

    return () => {
      unsubProfile();
      unsubAppts();
    };
  }, [user]);

  const signIn = useCallback(async (email: string, password: string) => {
    setRoleError(null);
    const verified = await signInBarberWithEmail(email, password);
    setUser(verified);
  }, []);

  const signOut = useCallback(async () => {
    await signOutBarber();
    setUser(null);
    setProfile(null);
    setAppointments([]);
    knownAppointmentIdsRef.current = null;
  }, []);

  const clearRoleError = useCallback(() => setRoleError(null), []);

  const value = useMemo<BarberSessionContextValue>(
    () => ({
      user,
      profile,
      appointments,
      authLoading,
      dataLoading,
      roleError,
      signIn,
      signOut,
      clearRoleError,
    }),
    [
      user,
      profile,
      appointments,
      authLoading,
      dataLoading,
      roleError,
      signIn,
      signOut,
      clearRoleError,
    ]
  );

  return (
    <BarberSessionContext.Provider value={value}>
      {children}
    </BarberSessionContext.Provider>
  );
}

export function useBarberSession(): BarberSessionContextValue {
  const ctx = useContext(BarberSessionContext);
  if (!ctx) {
    throw new Error(
      "useBarberSession deve ser usado dentro de BarberSessionProvider"
    );
  }
  return ctx;
}
