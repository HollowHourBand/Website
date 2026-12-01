/* Hero: the full-screen opening with the band name and clock */

Sections.register("hero", {
  render(content) {
    // Last word of the band name is shown in amber italics on its own line
    const words = content.band.name.split(" ");
    const last = words.pop();
    const title = words.length
      ? `${esc(words.join(" "))}<br><em>${esc(last)}</em>`
      : `<em>${esc(last)}</em>`;

    return `
      <section class="hero" id="hero">
        <div class="hero-clock" aria-hidden="true">
          <svg viewBox="0 0 400 400">
            <circle cx="200" cy="200" r="190" class="ring"/>
            <circle cx="200" cy="200" r="150" class="ring ring-inner"/>
            <g class="ticks"></g>
            <line x1="200" y1="200" x2="200" y2="70" class="hand hand-min"/>
            <line x1="200" y1="200" x2="290" y2="200" class="hand hand-hour"/>
          </svg>
        </div>

        <div class="hero-content">
          <p class="eyebrow">${esc(content.hero.eyebrow)}</p>
          <h1 class="hero-title">${title}</h1>
          <p class="hero-sub">${esc(content.band.tagline)}</p>
          <div class="hero-actions">
            <a class="btn btn-primary" href="#music">${esc(content.hero.primaryButton)}</a>
            <a class="btn btn-ghost" href="#tour">${esc(content.hero.secondaryButton)}</a>
          </div>
        </div>

        <a class="scroll-cue" href="#music" aria-label="Scroll down"><span></span></a>
      </section>`;
  },

  init(hero) {
    // Draw the 60 tick marks around the clock face
    const g = hero.querySelector(".ticks");
    const ns = "http://www.w3.org/2000/svg";
    for (let i = 0; i < 60; i++) {
      const major = i % 5 === 0;
      const a = (i / 60) * Math.PI * 2;
      const r1 = major ? 172 : 180;
      const r2 = 188;
      const line = document.createElementNS(ns, "line");
      line.setAttribute("x1", 200 + Math.sin(a) * r1);
      line.setAttribute("y1", 200 - Math.cos(a) * r1);
      line.setAttribute("x2", 200 + Math.sin(a) * r2);
      line.setAttribute("y2", 200 - Math.cos(a) * r2);
      if (major) line.style.strokeWidth = "1.5";
      g.appendChild(line);
    }
  },
});
