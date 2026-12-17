import type { Metadata } from "next";
import { Outfit, Plus_Jakarta_Sans } from "next/font/google";
import "./globals.css";
import { Providers } from "@/components/layout/Providers";
import { Navbar } from "@/components/layout/Navbar";
import { Footer } from "@/components/layout/Footer";

const outfit = Outfit({
  subsets: ["latin"],
  variable: "--font-outfit",
  display: "swap",
});

const jakarta = Plus_Jakarta_Sans({
  subsets: ["latin"],
  variable: "--font-jakarta",
  display: "swap",
});

export const metadata: Metadata = {
  title: {
    default: "Na Régua | Agendamento Online para Barbearias",
    template: "%s | Na Régua",
  },
  description:
    "Encontre barbearias perto de você, compare serviços e agende seu corte online sem fila com pagamento direto no local.",
  openGraph: {
    title: "Na Régua | Agendamento Online para Barbearias",
    description:
      "Encontre barbearias perto de você e agende seu horário online em segundos.",
    type: "website",
    locale: "pt_BR",
  },
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html
      lang="pt-BR"
      suppressHydrationWarning
      className={`${outfit.variable} ${jakarta.variable}`}
    >
      <body className="flex min-h-[100dvh] flex-col bg-canvas text-ink antialiased">
        <Providers>
          <Navbar />
          <main className="flex-1">{children}</main>
          <Footer />
        </Providers>
      </body>
    </html>
  );
}
