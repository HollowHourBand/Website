/* ==========================================================
   Design preview: lets the band flip between different looks
   for the site (and different versions of the logo), to compare
   them and give feedback.

   - Hidden for normal visitors: they always see the "original" design
     with the normal flat logo.
   - Open the site with ?designs at the end of the address
     (e.g. https://hollowhour.band/?designs) to show the menu.
     The menu then stays on, on that device, until its × is clicked.
   - ?design=nocturne opens straight into one design (and shows the menu);
     add &logo=stone-marble to pick a logo and &glow=gold for a glow around it.
     "Copy link" builds these.

   Each design is one CSS file in css/designs/ that restyles the whole
   page. To add a design: create css/designs/<id>.css and add a line
   to the DESIGNS list below. "original" has no file (it's the normal site).
   logo3d = which colour of the 3D logo matches that design.

   The 3D/stone logo files (Images/logo-3d-*.png, Images/logo-stone-*.png)
   are made by tools/build-stone-logo.ps1.
   ========================================================== */

(function designPreview() {
  const DESIGNS = [
    { id: "original",  name: "Original",    logo3d: "black", note: "Ivory paper, ink-black serif capitals, double rules — the current site." },
    { id: "nocturne",  name: "Nocturne",    logo3d: "ivory", note: "Dark and cinematic: black velvet, ivory type, antique gold, everything centred." },
    { id: "zine",      name: "Xerox Zine",  logo3d: "black", note: "Photocopied punk zine: black and white, chunky type, tilted cut-outs, red ink." },
    { id: "swiss",     name: "Swiss Grid",  logo3d: "black", note: "Modern poster style: clean sans-serif, strict grid, numbered sections, a red circle." },
    { id: "greyskies", name: "Grey Skies",  logo3d: "black", note: "Misty and soft, from the album artwork: fog greys, frosted-glass panels, light serif." },
    { id: "monolith",  name: "Monolith",    logo3d: "white", note: "Heavy and aggressive: pitch black, huge condensed capitals, blood-red slashes." },
    { id: "vinyl",     name: "Vinyl '73",   logo3d: "brown", note: "1970s prog record sleeve: cream, orange and brown, a sun behind the logo, a record sliding out of the cover." },
    { id: "blueprint", name: "Blueprint",   logo3d: "white", note: "Technical drawing: blueprint blue with a white grid, centre lines, dashed boxes and a title block." },
    { id: "terminal",  name: "Terminal",    logo3d: "green", note: "Old green-screen computer: glowing green pixel text, scanlines, a blinking cursor." },
    { id: "occult",    name: "Sigil",       logo3d: "gold",  note: "Occult grimoire: burgundy-black, blackletter headings, a gilded logo inside a turning sigil." },
    { id: "broadsheet",name: "Broadsheet",  logo3d: "black", note: "Old newspaper front page: logo as masthead, bold headlines, text in ruled columns, a red stamp." },
    { id: "riso",      name: "Riso Print",  logo3d: "blue",  note: "Two-colour gig poster: riso blue and fluorescent pink, mis-registered prints, pink duotone covers." },
    { id: "astral",    name: "Astral",      logo3d: "white", note: "Cosmic prog: navy starfield, planet orbits around a glowing logo, thin spaced-out capitals." },
    { id: "carrion",   name: "Carrion Dawn", logo3d: "ivory", note: "First light over the fallen: night bleeding into a blood-red sunrise, crows circling, bone-white type." },
    { id: "dirtysecret", name: "Dirty Secret", logo3d: "black", note: "A joke: one face, EVERYWHERE. Rainbows, spinning, raining faces. You have been warned." },
  ];

  // Logo versions. "flat" = the normal logo, as each design styles it.
  // "3d" = the 3D chiselled logo in the colour that matches the current design.
  const LOGOS = [
    { id: "flat",            name: "Flat (normal logo)",      group: "" },
    { id: "3d",              name: "3D in the design's colour", group: "" },
    { id: "3d-black",        name: "3D black",                group: "3D colours" },
    { id: "3d-ivory",        name: "3D ivory",                group: "3D colours" },
    { id: "3d-white",        name: "3D white",                group: "3D colours" },
    { id: "3d-brown",        name: "3D brown",                group: "3D colours" },
    { id: "3d-green",        name: "3D green",                group: "3D colours" },
    { id: "3d-gold",         name: "3D gold",                 group: "3D colours" },
    { id: "3d-blue",         name: "3D blue",                 group: "3D colours" },
    { id: "stone-granite",   name: "Granite",                 group: "Stone" },
    { id: "stone-marble",    name: "White marble",            group: "Stone" },
    { id: "stone-obsidian",  name: "Black polished stone",    group: "Stone" },
    { id: "stone-sandstone", name: "Weathered sandstone",     group: "Stone" },
    { id: "stone-slate",     name: "Carved slate tablet",     group: "Stone" },
    { id: "stone-gilded",    name: "Gilded limestone tablet", group: "Stone" },
  ];

  // Glow around the logo. "auto" = whatever the design does (Nocturne, Terminal,
  // Sigil and Astral glow; the others don't). rgb = glow colour.
  const GLOWS = [
    { id: "auto",        name: "Like the design", group: "" },
    { id: "none",        name: "No glow",         group: "" },
    { id: "white",       name: "White",       rgb: "255, 255, 255", group: "Colours" },
    { id: "gold",        name: "Gold",        rgb: "235, 180, 80",  group: "Colours" },
    { id: "red",         name: "Ember red",   rgb: "235, 45, 30",   group: "Colours" },
    { id: "green",       name: "Green",       rgb: "80, 255, 140",  group: "Colours" },
    { id: "blue",        name: "Ice blue",    rgb: "140, 185, 255", group: "Colours" },
    { id: "violet",      name: "Violet",      rgb: "190, 130, 255", group: "Colours" },
    { id: "gold-pulse",  name: "Gold, pulsing",      rgb: "235, 180, 80",  pulse: true, group: "Slowly pulsing" },
    { id: "red-pulse",   name: "Ember red, pulsing", rgb: "235, 45, 30",   pulse: true, group: "Slowly pulsing" },
    { id: "blue-pulse",  name: "Ice blue, pulsing",  rgb: "140, 185, 255", pulse: true, group: "Slowly pulsing" },
    { id: "white-pulse", name: "White, pulsing",     rgb: "255, 255, 255", pulse: true, group: "Slowly pulsing" },
  ];

  const KEY_ON = "hh-design-preview";
  const KEY_DESIGN = "hh-design";
  const KEY_LOGO = "hh-logo";
  const KEY_GLOW = "hh-glow";
  const store = {
    get(k) { try { return localStorage.getItem(k); } catch (e) { return null; } },
    set(k, v) { try { v == null ? localStorage.removeItem(k) : localStorage.setItem(k, v); } catch (e) { /* private mode */ } },
  };

  const params = new URLSearchParams(location.search);
  if (params.has("designs") || params.has("design") || params.has("logo") || params.has("glow")) store.set(KEY_ON, "on");
  if (store.get(KEY_ON) !== "on") return;           // normal visitors: nothing changes

  const knownDesign = id => DESIGNS.some(d => d.id === id);
  const knownLogo = id => LOGOS.some(l => l.id === id);
  const knownGlow = id => GLOWS.some(g => g.id === id);
  let glow = params.get("glow");
  if (!knownGlow(glow)) glow = store.get(KEY_GLOW);
  if (!knownGlow(glow)) glow = "auto";
  let current = params.get("design");
  if (!knownDesign(current)) current = store.get(KEY_DESIGN);
  if (!knownDesign(current)) current = "original";
  let logo = params.get("logo");
  if (!knownLogo(logo)) logo = store.get(KEY_LOGO);
  if (!knownLogo(logo)) logo = "flat";

  const root = document.documentElement;
  root.classList.add("design-bar-on");

  // Menu styles
  const barCss = document.createElement("link");
  barCss.rel = "stylesheet";
  barCss.href = "css/design-switcher.css";
  document.head.appendChild(barCss);

  // Keep the address bar in step, so it can be copied and shared
  function shareUrl() {
    const url = new URL(location.href);
    url.searchParams.delete("designs");
    url.searchParams.set("design", current);
    if (logo === "flat") url.searchParams.delete("logo"); else url.searchParams.set("logo", logo);
    if (glow === "auto") url.searchParams.delete("glow"); else url.searchParams.set("glow", glow);
    return url;
  }

  // Glow: colour as a CSS variable, styles in css/design-switcher.css
  function applyGlow() {
    const g = GLOWS.find(x => x.id === glow);
    root.dataset.glow = glow;
    root.classList.toggle("glow-custom", !!g.rgb && !g.pulse);
    root.classList.toggle("glow-pulse", !!g.pulse);
    if (g.rgb) root.style.setProperty("--logo-glow-rgb", g.rgb);
    else root.style.removeProperty("--logo-glow-rgb");
  }
  function setGlow(id) {
    glow = id;
    store.set(KEY_GLOW, id);
    history.replaceState(null, "", shareUrl());
    applyGlow();
    updateBar();
  }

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

    history.replaceState(null, "", shareUrl());
    applyLogo();
    updateBar();
  }

  // Swap the logo image in the opening screen
  function logoFile() {
    if (logo === "flat") return null;
    if (logo === "3d") return `Images/logo-3d-${DESIGNS.find(d => d.id === current).logo3d}.png`;
    return `Images/logo-${logo}.png`;
  }
  function applyLogo() {
    root.dataset.logo = logo;
    root.classList.toggle("logo-swapped", logo !== "flat");
    const img = document.querySelector(".hero-logo img");
    if (!img) return;                                // page not built yet; called again later
    if (!img.dataset.flatSrc) img.dataset.flatSrc = img.getAttribute("src");
    img.src = logoFile() || img.dataset.flatSrc;
  }
  function setLogo(id) {
    logo = id;
    store.set(KEY_LOGO, id);
    history.replaceState(null, "", shareUrl());
    applyLogo();
    updateBar();
  }

  // ---------- The menu bar ----------
  let bar;
  function options(list) {
    let html = "", group = null;
    for (const l of list) {
      if (l.group !== group) {
        if (group) html += "</optgroup>";
        if (l.group) html += `<optgroup label="${l.group}">`;
        group = l.group;
      }
      html += `<option value="${l.id}">${l.name}</option>`;
    }
    return html + (group ? "</optgroup>" : "");
  }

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
      <label class="db-logo-wrap">
        <span class="db-logo-label">Logo</span>
        <select class="db-logo">${options(LOGOS)}</select>
      </label>
      <label class="db-glow-wrap">
        <span class="db-logo-label">Glow</span>
        <select class="db-glow">${options(GLOWS)}</select>
      </label>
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
    bar.querySelector(".db-logo").addEventListener("change", e => setLogo(e.target.value));
    bar.querySelector(".db-glow").addEventListener("change", e => setGlow(e.target.value));

    bar.querySelector(".db-copy").addEventListener("click", async e => {
      const btn = e.currentTarget;
      const url = shareUrl();
      const link = `${location.origin}${location.pathname}${url.search}`;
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
      store.set(KEY_LOGO, null);
      store.set(KEY_GLOW, null);
      location.href = location.pathname;            // back to the normal site
    });

    applyLogo();                                     // the page is built by now
    updateBar();
  }

  function updateBar() {
    if (!bar) return;
    const d = DESIGNS.find(x => x.id === current);
    bar.querySelector(".db-select").value = current;
    bar.querySelector(".db-logo").value = logo;
    bar.querySelector(".db-glow").value = glow;
    bar.querySelector(".db-note").textContent = d.note;
  }

  // Lets tools/logo-lab.html drive the preview inside its frames
  window.hhDesignPreview = { setDesign: apply, setLogo, setGlow, designs: DESIGNS, logos: LOGOS, glows: GLOWS };

  applyGlow();
  apply(current);
  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", buildBar);
  } else {
    buildBar();
  }
})();
