/* ==========================================================
   Design preview: lets the band flip between different looks
   for the site, to compare them and give feedback.

   - Hidden for normal visitors: they always see the "original" design.
   - Open the site with ?designs at the end of the address
     (e.g. https://hollowhour.band/?designs) to show the menu.
     The menu then stays on, on that device, until its × is clicked.
   - ?design=nocturne opens straight into one design (and shows the menu),
     so you can send a link to a specific look.

   Each design is one CSS file in css/designs/ that restyles the whole
   page. To add a design: create css/designs/<id>.css and add a line
   to the DESIGNS list below. "original" has no file (it's the normal site).
   ========================================================== */

(function designPreview() {
  const DESIGNS = [
    { id: "original",  name: "Original",    note: "Ivory paper, ink-black serif capitals, double rules — the current site." },
    { id: "nocturne",  name: "Nocturne",    note: "Dark and cinematic: black velvet, ivory type, antique gold, everything centred." },
    { id: "zine",      name: "Xerox Zine",  note: "Photocopied punk zine: black and white, chunky type, tilted cut-outs, red ink." },
    { id: "swiss",     name: "Swiss Grid",  note: "Modern poster style: clean sans-serif, strict grid, numbered sections, a red circle." },
    { id: "greyskies", name: "Grey Skies",  note: "Misty and soft, from the album artwork: fog greys, frosted-glass panels, light serif." },
    { id: "monolith",  name: "Monolith",    note: "Heavy and aggressive: pitch black, huge condensed capitals, blood-red slashes." },
  ];

  const KEY_ON = "hh-design-preview";
  const KEY_DESIGN = "hh-design";
  const store = {
    get(k) { try { return localStorage.getItem(k); } catch (e) { return null; } },
    set(k, v) { try { v == null ? localStorage.removeItem(k) : localStorage.setItem(k, v); } catch (e) { /* private mode */ } },
  };

  const params = new URLSearchParams(location.search);
  if (params.has("designs") || params.has("design")) store.set(KEY_ON, "on");
  if (store.get(KEY_ON) !== "on") return;           // normal visitors: nothing changes

  const known = id => DESIGNS.some(d => d.id === id);
  let current = params.get("design");
  if (!known(current)) current = store.get(KEY_DESIGN);
  if (!known(current)) current = "original";

  const root = document.documentElement;
  root.classList.add("design-bar-on");

  // Menu styles
  const barCss = document.createElement("link");
  barCss.rel = "stylesheet";
  barCss.href = "css/design-switcher.css";
  document.head.appendChild(barCss);

  // Swap the design stylesheet (new one first, old one removed once loaded, to avoid a flash)
  let designLink = null;
  function apply(id) {
    current = id;
    root.dataset.design = id;
    store.set(KEY_DESIGN, id);

    const old = designLink;
    if (id === "original") {
      designLink = null;
      if (old) old.remove();
    } else {
      const link = document.createElement("link");
      link.rel = "stylesheet";
      link.href = `css/designs/${id}.css`;
      link.onload = link.onerror = () => { if (old) old.remove(); };
      document.head.appendChild(link);
      designLink = link;
    }

    // Keep the address bar in step, so it can be copied and shared
    const url = new URL(location.href);
    url.searchParams.delete("designs");
    url.searchParams.set("design", id);
    history.replaceState(null, "", url);

    updateBar();
  }

  // ---------- The menu bar ----------
  let bar;
  function buildBar() {
    bar = document.createElement("div");
    bar.className = "design-bar";
    bar.setAttribute("role", "region");
    bar.setAttribute("aria-label", "Design preview");
    bar.innerHTML = `
      <span class="db-label">Design preview</span>
      <button type="button" class="db-btn db-prev" aria-label="Previous design">&lsaquo;</button>
      <label class="db-select-wrap">
        <span class="sr-only">Choose a design</span>
        <select class="db-select">
          ${DESIGNS.map((d, i) => `<option value="${d.id}">${i + 1}. ${d.name}</option>`).join("")}
        </select>
      </label>
      <button type="button" class="db-btn db-next" aria-label="Next design">&rsaquo;</button>
      <span class="db-note"></span>
      <button type="button" class="db-btn db-copy">Copy link</button>
      <button type="button" class="db-btn db-close" aria-label="Hide the design menu" title="Hide the design menu">&times;</button>`;
    document.body.prepend(bar);

    const step = dir => {
      const i = DESIGNS.findIndex(d => d.id === current);
      apply(DESIGNS[(i + dir + DESIGNS.length) % DESIGNS.length].id);
    };
    bar.querySelector(".db-prev").addEventListener("click", () => step(-1));
    bar.querySelector(".db-next").addEventListener("click", () => step(1));
    bar.querySelector(".db-select").addEventListener("change", e => apply(e.target.value));

    bar.querySelector(".db-copy").addEventListener("click", async e => {
      const btn = e.currentTarget;
      const link = `${location.origin}${location.pathname}?design=${current}`;
      try {
        await navigator.clipboard.writeText(link);
        btn.textContent = "Link copied";
      } catch (err) {
        window.prompt("Copy this link:", link);
      }
      setTimeout(() => { btn.textContent = "Copy link"; }, 1800);
    });

    bar.querySelector(".db-close").addEventListener("click", () => {
      store.set(KEY_ON, null);
      store.set(KEY_DESIGN, null);
      location.href = location.pathname;            // back to the normal site
    });

    updateBar();
  }

  function updateBar() {
    if (!bar) return;
    const d = DESIGNS.find(x => x.id === current);
    bar.querySelector(".db-select").value = current;
    bar.querySelector(".db-note").textContent = d.note;
  }

  apply(current);
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", buildBar);
  } else {
    buildBar();
  }
})();
