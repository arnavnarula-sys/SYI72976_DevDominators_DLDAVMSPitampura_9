import { loadMockData } from "./app.js";

(function initDirectory() {
  const grid = document.getElementById("directory-grid");
  if (!grid) return;

  const { artisans } = loadMockData();
  const craftSelect = document.getElementById("filter-craft");
  const locationSelect = document.getElementById("filter-location");
  const searchInput = document.getElementById("filter-search");
  const ratingSelect = document.getElementById("filter-rating");

  // Populate filters
  const craftSet = new Set();
  const locationSet = new Set();
  artisans.forEach((a) => {
    (a.crafts || []).forEach((c) => craftSet.add(c));
    if (a.city) locationSet.add(a.city);
  });
  craftSet.forEach((c) => {
    const opt = document.createElement("option");
    opt.value = c;
    opt.textContent = c;
    craftSelect?.appendChild(opt);
  });
  locationSet.forEach((l) => {
    const opt = document.createElement("option");
    opt.value = l;
    opt.textContent = l;
    locationSelect?.appendChild(opt);
  });

  function render(list) {
    grid.innerHTML = "";
    list.forEach((a) => {
      const card = document.createElement("article");
      card.className = "card-artisan";
      card.onclick = () => {
        window.location.href = `artisan.html?slug=${encodeURIComponent(a.slug)}`;
      };

      const avatar = document.createElement("div");
      avatar.className = "card-artisan-avatar";
      avatar.style.backgroundImage = `url(${a.profile_image_url})`;

      const body = document.createElement("div");
      body.className = "card-artisan-body";
      body.innerHTML = `
        <h3>${a.full_name}</h3>
        <div class="craft">${(a.crafts || []).join(", ")}</div>
        <div class="meta">
          <span>${[a.city, a.region].filter(Boolean).join(", ")}</span>
          <span class="badge-rating"><span>★</span><span>${a.rating.toFixed(
            1
          )}</span></span>
          ${
            (a.support || []).length
              ? `<span class="support-chip">Support: ${a.support.join(" · ")}</span>`
              : ""
          }
        </div>
      `;

      card.appendChild(avatar);
      card.appendChild(body);
      grid.appendChild(card);
    });
  }

  function applyFilters() {
    const term = (searchInput?.value || "").toLowerCase();
    const craft = craftSelect?.value || "";
    const loc = locationSelect?.value || "";
    const rating = parseFloat(ratingSelect?.value || "0");

    const filtered = artisans.filter((a) => {
      if (rating && a.rating < rating) return false;
      if (craft && !(a.crafts || []).includes(craft)) return false;
      if (loc && a.city !== loc) return false;

      if (term) {
        const haystack = [
          a.full_name,
          (a.crafts || []).join(" "),
          a.city,
          a.region,
          a.country,
        ]
          .filter(Boolean)
          .join(" ")
          .toLowerCase();
        if (!haystack.includes(term)) return false;
      }
      return true;
    });

    render(filtered);
  }

  searchInput?.addEventListener("input", applyFilters);
  craftSelect?.addEventListener("change", applyFilters);
  locationSelect?.addEventListener("change", applyFilters);
  ratingSelect?.addEventListener("change", applyFilters);

  render(artisans);
})();


