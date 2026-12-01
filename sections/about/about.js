/* About: band bio + member list (the list is hidden while it's empty) */

Sections.register("about", {
  render(content) {
    const about = content.about;

    const paragraphs = about.paragraphs.map(p => `<p>${esc(p)}</p>`).join("");
    const members = about.members.map(m => `
      <li>
        <span class="member-name">${esc(m.name)}</span>
        <span class="member-role">${esc(m.role)}</span>
      </li>`).join("");

    return `
      <section class="section" id="about">
        <div class="container about${members ? "" : " about-solo"}">
          <div class="about-text reveal">
            <p class="eyebrow">${esc(about.eyebrow)}</p>
            <h2>${esc(about.heading)}</h2>
            <p class="lead">${esc(about.lead)}</p>
            ${paragraphs}
          </div>
          ${members ? `<ul class="members reveal">${members}</ul>` : ""}
        </div>
      </section>`;
  },
});
