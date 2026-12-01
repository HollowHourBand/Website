/* Footer: social links + copyright */

Sections.register("footer", {
  render(content) {
    const socials = content.socials
      .map(s => `<a href="${esc(s.url || "#")}" target="_blank" rel="noopener">${esc(s.label)}</a>`)
      .join("");

    return `
      <footer class="site-footer">
        <div class="container footer-inner">
          <div class="socials">${socials}</div>
          <p>&copy; ${new Date().getFullYear()} ${esc(content.band.name)}</p>
        </div>
      </footer>`;
  },
});
