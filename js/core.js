/* ==========================================================
   Core helpers used by every section file.
   Each section calls Sections.register(name, { render, init }):
   - render(content) returns the section's HTML as text
   - init(element, content) (optional) adds behaviour after it's on the page
   ========================================================== */

window.Sections = {
  list: {},
  register(name, definition) {
    this.list[name] = definition;
  },
};

/* Makes text safe to put inside HTML (so "&" or "<" in your content
   can't break the page). */
function esc(value) {
  return String(value ?? "").replace(/[&<>"']/g, c => ({
    "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;",
  })[c]);
}

/* Small diamond-and-dots flourish, used between double rules */
const ORNAMENT = `
  <div class="ornament" aria-hidden="true">
    <svg viewBox="0 0 42 14">
      <circle cx="4" cy="7" r="1.6" fill="currentColor"/>
      <path d="M21 1 L27 7 L21 13 L15 7 Z" fill="currentColor"/>
      <circle cx="38" cy="7" r="1.6" fill="currentColor"/>
    </svg>
  </div>`;

/* Renders a section heading block: small label, big heading, ornament. */
function sectionHead(eyebrow, heading) {
  return `
    <header class="section-head reveal">
      ${eyebrow ? `<p class="eyebrow">${esc(eyebrow)}</p>` : ""}
      <h2>${esc(heading)}</h2>
      ${ORNAMENT}
    </header>`;
}
