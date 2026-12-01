/* Footer: logo, social links + copyright on a black band */

Sections.register("footer", {
  render(content) {
    const band = content.band;
    const socials = content.socials
      .map(s => `<a href="${esc(s.url || "#")}" target="_blank" rel="noopener">${esc(s.label)}</a>`)
      .join("");

    return `
      <footer class="site-footer">
        <div class="container footer-inner">
          ${band.logoLight
            ? `<img class="footer-logo" src="${esc(band.logoLight)}" alt="${esc(band.name)}" loading="lazy">`
            : `<p class="footer-name">${esc(band.name)}</p>`}
          <div class="socials">${socials}</div>
          <p class="copyright">&copy; ${new Date().getFullYear()} ${esc(band.name)}</p>
        </div>
      </footer>`;
  },
});
