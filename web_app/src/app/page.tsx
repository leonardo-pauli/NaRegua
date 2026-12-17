import { HomeHero } from "@/components/landing/HomeHero";
import { ClientHighlightsSection } from "@/components/landing/ClientHighlightsSection";
import { BarberPreviewSection } from "@/components/landing/BarberPreviewSection";
import { DownloadBannerSection } from "@/components/landing/DownloadBannerSection";

export default function HomePage() {
  return (
    <>
      <HomeHero />
      <ClientHighlightsSection />
      <BarberPreviewSection />
      <DownloadBannerSection />
    </>
  );
}
