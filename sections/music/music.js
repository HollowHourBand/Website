/* Music: featured release + grid of older releases */

Sections.register("music", {
  render(content) {
    const music = content.music;
    const f = music.featured;

    const links = f.links
      .map(l => `<a href="${esc(l.url || "#")}" class="chip" target="_blank" rel="noopener">${esc(l.label)}</a>`)
      .join("");

    const releases = music.releases.map((r, i) => {
      const inner = `
        ${cover(r.cover, r.title, i + 1)}
        <h3>${esc(r.title)}</h3>
        <p>${esc(r.info)}</p>`;
      return r.url
        ? `<a class="release reveal" href="${esc(r.url)}" target="_blank" rel="noopener">${inner}</a>`
        : `<article class="release reveal">${inner}</article>`;
    }).join("");

    return `
      <section class="section" id="music">
        <div class="container">
          ${sectionHead(music.eyebrow, music.heading)}

          <article class="feature-release reveal">
            ${cover(f.cover, f.title, 0)}
            <div class="feature-body">
              <p class="eyebrow">${esc(f.label)}</p>
              <h3>${esc(f.title)}</h3>
              <p>${esc(f.description)}</p>
              ${f.tracks && f.tracks.length
                ? `<ol class="tracklist">${f.tracks.map(t => `<li>${esc(t)}</li>`).join("")}</ol>`
                : ""}
              ${f.credits ? `<p class="credits">${esc(f.credits)}</p>` : ""}
              <div class="stream-links">${links}</div>
            </div>
          </article>

          ${releases ? `<div class="release-grid">${releases}</div>` : ""}
        </div>
      </section>`;
  },
});

/* Cover art: the image if one is set, otherwise a coloured placeholder */
function cover(src, title, index) {
  if (src) {
    return `<div class="cover"><img src="${esc(src)}" alt="Cover art for ${esc(title)}" loading="lazy"></div>`;
  }
  return `<div class="cover cover-placeholder-${index % 4}" role="img" aria-label="Cover art placeholder for ${esc(title)}"><span>HH</span></div>`;
}
