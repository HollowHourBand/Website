/* Hero: the full-screen opening with the logo */

Sections.register("hero", {
  render(content) {
    const band = content.band;

    // The logo image, or the band name as text if no logo is set
    const title = band.logo
      ? `<h1 class="hero-logo"><img src="${esc(band.logo)}" alt="${esc(band.name)}"></h1>`
      : `<h1 class="hero-title">${esc(band.name)}</h1>`;

    return `
      <section class="hero" id="hero">
        <div class="hero-frame" aria-hidden="true"></div>

        <div class="hero-content">
          ${content.hero.eyebrow ? `<p class="eyebrow">${esc(content.hero.eyebrow)}</p>` : ""}
          ${title}
          <p class="hero-sub">${esc(band.tagline)}</p>
          <div class="hero-actions">
            <a class="btn btn-primary" href="#music">${esc(content.hero.primaryButton)}</a>
            <a class="btn btn-ghost" href="#tour">${esc(content.hero.secondaryButton)}</a>
          </div>
        </div>

        <a class="scroll-cue" href="#music" aria-label="Scroll down"><span></span></a>
      </section>`;
  },
});
