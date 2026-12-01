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

/* Renders a section heading block (small label + big heading). */
function sectionHead(eyebrow, heading) {
  return `
    <header class="section-head reveal">
      ${eyebrow ? `<p class="eyebrow">${esc(eyebrow)}</p>` : ""}
      <h2>${esc(heading)}</h2>
    </header>`;
}
