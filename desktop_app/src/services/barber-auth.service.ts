import {
  sendPasswordResetEmail,
  signInWithEmailAndPassword,
  signOut,
  type User,
} from "firebase/auth";
import { doc, getDoc } from "firebase/firestore";
import { getFirebaseAuth, getFirebaseDb } from "@/lib/firebase";
import type { BarberUser } from "@/types/barber";

export class NotABarberAccountError extends Error {
  constructor() {
    super(
      "Esta conta é de Cliente. O Na Régua Pro Desktop é exclusivo para barbeiros e donos de barbearia."
    );
    this.name = "NotABarberAccountError";
  }
}

export async function verifyBarberUser(fbUser: User): Promise<BarberUser> {
  const db = getFirebaseDb();
  const snap = await getDoc(doc(db, "users", fbUser.uid));
  const data = snap.exists() ? snap.data() : null;

  if (!data || data.role !== "barber") {
    await signOut(getFirebaseAuth());
    throw new NotABarberAccountError();
  }

  return {
    uid: fbUser.uid,
    name:
      typeof data.name === "string" && data.name.trim()
        ? data.name.trim()
        : fbUser.displayName ?? "Barbeiro",
    email: typeof data.email === "string" ? data.email : fbUser.email ?? "",
    photoUrl:
      typeof data.photoUrl === "string"
        ? data.photoUrl
        : fbUser.photoURL ?? undefined,
    role: "barber",
  };
}

export async function signInBarberWithEmail(
  email: string,
  password: string
): Promise<BarberUser> {
  const auth = getFirebaseAuth();
  const cred = await signInWithEmailAndPassword(auth, email.trim(), password);
  return verifyBarberUser(cred.user);
}

export async function sendBarberPasswordReset(email: string): Promise<void> {
  const auth = getFirebaseAuth();
  await sendPasswordResetEmail(auth, email.trim());
}

export async function signOutBarber(): Promise<void> {
  await signOut(getFirebaseAuth());
}

export function mapAuthError(err: unknown): string {
  if (err instanceof NotABarberAccountError) return err.message;
  const code =
    typeof err === "object" && err !== null && "code" in err
      ? String((err as { code?: unknown }).code)
      : "";
  switch (code) {
    case "auth/invalid-credential":
    case "auth/wrong-password":
    case "auth/user-not-found":
      return "E-mail ou senha incorretos.";
    case "auth/invalid-email":
      return "Informe um e-mail válido.";
    case "auth/too-many-requests":
      return "Muitas tentativas. Aguarde alguns instantes e tente novamente.";
    default:
      return err instanceof Error
        ? err.message
        : "Não foi possível entrar agora.";
  }
}
