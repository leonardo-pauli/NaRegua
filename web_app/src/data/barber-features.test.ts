import { describe, expect, it } from "vitest";
import { BARBER_FEATURES, CLIENT_HIGHLIGHTS } from "@/data/barber-features";

describe("Landing page content integrity", () => {
  it("provides unique anchor slugs and complete details for every barber feature", () => {
    expect(BARBER_FEATURES.length).toBeGreaterThanOrEqual(6);

    const slugs = new Set<string>();
    for (const feature of BARBER_FEATURES) {
      expect(feature.slug.trim().length).toBeGreaterThan(0);
      expect(slugs.has(feature.slug)).toBe(false);
      slugs.add(feature.slug);

      expect(feature.shortTitle.trim().length).toBeGreaterThan(0);
      expect(feature.previewLine.trim().length).toBeGreaterThan(0);
      expect(feature.highlights.length).toBeGreaterThanOrEqual(3);
      expect(feature.practicalExample.trim().length).toBeGreaterThan(10);
    }
  });

  it("provides 4 client highlights for the home landing page", () => {
    expect(CLIENT_HIGHLIGHTS).toHaveLength(4);
  });
});
