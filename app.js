// Shared front-end utilities and placeholder Bolt client wiring

const AppState = {
  artisans: [],
  crafts: [],
  walks: [],
};

// Simple stats hydration on landing page
(function hydrateStats() {
  const yearEl = document.getElementById("year");
  if (yearEl) {
    yearEl.textContent = new Date().getFullYear().toString();
  }

  const a = document.getElementById("stat-artisans");
  const c = document.getElementById("stat-crafts");
  const w = document.getElementById("stat-walks");
  if (a && c && w) {
    // Placeholder values; in production, fetch from Bolt via REST or JS client
    a.textContent = "24";
    c.textContent = "11";
    w.textContent = "7";
  }
})();

// Tiny utility: parse query string
export function getQueryParam(key) {
  const params = new URLSearchParams(window.location.search);
  return params.get(key);
}

// Simple mock data for front-end prototyping. Replace with Bolt queries.
export function loadMockData() {
  if (AppState.artisans.length) return AppState;

  AppState.crafts = [
    {
      id: "craft-weaving",
      name: "Handloom weaving",
      slug: "handloom-weaving",
      category: "Textile",
      summary: "Intricate handloom patterns created on traditional wooden looms.",
      techniques:
        "Warping, weft insertion, shuttle throw, pattern drafting, jacquard card reading.",
      materials:
        "Locally spun cotton and silk yarns, natural dyes, wooden looms, reed and shuttle.",
      history:
        "This weaving tradition dates back several centuries and is closely linked to river trade routes and local guilds.",
    },
    {
      id: "craft-copper",
      name: "Copper chasing",
      slug: "copper-chasing",
      category: "Metal",
      summary: "Hammered motifs on copper plates using chisels and wooden mallets.",
      techniques:
        "Annealing, repoussé, chasing, patination. Motifs are drawn in charcoal before work.",
      materials: "Copper sheets, chasing chisels, pitch bowl, charcoal.",
      history:
        "Worked for temple vessels and domestic utensils, this craft carries layered religious and everyday symbolism.",
    },
  ];

  AppState.artisans = [
    {
      id: "artisan-1",
      slug: "amma-weaves",
      full_name: "Amma Weaves Collective",
      craft_primary_id: "craft-weaving",
      crafts: ["Handloom weaving"],
      city: "Old Town",
      region: "Riverside Quarter",
      country: "Heritage City",
      rating: 4.8,
      profile_image_url:
        "https://images.pexels.com/photos/2791918/pexels-photo-2791918.jpeg",
      support: ["visit", "buy"],
    },
    {
      id: "artisan-2",
      slug: "copper-lane",
      full_name: "Copper Lane Studio",
      craft_primary_id: "craft-copper",
      crafts: ["Copper chasing"],
      city: "Market Hill",
      region: "Craft District",
      country: "Heritage City",
      rating: 4.6,
      profile_image_url:
        "https://images.pexels.com/photos/210183/pexels-photo-210183.jpeg",
      support: ["visit", "donate"],
    },
  ];

  AppState.walks = [
    {
      id: "walk-1",
      slug: "old-town-craft-trail",
      title: "Old Town Craft Trail",
      summary: "A riverside loop weaving through looms, dye yards, and copper lanes.",
      city: "Heritage City",
      distance_km: 2.4,
      duration_min: 60,
      stops: 12,
      hero_image_url:
        "https://images.pexels.com/photos/2791918/pexels-photo-2791918.jpeg",
    },
  ];

  return AppState;
}


