/* Header: logo + menu (fixed to the top of the page) */

Sections.register("header", {
  render(content) {
    const links = content.nav
      .map(item => `<a href="#${esc(item.target)}">${esc(item.label)}</a>`)
      .join("");

    return `
      <header class="site-header" id="top">
        <a class="logo" href="#top" aria-label="${esc(content.band.name)} — home">
          <svg class="logo-mark" viewBox="0 0 40 40" aria-hidden="true">
            <circle cx="20" cy="20" r="17" fill="none" stroke="currentColor" stroke-width="2"/>
            <line x1="20" y1="20" x2="20" y2="8" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
            <line x1="20" y1="20" x2="28" y2="20" stroke="currentColor" stroke-width="2" stroke-linecap="round"/>
          </svg>
          <span>${esc(content.band.name)}</span>
        </a>

        <button class="nav-toggle" aria-expanded="false" aria-controls="site-nav">
          <span class="sr-only">Menu</span>
          <span class="bar"></span><span class="bar"></span>
        </button>

        <nav class="site-nav" id="site-nav">${links}</nav>
      </header>`;
  },

  init(header) {
    const toggle = header.querySelector(".nav-toggle");
    const nav = header.querySelector(".site-nav");

    // Solid background once the page is scrolled
    const onScroll = () => header.classList.toggle("scrolled", window.scrollY > 40);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });

    // Mobile menu
    const setOpen = open => {
      toggle.setAttribute("aria-expanded", String(open));
      nav.classList.toggle("open", open);
      if (open) header.classList.add("scrolled"); else onScroll();
    };
    toggle.addEventListener("click", () => setOpen(toggle.getAttribute("aria-expanded") !== "true"));
    nav.addEventListener("click", e => { if (e.target.closest("a")) setOpen(false); });
    document.addEventListener("keydown", e => { if (e.key === "Escape") setOpen(false); });
  },
});
