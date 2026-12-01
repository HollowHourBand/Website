/* ==========================================================
   Page builder: fills each <div data-section="..."> in
   index.html with its section, then adds page-wide effects.
   ========================================================== */

(function buildPage() {
  const content = window.SITE_CONTENT;
  if (!content) {
    console.error("content/content.js didn't load — check it for a missing quote or comma.");
    return;
  }

  document.title = content.band.name;

  document.querySelectorAll("[data-section]").forEach(slot => {
    const name = slot.dataset.section;
    const section = Sections.list[name];
    if (!section) {
      console.warn(`No section called "${name}" — is sections/${name}/${name}.js included in index.html?`);
      slot.remove();
      return;
    }

    const template = document.createElement("template");
    template.innerHTML = section.render(content).trim();
    const element = template.content.firstElementChild;
    slot.replaceWith(element);

    if (section.init) section.init(element, content);
  });

  revealOnScroll();
})();

/* Fade elements with class "reveal" in as they scroll into view */
function revealOnScroll() {
  const targets = document.querySelectorAll(".reveal");

  if (!("IntersectionObserver" in window)) {
    targets.forEach(el => el.classList.add("in"));
    return;
  }

  const observer = new IntersectionObserver(entries => {
    for (const entry of entries) {
      if (entry.isIntersecting) {
        entry.target.classList.add("in");
        observer.unobserve(entry.target);
      }
    }
  }, { rootMargin: "0px 0px -10% 0px" });

  targets.forEach(el => observer.observe(el));
}
